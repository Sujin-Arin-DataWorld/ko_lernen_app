import os
import tempfile
import unittest
from unittest import mock

from tool import delete_old_voices as D


class DeleteOldVoicesTest(unittest.TestCase):
    def run_main(self, folder, *argv, answer="DELETE", copies=True):
        new, used, unused = (f"tts/v3/female/{n}.mp3" for n in ("new", "used", "unused"))
        with open(os.path.join(folder, "uploaded.txt"), "w", encoding="utf-8") as fh:
            fh.write(new + "\n")
        removed = []

        def gcloud(paths, *args):
            if args[0] == "rm":
                removed.extend(paths)
            elif copies:
                for path in paths:
                    with open(os.path.join(D.BACKUP, os.path.basename(path)), "wb") as fh:
                        fh.write(b"12345")

        with mock.patch.object(D.E, "OUT", folder), \
                mock.patch.object(D, "BACKUP", os.path.join(folder, "backup")), \
                mock.patch.object(D, "gcloud", gcloud), \
                mock.patch.object(D.G, "remote_cache_objects",
                                  return_value={new: 5, used: 5, unused: 5}), \
                mock.patch.object(D.G, "canonical_cache_paths", return_value={new, used}), \
                mock.patch.object(D.G, "collect", return_value=[]), \
                mock.patch("builtins.input", return_value=answer), mock.patch("builtins.print"):
            try:
                D.main(list(argv))
            except SystemExit:
                pass
        return [os.path.basename(path)[:-4] for path in removed]

    def test_only_old_voices_are_deleted_and_only_after_a_backup(self):
        for argv, options, expected in (
            ((), {}, []),
            (("--go",), {}, ["unused"]),
            (("--all", "--go"), {}, ["unused", "used"]),
            (("--all", "--go"), {"answer": "y"}, []),
            (("--all", "--go"), {"copies": False}, []),
        ):
            with self.subTest(argv=argv, options=options), tempfile.TemporaryDirectory() as folder:
                self.assertEqual(self.run_main(folder, *argv, **options), expected)

    def test_character_clips_are_never_stale(self):
        from tool import elevenlabs_tts as E
        clips = {E.G.cache_relative_path(*p) for p in E.cast_pairs() if p[0] in E.G.CAST_VOICES}
        self.assertLessEqual(clips, E.G.canonical_cache_paths())


if __name__ == "__main__":
    unittest.main()
