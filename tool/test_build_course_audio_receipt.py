import base64
import csv
import hashlib
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from tool import build_course_audio_receipt as receipt


class CourseAudioReceiptTest(unittest.TestCase):
    def run_main(self, folder, stored):
        """old: unchanged, redone: new generation, new: never listed."""
        expected = {f"tts/v3/female/{n}.mp3": n for n in ("old", "redone", "new")}
        path = Path(folder) / "receipt.csv"
        with path.open("w", encoding="utf-8", newline="") as fh:
            writer = csv.DictWriter(fh, receipt.FIELDS)
            writer.writeheader()
            for name in ("old", "redone", "gone"):
                writer.writerow({"cache_path": f"tts/v3/female/{name}.mp3", "korean": name,
                                 "source": "lesson", "gcs_generation": "1", "bytes": "1",
                                 "md5_base64": "x", "decoded_seconds": "1.00"})
        md5 = base64.b64encode(hashlib.md5(b"clip").digest()).decode()
        meta = {f"tts/v3/female/{n}.mp3": {"generation": g, "md5_hash": md5}
                for n, g in stored.items()}
        fetched = []

        def download(paths, target):
            for item in paths:
                fetched.append(Path(item).stem)
                (Path(target) / Path(item).name).write_bytes(b"clip")

        with mock.patch.multiple(receipt, RECEIPT=path, ROOT=Path(folder), download=download,
                                 expected_pairs=lambda: expected, storage_metadata=lambda: meta), \
                mock.patch.object(receipt.generate_tts, "mp3_duration", return_value=2.0), \
                mock.patch.object(sys, "argv", ["x"]):
            receipt.main()
        with path.open(encoding="utf-8", newline="") as fh:
            return fetched, {r["korean"]: r["gcs_generation"] for r in csv.DictReader(fh)}

    def test_new_and_re_recorded_clips_are_measured_again(self):
        with tempfile.TemporaryDirectory() as folder:
            fetched, rows = self.run_main(folder, {"old": "1", "redone": "2", "new": "3"})
        self.assertEqual(sorted(fetched), ["new", "redone"])
        self.assertEqual(rows, {"old": "1", "redone": "2", "new": "3"})

    def test_missing_audio_never_reaches_the_receipt(self):
        with tempfile.TemporaryDirectory() as folder, self.assertRaises(SystemExit):
            self.run_main(folder, {"old": "1", "redone": "2"})


if __name__ == "__main__":
    unittest.main()
