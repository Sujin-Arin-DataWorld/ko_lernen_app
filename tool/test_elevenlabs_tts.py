import os
import re
import shutil
import subprocess
import tempfile
import unittest
from unittest import mock

from tool import elevenlabs_tts as E


def fake_audio():
    """앞뒤로 0.5초 무음이 있는 0.3초 음."""
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "a.mp3")
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i",
                        "aevalsrc='if(between(t,.5,.8),.4*sin(2*PI*300*t),0)'"
                        ":s=44100:d=1.3", path], check=True)
        with open(path, "rb") as fh:
            return fh.read()


# The tool runs on Jin's laptop; the CI job for tool/ tests has no ffmpeg.
needs_ffmpeg = unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg not installed")


class ElevenLabsTtsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        patch = mock.patch.object(E, "OUT", self.tmp.name)
        patch.start()
        self.addCleanup(patch.stop)

    @needs_ffmpeg
    def test_each_clip_is_its_own_request(self):
        calls = []

        def synth(key, vid, text, stable):
            calls.append(text)
            return fake_audio()

        pairs = [("female", "가"), ("male", "가"), ("male", "가방")]
        runner = E.Runner("k", 100, synth)
        for job in E.plan(pairs):
            runner.run(*job)
        self.assertEqual(calls, ["가.", "가방."])
        self.assertEqual(runner.saved, 3)
        for pair in pairs:
            levels = E.loudness(E.out_path(pair))
            self.assertTrue(.35 < len(levels) / 100 < .65)  # 무음은 다듬는다

    def test_budget_stops_before_the_request(self):
        runner = E.Runner("k", 3, lambda *a: self.fail("must not be called"))
        with self.assertRaises(E.Budget):
            runner.run("v", "안녕하세요", [("female", "안녕하세요")])

    @needs_ffmpeg
    def test_a_dialog_is_joined_from_one_request_per_turn(self):
        text = ("두 사람은 동료예요.\n가: 시간 있어요?\n나: 네, 있어요.\n"
                "가: 그럼 갈까요?\n녹음 1. 민서: 좋아요.")
        calls = []

        def synth(key, vid, line, stable):
            calls.append((vid, line))
            return fake_audio()

        runner = E.Runner("k", 100, synth)
        runner.run("v", text, [("female", text)])
        women, men = E.SPEAKERS["female"], E.SPEAKERS["male"]
        self.assertEqual(calls, [
            (E.NARRATOR, "두 사람은 동료예요."), (women[0], "시간 있어요?"),
            (men[0], "네, 있어요."), (women[0], "그럼 갈까요?"),
            (E.NARRATOR, "녹음 1."), (women[1], "좋아요.")])
        self.assertEqual(runner.used, sum(len(line) for _, line in calls))
        self.assertEqual(runner.used, E.cost(text))
        seconds = len(E.loudness(E.out_path(("female", text)))) / 100
        self.assertTrue(6 * .35 + 5 * E.PAUSE < seconds < 6 * .65 + 5 * E.PAUSE + .2, seconds)
        # 이름표가 하나뿐이거나 없으면 한 목소리로 읽는다.
        self.assertEqual(E.turns("시간: 세 시"), [])
        self.assertEqual(E.spoken("반 대표: 같이 해요"), "같이 해요.")
        self.assertEqual(E.spoken("시간: 세 시"), "시간: 세 시.")
        self.assertEqual(E.turns("혼자 말해요.\n계속 말해요."), [])

    def test_course_scope_starts_with_lines_that_have_no_audio(self):
        from tool import build_course_audio_receipt as receipt
        paths = [E.G.cache_relative_path("female", t) for t in ("새 문장이에요.", "있는 문장이에요.", "가")]
        expected = dict(zip(paths, ("새 문장이에요.", "있는 문장이에요.", "가")))
        with mock.patch.object(receipt, "expected_pairs", return_value=expected), \
                mock.patch.object(receipt, "read_receipt", return_value=[{"cache_path": paths[1]}]):
            self.assertEqual(E.select("course"),
                             [("female", "새 문장이에요."), ("female", "있는 문장이에요.")])

    def test_missing_scope_lists_only_lines_without_a_stored_clip(self):
        pairs = [("female", "가방이에요."), ("jun", "나무예요.")]
        with mock.patch.object(E.G, "runtime_pairs", return_value=pairs), \
                mock.patch.object(E.G, "remote_cache_paths",
                                  return_value={E.G.cache_relative_path(*pairs[0])}):
            self.assertEqual(E.select("missing"), [pairs[1]])

    def test_old_scope_skips_uploaded_clips_and_puts_scene_lines_first(self):
        pairs = [("female", "가"), ("female", "나머지예요."), ("male", "끝난 말이에요."),
                 ("male", "장면 말이에요.")]
        files = {f"scenarios_{v}.json": [] for v in ("a1", "a2", "b1", "b2", "c1", "c2")}
        files |= {"scenarios_b1.json": ["장면 말이에요."], "listening_lessons.json": {"lessons": []},
                  "cloze.json": {"items": []}}
        with mock.patch.object(E.G, "runtime_pairs", return_value=pairs), \
                mock.patch.object(E, "_load", side_effect=files.__getitem__), \
                mock.patch.object(E, "hangul_texts", return_value={"가"}), \
                mock.patch.object(E, "uploaded",
                                  return_value={E.G.cache_relative_path(*pairs[2])}):
            self.assertEqual(E.old_pairs(), [pairs[3], pairs[1], pairs[0]])

    def test_synth_waits_out_a_lost_connection_but_resends_other_failures_once(self):
        reply = mock.MagicMock()
        reply.__enter__.return_value.read.return_value = b"mp3"
        offline = E.urllib.error.URLError(E.socket.gaierror(11001, "getaddrinfo failed"))
        with mock.patch.object(E.time, "sleep"), \
                mock.patch.object(E.urllib.request, "urlopen") as send:
            send.side_effect = [offline, offline, offline, reply]
            self.assertEqual(E.synth("k", "v", "네", True), b"mp3")
            send.reset_mock()
            send.side_effect = [TimeoutError("timed out")] * 3
            with self.assertRaises(SystemExit):
                E.synth("k", "v", "네", True)
            self.assertEqual(send.call_count, 2)

    def test_upload_skips_flagged_and_finished_clips(self):
        pairs = [("female", "가방"), ("male", "나무"), ("female", "이상"), ("maya", "네")]
        for pair in pairs:
            os.makedirs(os.path.dirname(E.out_path(pair)), exist_ok=True)
            with open(E.out_path(pair), "wb") as fh:
                fh.write(b"x")
        with open(os.path.join(E.OUT, "check_these.csv"), "w", encoding="utf-8-sig") as fh:
            fh.write("이상,9.9\n")
        commands = []

        def runner(argv, check):
            commands.append(argv)

        with mock.patch.object(E.G, "gcloud_argv", lambda *a: ["gcloud", *a]):
            self.assertEqual(E.upload(pairs, runner), (3, 1))
            self.assertEqual(E.upload(pairs, runner), (0, 1))
        self.assertEqual(len(commands), 2)
        sources = [a for c in commands for a in c if a.endswith(".mp3")]
        self.assertCountEqual(sources, [E.out_path(p) for p in pairs if p[1] != "이상"])
        maya = next(c for c in commands if E.out_path(("maya", "네")) in c)
        self.assertTrue(any(a.endswith("/tts/v3/female/") for a in maya))
        self.assertIn("--custom-metadata=canonical=true", maya)
        # 올린 파일만 표시한다.
        calls = []
        with mock.patch.object(E.G, "gcloud_argv", lambda *a: ["gcloud", *a]):
            self.assertEqual(E.mark(lambda argv, **kw: calls.append(kw["input"])), 3)
        self.assertIn(E.G.cache_relative_path("maya", "네"), calls[0])
        self.assertNotIn(E.G.cache_relative_path("female", "이상"), calls[0])

    def test_letters_use_one_voice_and_scopes_partition_the_corpus(self):
        stable, cast, rest, every = (
            E.select(s) for s in ("stable", "cast", "rest", "all"))
        self.assertEqual(sorted(set(stable + cast + rest)), every)
        # 앱이 읽는 문장은 하나도 빠지지 않는다.
        self.assertFalse({t for _, t in E.G.collect()} - {t for _, t in every})
        self.assertFalse([t for _, t in stable if E.NAMES.search(t)])
        self.assertIn("가", {t for _, t in stable})
        letters = E.hangul_texts()
        jobs = E.plan(stable)
        self.assertEqual(sum(len(p) for _, _, p in jobs), len(stable))
        for vid, text, _ in jobs:
            if text in letters:
                self.assertEqual(vid, E.VOICES["female"])

    def test_each_character_keeps_their_own_voice_and_file(self):
        cast = E.cast_pairs()
        self.assertEqual({v for v, _ in cast}, set(E.CAST) | {"female", "male"})
        self.assertEqual(set(E.G.CAST_VOICES), {c for c, vid in E.CAST.items() if vid})
        profiles = E.G.load_scenario_character_voices(E.G.ROOT)
        for who, folder in E.G.CAST_VOICES.items():
            self.assertEqual(profiles[who], folder)
        with open(os.path.join(E.G.ROOT, "lib/services/tts_cast_voices.dart"), encoding="utf-8") as fh:
            self.assertEqual(dict(re.findall(r"'(\w+)': '(\w+)'", fh.read())), E.G.CAST_VOICES)
        chosen = [vid for vid in E.CAST.values() if vid]
        self.assertEqual(len(chosen), len(set(chosen)))
        jobs = E.plan([("maya", "네"), ("lena", "네")])
        self.assertEqual([vid for vid, _, _ in jobs], [E.CAST["maya"], E.CAST["lena"]])
        self.assertNotEqual(E.out_path(("maya", "네")), E.out_path(("lena", "네")))


if __name__ == "__main__":
    unittest.main()
