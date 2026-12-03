import csv
import json
import unittest
from collections import Counter

from tool import build_course_practice_units as practice
from tool import generate_tts
from tool.verify_course_level_fit import skill_links


class CoursePracticeAuthoringTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = practice.read_json(practice.OUTPUT)
        cls.canon = practice.read_json(practice.DATA / "course_levels.json")
        cls.intro = practice.read_json(practice.DATA / "hangul_l00.json")
        cls.units = {unit["id"]: unit for level in cls.catalog["levels"] for unit in level["units"]}
        cls.gates = {level["id"]: level["gate"]["items"] for level in cls.catalog["levels"]}
        cls.items = [t for u in cls.units.values() for t in u["items"]]
        cls.items.extend(t for gate in cls.gates.values() for t in gate)

    def test_national_standard_repair_points_to_published_actions_and_existing_audio(self):
        practice_by_unit = practice.read_json(practice.LESSONS / "goal_practice_national.json")
        additional = {task["id"] for tasks in practice_by_unit.values() for task in tasks}
        source_turns = set()
        for unit in self.units.values():
            sources = [*unit["lessonAudio"]]
            for task in unit["items"] + unit.get("objectivePractice", []):
                if task["id"] not in additional:
                    sources.extend(task.get("audio", []))
            source_turns.update((line["voice"], line["textKo"]) for line in sources)
        for gate in self.gates.values():
            for task in gate:
                source_turns.update((line["voice"], line["textKo"]) for line in task.get("audio", []))
        for uid, tasks in practice_by_unit.items():
            for task in tasks:
                with self.subTest(activity=task["id"]):
                    self.assertIn(task, self.units[uid]["objectivePractice"])
                    self.assertEqual(task["kind"], "selfCheck")
                    self.assertTrue(task["modelKo"].strip())
                    for locale in ("ko", "de", "en"):
                        self.assertTrue(task["prompt"][locale].strip())
                        self.assertTrue(task["feedback"][locale].strip())
                    if task["skill"] == "listening":
                        self.assertTrue(task["audio"])
                        self.assertFalse(task["sourceKo"])
                    if task["skill"] == "speaking":
                        self.assertEqual(task["responseMode"], "recorded")
                    for line in task.get("audio", []):
                        self.assertIn((line["voice"], line["textKo"]), source_turns)
        links = {(r["standard"], r["unit"]): r["primary_skill_items"].split()
                 for r in skill_links(self.units)}
        ledger = practice.LESSONS.parent / "validation/national_standard_repair.tsv"
        with ledger.open(encoding="utf-8", newline="") as stream:
            rows = list(csv.DictReader(stream, delimiter="\t"))
        self.assertEqual(len({r["standard_id"] for r in rows}), 51)
        mapped = set()
        for row in rows:
            self.assertTrue(row["remaining_condition_ko"].strip())
            for uid, aid in zip(row["unit_id"].split(), row["activity_id"].split(), strict=True):
                self.assertIn(aid, links[row["standard_id"], uid])
                mapped.add(aid)
        self.assertTrue(additional <= mapped)

    def test_asset_is_current_and_preserves_canonical_order(self):
        self.assertEqual(self.catalog, practice.build())
        self.assertEqual(len(self.units), 110)
        self.assertEqual(len(self.gates), 13)
        self.assertEqual(list(self.units), [u["id"] for l in self.canon["levels"] for u in l["units"]])
        self.assertEqual(len({t["id"] for t in self.items}), len(self.items))
        for unit in self.units.values():
            uid = unit["id"]
            self.assertEqual([t["id"] for t in unit["items"][:2]], [uid + ".recall", uid + ".transfer"])
            self.assertEqual([t["role"] for t in unit["items"][:2]], ["recall", "transfer"])
            self.assertTrue(unit["lessonAudio"])
            for lang in practice.LANGUAGES:
                self.assertGreater(len(unit["lesson"][lang]), 15)
                self.assertTrue(unit["title"][lang])

    def test_tasks_have_real_choices_or_an_explicit_comparison(self):
        for task in self.items:
            with self.subTest(id=task["id"]):
                self.assertTrue(task["modelKo"].strip())
                for field in ("prompt", "feedback"):
                    self.assertTrue(all(task[field][lang].strip() for lang in practice.LANGUAGES))
                if task["kind"] == "choice":
                    options = task["choices"]
                    self.assertGreaterEqual(len(set(options)), 2)
                    self.assertEqual(len(options), len(set(options)))
                    self.assertEqual(options[task["answerIndex"]], task["modelKo"])
                elif task["kind"] == "dictation":
                    self.assertIn(task["modelKo"], task["accepted"])
                else:
                    self.assertEqual(task["kind"], "selfCheck")
                    self.assertFalse({"accepted", "answerIndex", "choices"} & task.keys())
        for uid, unit in self.units.items():
            if not uid.startswith("L00."):
                self.assertEqual(unit["items"][0]["kind"], "choice")
                self.assertEqual(unit["items"][1]["kind"], "selfCheck")
                self.assertTrue(unit["sentenceGame"], uid)

    def test_all_authored_review_items_and_gate_evidence_survive(self):
        for unit in self.intro["units"]:
            published = self.units[unit["id"]]["items"]
            readings = self.units[unit["id"]]["reading"]
            self.assertEqual([{k: v for k, v in entry.items() if k != "audio"} for entry in readings],
                             unit["reading"])
            self.assertNotIn(unit["transfer"]["word"], [entry["text"] for entry in readings])
            for entry in readings:
                self.assertIn(entry["mode"], ("read_first", "model_first"))
                self.assertEqual(len(entry["audio"]), 1)
                for turn in entry["audio"]:
                    self.assertEqual(turn["textKo"], entry["text"])
                    self.assertIn(turn["voice"], ("male", "female"))
            source_ids = {t.get("sourceId") for t in published}
            for source in unit.get("activities", unit.get("listeningCards", [])):
                self.assertIn(source["id"], source_ids)
            expected = [t["id"] for t in unit.get("cumulativeReview", {}).get("items", [])]
            self.assertEqual(expected, [t["id"] for t in published if t["role"] == "review"])
        published_gate = {item["id"]: item for item in self.gates["L00"]}
        read_aloud = next(section for section in self.intro["gate"]["sections"]
                          if section["kind"] == "read_aloud")
        for card in read_aloud["items"]:
            item = published_gate[card["id"]]
            spelling, sound = card["textKo"], card["modelSoundKo"]
            self.assertEqual(item["sourceKo"], spelling)
            self.assertEqual(item["modelKo"], spelling if sound == spelling else f"{spelling} [{sound}]")
            self.assertEqual([line["textKo"] for line in item["modelAudio"]], [spelling])
        for level in self.canon["levels"][1:]:
            expected = level["gate"]["items"]
            gate = self.gates[level["id"]]
            self.assertEqual([t["id"] for t in expected], [t["id"] for t in gate])
            for src, dst in zip(expected, gate):
                self.assertEqual(dst["criteriaKo"], src["criteriaKo"])
                self.assertEqual(dst["kind"], "dictation" if dst["id"] == "L01.G02" else "selfCheck")
            for review in level["cumulativeReviews"]:
                self.assertIn(review["id"], [t["id"] for t in self.units[review["unitAfter"]]["items"]])
        self.assertEqual(Counter(t["kind"] for t in self.gates["L00"]),
                         {"selfCheck": 12, "dictation": 8, "choice": 6})

    def test_choice_overrides_publish_the_same_question_in_all_three_languages(self):
        for level in self.canon["levels"][1:]:
            for unit in level["units"]:
                question = unit["missionChecks"]["comprehension"].get("choicePrompt")
                if question:
                    self.assertEqual(set(question), {"ko", "de", "en"}, unit["id"])
                    self.assertEqual(self.units[unit["id"]]["items"][0]["prompt"], question)

    def test_floor_dictation_requires_the_requested_numeral_and_unit(self):
        floor = next(item for item in self.units["L01.U06"]["objectivePractice"]
                     if item["id"] == "L01.U06.objective2")
        self.assertIn(floor["modelKo"], floor["accepted"])
        self.assertEqual(set(floor["accepted"]), {"3층", "3 층"})

    def test_only_reviewed_orders_reach_the_published_course_sentences(self):
        with (practice.LESSONS / "sentence_game_orders.tsv").open(encoding="utf-8", newline="") as stream:
            expected = {(r["id"], r["target_ko"], r["alternative_ko"])
                        for r in csv.DictReader(stream, delimiter="\t")}
        published = {(s["id"], s["targetKo"], alternative)
                     for unit in self.units.values() for s in unit.get("sentenceGame", [])
                     for alternative in s.get("acceptedOrders", [])}
        self.assertEqual(published, expected)
        self.assertIn(("L01.U05.satz.expression", "지갑이 어디에 있어요?", "어디에 지갑이 있어요?"), published)
        self.assertFalse(any(sid == "L05.U04.satz.expression" for sid, _, _ in published))

    def test_script_directions_and_dictation_keys_never_become_visible_stimuli(self):
        for task in self.items:
            with self.subTest(id=task["id"]):
                if task["skill"] == "listening":
                    self.assertEqual(task["sourceKo"], "")
                    self.assertTrue(task["audio"])
                if task["kind"] == "dictation":
                    for lang in practice.LANGUAGES:
                        self.assertNotIn(task["modelKo"], task["prompt"][lang])
                for line in task.get("audio", []):
                    self.assertNotRegex(line["textKo"], r"\[|\]|낭독 지시|진행자용|수업용|^[^ ]{1,12}: ")
                    self.assertIn(line["voice"], ("female", "male"))
                    self.assertGreater(line["pauseMs"], 0)
        interview = self.units["L10.U06"]["items"][0]["audio"]
        self.assertEqual([t["speaker"] for t in interview], ["크리스티안", "소피", "크리스티안", "소피", "크리스티안"])
        self.assertEqual(interview[0]["textKo"], "퇴사를 후회하는지 물으러 소피를 만났습니다.")

    def test_client_and_function_authorize_every_exact_voice_text_key(self):
        syllable = self.intro["introduction"]["firstSyllable"]
        pairs = set(generate_tts.collect_course_study_pairs(self.catalog, syllable))
        self.assertIn((generate_tts.auto_voice(syllable), syllable), pairs)
        self.assertIn(("female", "안녕하세요. 저는 마리아예요. 회사원이에요."), pairs)
        selected = self.units["L12.U11"]["sentenceGame"][0]["targetKo"]
        self.assertIn((generate_tts.auto_voice(selected), selected), pairs)
        words = practice.read_json(practice.DATA / "course_practice_words.json")
        for cards in words.values():
            for card in cards:
                pairs.add((card.get("voice") or generate_tts.auto_voice(card["ko"]), card["ko"]))
        for _, line in generate_tts.course_conversation_audio(
            practice.read_json(practice.DATA / "course_intro_roleplay.json"),
            practice.read_json(practice.DATA / "course_scenario_cues.json")
        ):
            pairs.add((line["voice"], line["textKo"]))
        receipt = practice.ROOT / "docs/curriculum/level_canon/course_audio_files.csv"
        with receipt.open(encoding="utf-8-sig", newline="") as stream:
            rows = list(csv.DictReader(stream))
        expected = {generate_tts.cache_relative_path(v, text): text for v, text in pairs}
        self.assertEqual(len(rows), len(expected))
        self.assertEqual({row["cache_path"]: row["korean"] for row in rows}, expected)
        for row in rows:
            self.assertGreater(float(row["decoded_seconds"]), 0, row["cache_path"])
        for path in (practice.DATA / "tts_canonical_manifest.json",
                     practice.ROOT / "functions/tts/canonical_manifest.json"):
            voices = json.loads(path.read_text(encoding="utf-8"))["voices"]
            allowed = {voice: set(hashes) for voice, hashes in voices.items()}
            for voice, text in pairs:
                self.assertIn(generate_tts.cache_sha1(voice, text), allowed[voice], (voice, text))

    def test_historical_dialogue_is_read_and_the_games_practise_modern_speech(self):
        unit = self.units["L12.U11"]
        recall = next(task for task in unit["items"] if task["role"] == "recall")
        self.assertIn("수업용 창작 사극 장면", recall["sourceKo"])
        self.assertIn("스승: 자네가", recall["sourceKo"])
        sentence, = unit["sentenceGame"]
        cloze, = unit["clozeGame"]
        self.assertEqual(sentence["targetKo"], "그 자료, 직접 가져오셨어요?")
        self.assertEqual(cloze["sentenceKo"], "그 자료, 직접 ＿＿＿?")
        self.assertEqual(cloze["answer"], "가져오셨어요")
        self.assertEqual(cloze["de"], "Haben Sie die Unterlagen selbst mitgebracht?")
        self.assertEqual(cloze["en"], "Did you bring those documents yourself?")
        self.assertEqual(set(cloze["distractors"]), {"가져가실래요", "보내드릴까요"})
        words = practice.read_json(practice.DATA / "course_practice_words.json")
        self.assertTrue({"자네", "그대"}.isdisjoint(card["ko"] for card in words["L12.U11"]))
        self.assertIn("제자", unit["wordExamples"])
        for uid, other in self.units.items():
            for game in other.get("sentenceGame", []):
                self.assertNotRegex(game["targetKo"], r"(?<![가-힣])(?:자네|자넨)", uid)
            for game in other.get("clozeGame", []):
                for option in [game["answer"], *game["distractors"]]:
                    self.assertNotRegex(option, r"^(?:자네|자넨)", uid)

    def test_unit_games_use_taught_words_and_examples(self):
        words = practice.read_json(practice.DATA / "course_practice_words.json")
        evidence = practice.LESSONS.parent / "validation/game_words.tsv"
        with evidence.open(encoding="utf-8", newline="") as stream:
            rows = list(csv.DictReader(stream, delimiter="\t"))
        self.assertEqual([(r["unit_id"], r["ko"]) for r in rows],
                         [(uid, w["ko"]) for uid, cards in words.items() for w in cards])
        for r in rows:
            uid = r["unit_id"]
            unit = self.units[uid]
            for lang in ("de", "en"):
                field = r[f"source_{lang}_ui"]
                if field == "reading":
                    self.assertIn(r["ko"], [card["text"] for card in unit["reading"]])
                    source = r["ko"]
                elif field == "lesson." + lang:
                    source = unit["lesson"][lang]
                else:
                    role, key, *index = field.removeprefix(uid + ".").split(".")
                    task = next(t for t in unit["items"] if t["role"] == role)
                    source = task[key][int(index[0])]["textKo"] if key == "audio" else task[key]
                quote = r[f"quote_{lang}_ui"]
                self.assertIn(quote, source, (uid, r["ko"], lang))
                self.assertIn(r["attested_form"], quote, (uid, r["ko"]))
        for uid in words:
            unit = self.units[uid]
            for example in unit.get("sentenceGame", []):
                for lang in ("ko", "de", "en"):
                    self.assertIn(example["targetKo"], unit["lesson"][lang], uid)

    def test_gate_rubrics_are_available_in_both_ui_languages(self):
        for task in self.items:
            if task.get("criteriaKo"):
                for lang in ("de", "en"):
                    self.assertEqual(len(task["criteria"][lang]), len(task["criteriaKo"]), task["id"])
                    self.assertTrue(all(task["criteria"][lang]))


if __name__ == "__main__":
    unittest.main()
