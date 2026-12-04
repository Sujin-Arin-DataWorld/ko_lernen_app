import unittest

from tool.audit_course_level_depth import Text, activity_load_row, clause_boundaries, measures


class CourseClauseAuditTest(unittest.TestCase):
    def test_auxiliaries_and_discourse_words_do_not_add_clauses(self):
        self.assertEqual(clause_boundaries("그리고 밥을 먹고 싶어요."), [])
        self.assertEqual(clause_boundaries("눈이 와서 집에 있어요."), [("와서", "아서")])
        self.assertEqual(clause_boundaries("숙제를 끝낸 뒤 친구를 만났어요."), [("끝낸", "뒤")])
        self.assertEqual(clause_boundaries("감기에 걸려서 학교에 못 갔어요."), [("걸려서", "어서")])
        self.assertEqual(clause_boundaries("한 달 동안 쉬어요."), [])

    def test_a1_connectives_and_b1_boundaries_are_flagged_per_sentence(self):
        examples = [
            Text("L01", "A1", "조립 새 상황", "allowed", "늦어서 미안해요."),
            Text("L02", "A1", "조립 새 상황", "a1-connector", "비가 오니까 집에 있어요."),
            Text("L05", "B1", "조립 새 상황", "long", "밥을 먹고 배가 불러서 쉬는데 전화가 왔어요."),
            Text("L06", "B1", "과제 지시문", "instruction", "먹고 씻고 치우고 나가세요. 무슨 말이에요?"),
        ]
        allowed, connector, long_example, first_prompt, last_prompt = measures(examples)
        self.assertEqual((allowed["clause_candidates"], allowed["flag"]), (2, ""))
        self.assertEqual(connector["flag"], "A1 두 절 연결 어미 확인")
        self.assertEqual((long_example["clause_candidates"], long_example["flag"]), (4, "절 수 상한 후보"))
        self.assertEqual((first_prompt["sentences_in_item"], first_prompt["flag"]), (2, ""))
        self.assertEqual(last_prompt["sentence_index"], 2)

    def test_a2_marks_reported_speech_and_short_sequential_clauses(self):
        short = Text("L04", "A2", "조립 W1 예문", "short", "역에서 내려 가족에게 연락했어요.")
        quote = Text("L04", "A2", "조립 W1 예문", "quote", "도착했다고 연락했어요.")
        long = Text("L04", "A2", "조립 W1 예문", "long", "역에서 내려 도착했다고 연락했어요.")
        a, b, c = measures([short, quote, long])
        self.assertEqual((a["clause_candidates"], a["flag"]), (2, ""))
        self.assertEqual((b["clause_candidates"], b["flag"]), (2, "A2 예문 간접 인용 급수 확인"))
        self.assertEqual((c["clause_candidates"], c["flag"]), (3, "절 수 상한 후보"))

    def test_workload_keeps_paragraphs_playback_turns_and_required_replies_distinct(self):
        task = {
            "id": "L04.G01", "kind": "selfCheck", "skill": "speaking", "learnerOpens": True,
            "sourceKo": "자료가 있어요. 두 문장을 읽어요.\n\n그리고 찾아요.",
            "prompt": {"ko": "먼저 말하세요.", "de": "Sprich zuerst.", "en": "Speak first."},
            "criteria": {"ko": ["제안한다.", "답을 조정한다."]},
            "audio": [
                {"speaker": "가", "textKo": "안녕하세요.", "pauseMs": 300},
                {"speaker": "가", "textKo": "여기 앉으세요.", "pauseMs": 500},
                {"speaker": "나", "textKo": "고맙습니다."},
            ],
            "partnerAudio": [
                {"speaker": "가", "textKo": "여기 앉으세요.", "pauseMs": 400},
                {"speaker": "가", "textKo": "여기가 편해요."},
            ],
        }
        row = activity_load_row("L04", "A2", "", "gate", task)
        self.assertEqual((row["source_paragraphs"], row["source_sentences"], row["rubric_points"]), (2, 3, 2))
        self.assertEqual((row["input_clips"], row["input_speaker_turns"], row["input_configured_pause_ms"]), (3, 2, 800))
        self.assertEqual((row["partner_clips"], row["learner_response_turns"], row["partner_configured_pause_ms"]), (2, 3, 400))


if __name__ == "__main__":
    unittest.main()
