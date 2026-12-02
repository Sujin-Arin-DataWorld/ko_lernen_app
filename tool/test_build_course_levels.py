"""Cross-check the review catalog against the sources used by the current app."""
import collections
import csv
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from build_course_levels import ASSETS, CANON, ROOT, build
from audit_course_level_placement import PAST_POLITE, learner_text


class CourseReviewTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = build()
        cls.units = {unit["id"]: unit for level in cls.catalog["levels"] for unit in level["units"]}
        cls.owners = {task: unit["id"] for unit in cls.units.values() for task in unit["taskIds"]}

    def test_each_existing_task_has_exactly_one_home(self):
        source = json.loads((ROOT / "assets/data/phase_tasks.json").read_text(encoding="utf-8"))
        assigned = [task for unit in self.units.values() for task in unit["taskIds"]]
        self.assertEqual(collections.Counter(assigned), collections.Counter(t["id"] for t in source["tasks"]))
        self.assertEqual(len(self.catalog["levels"]), 13)
        self.assertEqual(sum(unit.startswith("L00.") for unit in self.units), 9)

    def test_past_and_polite_request_follow_the_new_half_levels(self):
        self.assertTrue(self.owners["KP02:grammar:06"].startswith("L02."))
        self.assertEqual(self.owners["KP03:grammar:09"], "L01.U10")
        self.assertEqual(self.owners["KP02:speaking:01"], "L02.U07")

    def test_skill_practice_follows_the_action_required_of_the_learner(self):
        for task, unit in {
            "KP03:reading:01": "L03.U04",   # menu and budget
            "KP08:speaking:01": "L05.U03",  # register with a friend and a new member
            "KP10:listening:01": "L07.U05", # reconstruct an incident
            "KP20:writing:01": "L12.U07",   # relay qualified findings to different audiences
        }.items():
            with self.subTest(task=task):
                self.assertEqual(self.owners[task], unit)

    def test_regular_graduation_goals_have_a_practice_unit(self):
        for level in self.catalog["levels"][1:]:
            with self.subTest(level=level["id"]):
                expected = {goal["id"] for goal in level["canDo"]}
                taught = {goal for unit in level["units"] for goal in unit["canDoIds"]}
                self.assertEqual(taught, expected)
        self.assertIn("L10.cd2", self.units["L10.U06"]["canDoIds"])
        self.assertEqual(self.units["L10.U06"]["missionChecks"]["comprehension"]["skill"], "listening")

    def test_followups_resolve_by_stable_id_and_a_stale_live_example_is_rejected(self):
        examples = {entry["vocabId"]: unit["id"] for unit in self.units.values()
                    for entry in unit.get("w1ExampleReferences", [])}
        self.assertEqual(len(examples), 9)
        self.assertEqual(examples["vocab_a1_0386"], "L03.U06")  # 일교차 is now A2
        self.assertEqual(self.catalog["w1Vocabulary"]["finalLedgerCounts"]["B2"], 560)
        with tempfile.TemporaryDirectory() as tmp:
            target = Path(tmp)
            for name in ("hangul_l00.json", "phase_tasks.json"):
                (target / name).write_bytes((ASSETS / name).read_bytes())
            with (ASSETS / "korean_vocab.csv").open(encoding="utf-8-sig", newline="") as src:
                reader = csv.DictReader(src)
                rows = list(reader)
            next(r for r in rows if r["id"] == "vocab_a2_0390")["example_korean"] = "다른 예문"
            with (target / "korean_vocab.csv").open("w", encoding="utf-8", newline="") as dst:
                writer = csv.DictWriter(dst, fieldnames=reader.fieldnames)
                writer.writeheader()
                writer.writerows(rows)
            with patch("build_course_levels.ASSETS", target), self.assertRaisesRegex(ValueError, "vocab_a2_0390"):
                build()

    def test_mission_checks_have_one_receptive_and_one_productive_slot_per_regular_unit(self):
        for unit in self.units.values():
            if unit["id"].startswith("L00."):
                self.assertNotIn("missionChecks", unit)
                continue
            checks = unit["missionChecks"]
            self.assertEqual(set(checks), {"comprehension", "production"})
            for item in checks.values():
                self.assertEqual(item["status"], "manuscript")
                if unit["id"] == "L01.U01":
                    self.assertIn(item["item"], (4, 6))
                else:
                    self.assertTrue(item["sampleAnswerKo"].strip())
                    self.assertEqual(set(item["feedback"]), {"ko", "de", "en"})
        for uid in ("L01.U06", "L12.U01", "L12.U04", "L12.U05", "L12.U06"):
            unit = self.units[uid]
            self.assertFalse(unit["taskIds"])
            self.assertTrue(unit["missionSourceKo"])
            self.assertTrue(all(v["status"] == "manuscript" and v["sampleAnswerKo"]
                                for v in unit["missionChecks"].values()))
        for level in self.catalog["levels"][1:]:
            self.assertTrue(any(all(c["status"] == "manuscript" for c in u["missionChecks"].values())
                                for u in level["units"]), level["id"])

    def test_intro_transfer_examples_and_skill_tasks_are_not_promoted_to_graduation_evidence(self):
        self.assertFalse(any(self.units[f"L00.U{i:02d}"]["taskIds"] for i in range(1, 10)))
        self.assertTrue(all(not level["gate"]["taskIds"] for level in self.catalog["levels"]))
        self.assertTrue(all(unit["status"] == "manuscript" for unit in self.units.values()))
        for level in self.catalog["levels"][1:]:
            self.assertTrue(level["gate"]["items"])
            self.assertEqual(level["gate"]["decisionStatus"], "editorial_proposal")
        self.assertIsNone(self.catalog["levels"][-1]["gate"]["nextId"])

    def test_all_336_grammar_senses_have_distinct_keys(self):
        keys = {key for u in self.units.values() for key in u["grammarKeys"]}
        self.assertEqual(len(keys), 336)
        self.assertIn("G3:-거든1", self.units["L06.U07"]["grammarKeys"])
        self.assertIn("G3:-거든2", self.units["L06.U01"]["grammarKeys"])

    def test_story_is_the_first_required_step_and_contains_the_actual_activities(self):
        level = self.catalog["levels"][0]
        source = json.loads((ROOT / "assets/data/hangul_l00.json").read_text(encoding="utf-8"))
        story = source["introduction"]
        self.assertEqual(level["entryId"], story["id"])
        self.assertIs(level["introduction"]["required"], True)
        self.assertEqual(story["nextId"], level["units"][0]["id"])
        recall, assembly = story["activities"]
        self.assertEqual(set(recall["exampleResponse"]), {"ko", "de", "en"})
        for language in recall["exampleResponse"]:
            self.assertTrue(recall["prompt"][language])
            self.assertIn("마", assembly["prompt"][language])
        self.assertEqual(assembly["letters"], ["ㅁ", "ㅏ"])
        self.assertEqual(assembly["modelKo"], level["introduction"]["firstSyllable"])

    def test_graduation_keys_stay_hidden_in_the_readable_books(self):
        import re
        from build_course_workbooks import introductory, regular
        intro = json.loads((ASSETS / "hangul_l00.json").read_text(encoding="utf-8"))
        book = "\n\n".join(introductory(intro, self.catalog["levels"][0]))
        visible = re.sub(r"<details>.*?</details>", "", book, flags=re.S)
        sign = next(s for s in intro["gate"]["sections"] if s["kind"] == "sign")
        self.assertIn(sign["items"][0]["displayKo"], visible)
        self.assertNotIn(sign["criteriaKo"], visible)
        self.assertNotIn(sign["items"][0]["sampleAnswerKo"], visible)
        for level in self.catalog["levels"][1:]:
            public = re.sub(r"<details>.*?</details>", "", "\n\n".join(regular(level)), flags=re.S)
            for exercise in level["gate"]["items"]:
                if exercise.get("sourceMode", exercise["skill"]) == "listening":
                    self.assertNotIn(exercise["sourceKo"].splitlines()[-1], public)
                if "partnerScriptKo" in exercise:
                    self.assertNotIn(exercise["partnerScriptKo"].splitlines()[-1], public)

    def test_listening_and_speaking_review_preserves_the_field_that_contains_past_tense(self):
        source = json.loads((ROOT / "assets/data/phase_tasks.json").read_text(encoding="utf-8"))
        task = next(t for t in source["tasks"] if t["id"] == "KP01:speaking:01")
        self.assertTrue(any(field == "practice.source" and PAST_POLITE.search(line)
                            for field, line in learner_text(task)))
        self.assertIsNone(PAST_POLITE.search("이름이 뭐예요?"))

    def test_u2_review_keeps_the_same_audio_choices_and_separates_reading_from_dictation(self):
        source = json.loads((ROOT / "assets/data/hangul_l00.json").read_text(encoding="utf-8"))
        self.assertEqual([u["id"] for u in source["units"] if u["reviewAfter"]],
                         ["L00.U02", "L00.U04", "L00.U06", "L00.U08"])
        items = source["units"][1]["cumulativeReview"]["items"]
        self.assertEqual([i["kind"] for i in items], ["assembly", "listen_choice", "dictation", "read_aloud"])
        self.assertEqual(items[1]["modelKo"], ["고기"])
        self.assertIn(items[1]["modelKo"][0], items[1]["optionsKo"])
        for item in items:
            self.assertEqual(set(item["feedback"]), {"ko", "de", "en"})
        first, second = [u["listeningCards"] for u in source["units"][:2]]
        self.assertEqual(first[0]["modelKo"], ["아우"])
        self.assertEqual(second[0]["modelKo"], ["모기"])
        self.assertEqual(second[1]["modelKo"], ["누나", "이마"])


if __name__ == "__main__":
    unittest.main()
