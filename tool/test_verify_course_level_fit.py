import unittest

from tool.verify_course_level_fit import missing_token, nearest_option


class AnswerProbeTest(unittest.TestCase):
    def test_two_independent_edits_can_reveal_the_central_option(self):
        source = "세 시에 도서관 앞에서 만나요."
        options = ["두 시에 도서관 앞에서 만나요.", source, "세 시에 도서관 안에서 만나요."]
        self.assertEqual(nearest_option(options), source)
        self.assertEqual(nearest_option(options[::-1]), source)

    def test_balanced_options_abstain_without_access_to_the_key(self):
        self.assertIsNone(nearest_option(["금요일", "목요일", "토요일"]))
        self.assertIsNone(missing_token("오늘은 ＿＿＿.", ["맑아요", "흐려요", "추워요"]))

    def test_unique_unseen_token_can_be_a_distractor(self):
        self.assertEqual(missing_token("저는 ＿＿＿.", ["저는", "학생이에요"]), "학생이에요")
        # A visible token can also legitimately be repeated, e.g. a name.
        self.assertEqual(missing_token("소피? ＿＿＿!", ["소피", "아린"]), "아린")


if __name__ == "__main__":
    unittest.main()
