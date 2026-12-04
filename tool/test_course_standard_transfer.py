import unittest

from tool import build_course_practice_units as practice


class StandardTransferPracticeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        source = practice.LESSONS / "goal_practice_transfer_six.json"
        cls.manuscript = practice.read_json(source)
        catalog = practice.build()
        cls.units = {unit["id"]: unit for level in catalog["levels"] for unit in level["units"]}
        owners = [owner for level in catalog["levels"] for owner in [*level["units"], level["gate"]]]
        cls.activities = {item["id"]: item for owner in owners
                          for item in owner["items"] + owner.get("objectivePractice", [])}

    def test_each_manuscript_exercise_reaches_the_unit_objective_menu(self):
        for unit_id, exercises in self.manuscript.items():
            published = self.units[unit_id]["objectivePractice"]
            for exercise in exercises:
                with self.subTest(id=exercise["id"]):
                    self.assertEqual(published.count(exercise), 1)
                    self.assertEqual(exercise["role"], "objective")
                    self.assertEqual(exercise["kind"], "selfCheck")
                    for field in ("prompt", "feedback"):
                        for lang in ("ko", "de", "en"):
                            self.assertTrue(exercise[field][lang].strip())
                    self.assertTrue(exercise["modelKo"].strip())
                    if exercise["skill"] == "speaking":
                        self.assertEqual(exercise["responseMode"], "recorded")

    def test_professional_listening_reuses_each_complete_exchange_in_order(self):
        exchanges = {
            "L11.U04.transfer-extension.facility-handover":
                ("L10.U04.listening.phase2", "L11.U06.listening.phase2"),
            "L12.U04.transfer-extension.public-desk-verification":
                ("L10.U02.listening.phase2", "L08.U03.standard.news-bulletin"),
        }
        for item_id, source_ids in exchanges.items():
            with self.subTest(id=item_id):
                task = self.activities[item_id]
                expected = [line for source_id in source_ids for line in self.activities[source_id]["audio"]]
                self.assertEqual(task["audio"], expected)
                self.assertEqual(task["sourceKo"], "")
                for line in expected:
                    for prompt in task["prompt"].values():
                        self.assertNotIn(line["textKo"], prompt)

    def test_spontaneous_speaking_keeps_each_question_after_the_opening_recording(self):
        questions = {
            "L10.U06.transfer-extension.concert-camera-policy":
                [("L06.G02", "audio", 2)],
            "L12.U04.transfer-extension.location-shoot-briefing":
                [("L07.U02.listening.phase2", "audio", 1), ("L11.G03", "partnerAudio", 4)],
        }
        for item_id, sequence in questions.items():
            task = self.activities[item_id]
            with self.subTest(id=item_id):
                expected = [self.activities[activity][field][index] for activity, field, index in sequence]
                self.assertEqual(task["partnerAudio"], expected)
                self.assertTrue(task["learnerOpens"])
                self.assertFalse(task.get("audio"))
                self.assertEqual(len(task["modelKo"].splitlines()), len(expected) + 1)
                for line in expected:
                    self.assertNotIn(line["textKo"], task["prompt"]["ko"] + task["sourceKo"])

    def test_the_selected_exhibition_position_determines_the_objection_heard(self):
        reference = self.activities["L11.G03"]["partnerAudio"]
        paths = {
            "L11.U09.transfer-extension.hold-audio": 2,
            "L11.U09.transfer-extension.play-approved-excerpt": 3,
        }
        objections = set()
        for item_id, objection_index in paths.items():
            with self.subTest(id=item_id):
                task = self.activities[item_id]
                self.assertTrue(task["learnerOpens"])
                self.assertFalse(task.get("audio"))
                self.assertEqual(task["partnerAudio"], [reference[objection_index], reference[4]])
                self.assertEqual(len(task["modelKo"].splitlines()), 1 + len(task["partnerAudio"]))
                self.assertEqual(task["criteriaKo"], task["criteria"]["ko"])
                for lang in ("ko", "de", "en"):
                    self.assertEqual(len(task["criteria"][lang]), 2)
                objection = task["partnerAudio"][0]["textKo"]
                self.assertNotIn(objection, task["sourceKo"] + task["prompt"]["ko"])
                objections.add(objection)
        self.assertEqual(len(objections), len(paths))


if __name__ == "__main__":
    unittest.main()
