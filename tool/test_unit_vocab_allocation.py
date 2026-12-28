"""Verify that the unit meaning determines which NIKL entry can support a grade."""
import unittest
from unittest.mock import patch

from docs.curriculum.level_canon import build_unit_vocab_allocation as allocation


class UnitVocabularyAllocationTest(unittest.TestCase):
    def test_meaning_can_select_noun_root_over_an_exact_adjective(self):
        rows = {r["word"]: r for r in allocation.vocabulary_rows({"L11"}) if r["unit_id"] == "L11.U01"}
        word = rows["단정하다"]
        self.assertEqual((word["lookup"], word["selected_grade"], word["pos"]), ("단정", "5", "명사"))
        self.assertEqual(word["nikl_guide"], "단정을 짓다")

    def test_wrong_sense_and_insufficient_evidence_leave_grade_blank(self):
        rows = {(r["unit_id"], r["word"]): r for r in allocation.vocabulary_rows({"L09", "L11", "L12"})}
        for key, grades, reason in [
            (("L09.U02", "화상"), "5", "단원 뜻 미등재"),
            (("L12.U10", "외면하다"), "4", "단원 뜻 미등재"),
            (("L11.U06", "대안"), "5/6", "단원 뜻의 급수 미확인"),
        ]:
            with self.subTest(key=key):
                entry = rows[key]
                self.assertEqual(entry["candidate_grades"], grades)
                self.assertTrue(all(entry[k] == "" for k in ("selected_grade", "pos", "homograph", "nikl_guide")))
                self.assertIn(reason, entry["evidence"])

    def test_missing_decision_fails_even_within_the_units_grade_ceiling(self):
        read_csv = allocation.read_csv

        def without_meeting_sense(path):
            rows = read_csv(path)
            if path == allocation.SENSES:
                return [r for r in rows if (r["unit_id"], r["word"]) != ("L09.U02", "회의")]
            return rows

        with patch.object(allocation, "read_csv", without_meeting_sense):
            # A partial check only requires the decisions for the selected levels.
            self.assertTrue(all(r["unit_id"].startswith("L11.") for r in allocation.vocabulary_rows({"L11"})))
            with self.assertRaisesRegex(ValueError, "L09.U02 회의: select the contextual sense"):
                list(allocation.vocabulary_rows({"L09"}))

    def test_hada_fallback_ignores_unrelated_non_noun_entries(self):
        lexicon = {"잘": [{"grade": "1", "homograph": "0", "pos": "부사", "guide": "잘 모르다"}]}
        entry = allocation.resolve_sense("L04.U07", "잘하다", lexicon, None)
        self.assertEqual(entry["selected_grade"], "")
        self.assertEqual(entry["lookup"], "")


if __name__ == "__main__":
    unittest.main()
