import csv
import json
import unittest

from tool.course_source_reviews import ROOT, library_review_sources


class LibraryReviewSourcesTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sources = library_review_sources()

    def test_published_rows_have_evidence_in_their_own_format(self):
        data = ROOT / "assets/data"
        groups = {
            "cloze": ([data / "cloze.json"], "items"),
            "sentence_building": ([data / "satz_sentences.json"], "items"),
            "scenario": (sorted(data.glob("scenarios_??.json")), "scenarios"),
            "listening_lesson": ([data / "listening_lessons.json"], "lessons"),
            "smalltalk_lesson": ([data / "smalltalk_lessons.json"], "lessons"),
        }
        for surface, (files, key) in groups.items():
            with self.subTest(surface=surface):
                ids = {row["id"] for path in files
                       for row in json.loads(path.read_text(encoding="utf-8"))[key]}
                self.assertTrue(ids)
                self.assertFalse({i for i in ids if (surface, i) not in self.sources})
        with (data / "korean_vocab.csv").open(encoding="utf-8-sig", newline="") as stream:
            for row in csv.DictReader(stream):
                self.assertIn(("korean_vocab", row["id"]), self.sources)

    def test_evidence_preserves_the_scope_of_each_record(self):
        rejected = self.sources["cloze", "cloze_c1_0061"]
        self.assertIn("textbook REJECT", rejected)
        self.assertIn("RETIRED_ORIGINAL", rejected)
        self.assertIn("textbook RELEVEL", self.sources["smalltalk_lesson", "smalltalk.c1.theme_park_date.return"])
        scene = "a2_andrea_minho_bojagi_housewarming"
        self.assertIn("row: approved", self.sources["scenario", scene])
        lesson = self.sources["listening_lesson", "listening.a2." + scene]
        self.assertIn("source dialogue: " + scene, lesson)
        self.assertNotIn("row: approved", lesson)
