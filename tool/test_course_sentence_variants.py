"""Course game variants keep the original activity IDs and question cues."""
import unittest
from unittest.mock import patch

from tool import course_sentence_games as games


UNIT = {"id": "L01.U01", "teachingNotes": [
    {"labelKo": "핵심 표현", "textKo": "저는 학생이에요."}
]}
ORIGINAL = {
    "ko": "저는 학생이에요.", "de": "Ich bin Schüler.", "en": "I am a student.",
    "gap": "학생이에요", "token_index": "1", "wrong_a": "회사원이에요",
    "wrong_b": "작가예요",
}
VARIANT = {
    "ko": "저는 가수예요.", "de": "Ich bin Sängerin.", "en": "I am a singer.",
    "gap": "가수예요", "wrong_a": "배우예요", "wrong_b": "선생님이에요",
}


class CourseSentenceVariantTest(unittest.TestCase):
    def generate(self, variant):
        with patch.object(games, "glosses", return_value={"L01.U01": ORIGINAL}), \
                patch.object(games, "variant_glosses", return_value={"L01.U01": variant}), \
                patch.object(games, "reviewed_orders", return_value={}):
            sentences = games.unit_sentences(UNIT)
            return sentences, games.unit_cloze(UNIT["id"], sentences)

    def test_variant_and_primary_have_stable_distinct_ids_and_bilingual_cues(self):
        sentences, clozes = self.generate(VARIANT)
        self.assertEqual([x["id"] for x in sentences],
                         ["L01.U01.satz.expression", "L01.U01.satz.context_2"])
        self.assertEqual([x["id"] for x in clozes],
                         ["L01.U01.cloze.expression", "L01.U01.cloze.context_2"])
        self.assertEqual(clozes[0]["fullKo"], ORIGINAL["ko"])
        self.assertEqual(clozes[1]["sentenceKo"], "저는 ＿＿＿.")
        self.assertEqual(clozes[1]["fullKo"], sentences[1]["targetKo"])
        self.assertEqual(clozes[1]["de"], VARIANT["de"])
        self.assertEqual(clozes[1]["en"], VARIANT["en"])

    def test_ambiguous_gap_or_visible_wrong_option_is_rejected(self):
        for ko in ("가수예요, 가수예요.", "선생님이에요? 저는 가수예요."):
            with self.subTest(ko=ko), self.assertRaises(ValueError):
                self.generate({**VARIANT, "ko": ko})

    def test_new_a1_game_cannot_exceed_the_editorial_limit(self):
        with self.assertRaisesRegex(ValueError, "8"):
            self.generate({**VARIANT, "ko":
                           "오늘 저녁 아주 작은 동네 공연에 서는 저는 가수예요."})
