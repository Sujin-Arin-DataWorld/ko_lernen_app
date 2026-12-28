import unittest

from tool import build_course_levels as levels
from tool import build_course_practice_units as practice
from tool import build_course_workbooks as workbooks


class CourseGateChoiceTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gates = levels.manuscripts("gates")

    def test_scored_reading_follows_existing_gate_tasks(self):
        self.assertNotIn("choices", self.gates["L01"]["items"][-1])
        for number in range(2, 13):
            stage = f"L{number:02}"
            with self.subTest(stage=stage):
                source = self.gates[stage]["items"]
                old_count = 4 if number <= 6 else 3
                old_ids = [f"{stage}.G{n:02}" for n in range(1, old_count + 1)]
                self.assertEqual([task["id"] for task in source[:-1]], old_ids)
                self.assertEqual(source[-1]["id"], f"{stage}.G.read-check")
                published = practice.reviewed_items(source)
                self.assertTrue(all(task["kind"] == "selfCheck" for task in published[:-1]))
                task = published[-1]
                self.assertEqual((task["kind"], task["skill"]), ("choice", "reading"))
                self.assertEqual(task["sourceKo"], source[-1]["sourceKo"])
                self.assertNotIn("audio", task)
                self.assertEqual(len(task["choices"]), 3)
                self.assertEqual(task["choices"][task["answerIndex"]], source[-1]["sampleAnswerKo"])
                self.assertEqual(set(task["prompt"]), {"ko", "de", "en"})
                parts = workbooks.assessment(source[-1], number)
                self.assertIn("\n".join(f"{i}. {choice}" for i, choice
                                        in enumerate(task["choices"], 1)), parts[:-1])

    def test_builder_rejects_an_ambiguous_or_missing_key(self):
        task = self.gates["L02"]["items"][-1]
        for options in (["A", "B"], [task["sampleAnswerKo"]] * 2):
            with self.subTest(options=options), self.assertRaisesRegex(ValueError, task["id"]):
                practice.reviewed_items([{**task, "choices": options}])
