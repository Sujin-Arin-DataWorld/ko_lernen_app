import os
import shutil
import subprocess
import tempfile
import unittest
from unittest import mock

from tool import elevenlabs_tts as E


def fake_audio(count, gap=.5):
    """0.3초 음과 무음을 번갈아 count 번."""
    expr = f"if(lt(mod(t,{.3 + gap}),.3),.4*sin(2*PI*300*t),0)"
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "a.mp3")
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i",
                        f"aevalsrc='{expr}':s=44100:d={count * (.3 + gap)}",
                        path], check=True)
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
    def test_batch_is_cut_and_saved_under_every_app_key(self):
        pairs = [("female", "가"), ("male", "나"), ("male", "가방")]
        calls = []

        def synth(key, vid, text, stable):
            calls.append(text)
            return fake_audio(3)

        runner = E.Runner("k", 100, synth)
        runner.run("v", pairs)
        self.assertEqual(calls, ["가.\n\n나.\n\n가방."])
        self.assertTrue(all(os.path.getsize(E.out_path(p)) > 500 for p in pairs))

    @needs_ffmpeg
    def test_wrong_piece_count_is_never_saved_as_is(self):
        sizes = []

        def synth(key, vid, text, stable):
            wanted = text.count("\n\n") + 1
            sizes.append(wanted)
            return fake_audio(3 if wanted == 4 else wanted)

        runner = E.Runner("k", 200, synth)
        runner.run("v", [("female", t) for t in "가나다라"])
        self.assertEqual(sizes, [4, 2, 2])
        self.assertEqual(runner.saved, 4)

    def test_budget_stops_before_the_request(self):
        runner = E.Runner("k", 3, lambda *a: self.fail("must not be called"))
        with self.assertRaises(E.Budget):
            runner.run("v", [("female", "안녕하세요")])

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
        self.assertEqual(sum(len(p) for _, p in jobs), len(stable))
        for vid, pairs in jobs:
            if any(t in letters for _, t in pairs):
                self.assertEqual(vid, E.VOICES["female"])

    def test_each_character_keeps_their_own_voice_and_file(self):
        cast = E.cast_pairs()
        self.assertEqual({v for v, _ in cast}, set(E.CAST) | {"female", "male"})
        chosen = [vid for vid in E.CAST.values() if vid]
        self.assertEqual(len(chosen), len(set(chosen)))
        jobs = E.plan([("maya", "네"), ("lena", "네")])
        self.assertEqual([vid for vid, _ in jobs], [E.CAST["maya"], E.CAST["lena"]])
        self.assertNotEqual(E.out_path(("maya", "네")), E.out_path(("lena", "네")))


if __name__ == "__main__":
    unittest.main()
