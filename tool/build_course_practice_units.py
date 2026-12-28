"""Publish playable activities and lessons from the 13-stage editorial canon."""
import argparse
import csv
import json
import re
import sys
from pathlib import Path
from zlib import crc32

if __package__:
    from .build_course_levels import choice_prompt, reading_model_text
    from .course_sentence_games import unit_cloze, unit_sentences
    from .generate_tts import auto_voice
else:
    from build_course_levels import choice_prompt, reading_model_text
    from course_sentence_games import unit_cloze, unit_sentences
    from generate_tts import auto_voice


ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "assets/data"
LESSONS = ROOT / "docs/curriculum/level_canon/lessons"
OUTPUT = DATA / "course_practice_units.json"
LANGUAGES = ("ko", "de", "en")


def tr(ko, de, en):
    return dict(zip(LANGUAGES, (ko, de, en)))


def joined(*parts):
    return {lang: "\n\n".join(part[lang] for part in parts) for lang in LANGUAGES}


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def editorial_rows(name):
    with (LESSONS / name).open(encoding="utf-8", newline="") as stream:
        rows = list(csv.DictReader(stream, delimiter="|"))
    result = {row["unit"]: row for row in rows}
    if len(result) != len(rows) or any(None in r or not all(r.values()) for r in rows):
        raise ValueError(f"{name}: ambiguous or incomplete editorial record")
    return result


# Casting for these new workbook scenes. Only the Korean utterance enters TTS.
VOICES = {"소피": "female", "아린": "female", "마리아": "female", "크리스티안": "male",
          "현우": "male", "직원": "male", "상담원": "male", "담당자": "female",
          "안내 방송": "female", "안내 직원": "male", "의사": "female",
          "주민": "female", "상대역": "male", "낭독": "female"}


def audio(text, speaker="낭독", pause=500):
    return {"textKo": text, "speaker": speaker, "voice": VOICES[speaker], "pauseMs": pause}


def spoken_turns(uid, source):
    turns = []
    for line in source.splitlines():
        match = re.fullmatch(r"([가-힣 ]+)(?:\(내레이션\))?: (.+)", line)
        if match:
            speaker, utterance = match.groups()
            turns.append(audio(utterance, speaker))
    if turns:
        return turns
    # These are narrated reports with a single editorial header instead of role labels.
    if uid == "L08.G01":
        header, spoken = source.split("\n", 1)
        assert header == "수업용 가상 지역 뉴스 낭독 대본"
    elif uid == "L10.G02":
        header, spoken = source.split("] ", 1)
        assert header.startswith("[수업용 창작")
    else:
        raise ValueError(f"{uid}: mark the spoken material in the listening source")
    return [audio(spoken)]


def item(uid, kind, skill, prompt, source, model, feedback, **extra):
    return {"id": uid, "kind": kind, "skill": skill, "prompt": prompt,
            "sourceKo": source, "modelKo": model, "feedback": feedback, **extra}


def alternatives(uid, model, alternatives_ko):
    if len(set([model, *alternatives_ko])) != 1 + len(alternatives_ko):
        raise ValueError(f"{uid}: choices must be distinct")
    index = crc32(uid.encode()) % (len(alternatives_ko) + 1)
    options = list(alternatives_ko)
    options.insert(index, model)
    return {"choices": options, "answerIndex": index}


def response_choices(uid, sample, row):
    if row["answer"] != sample:
        raise ValueError(f"{uid}: review options against the changed model answer")
    return alternatives(uid, sample, [row["wrong_a"], row["wrong_b"]])


def display_text(text):
    # Keep headings and the actual source, omit facilitator-only preambles.
    return re.sub(r"^\[수업용 창작[^\]]*\]\s*", "", text)


def first_regular_items():
    uid = "L01.U01"
    badge = "마리아 · 회사원"
    recall = item(uid + ".recall", "choice", "listening",
                  tr("소개를 듣고 이름과 직업이 모두 맞는 명찰을 고르세요.",
                     "Hör die Vorstellung an. Auf welchem Namensschild stimmen Name und Beruf?",
                     "Listen to the introduction. Which badge has the right name and occupation?"),
                  "", badge,
                  tr("인사 뒤에 이름 마리아가 나오고, 마지막에 회사원이라고 했어요.",
                     "Nach der Begrüßung hörst du den Namen 마리아 und am Ende den Beruf 회사원.",
                     "After the greeting you hear the name 마리아 and at the end the occupation 회사원."),
                  audio=[audio("안녕하세요. 저는 마리아예요. 회사원이에요.")],
                  **alternatives(uid, badge, ["마리아 · 의사", "현우 · 회사원", "현우 · 의사"]))
    role = item(uid + ".transfer", "selfCheck", "speaking",
                tr("새 짝에게 인사하고 이름, 나라, 직업을 소개하세요. 짝의 이름도 물어보세요. 카드나 자기 정보를 써도 돼요.",
                   "Begrüße dein Gegenüber, nenne deinen Namen, dein Land und deinen Beruf. Frag auch nach dem Namen der anderen Person. Nutze die Karte oder eigene Angaben.",
                   "Greet your partner, introduce your name, country and occupation, then ask their name. Use the role card or your own details."),
                "아린 · 한국 · 의사", "안녕하세요. 저는 아린이에요. 한국 사람이에요. 의사예요. 이름이 뭐예요?",
                tr("인사, 이름, 나라, 직업, 상대의 이름을 묻는 말을 확인해요. 아린이에요처럼 저는을 빼도 돼요.",
                   "Prüfe Begrüßung, Namen, Land, Beruf und die Frage nach dem Namen. Auch 아린이에요 ohne 저는 passt.",
                   "Check your greeting, name, country, occupation and question. 아린이에요 also works without 저는."))
    return [recall, role]


def regular_items(unit, row):
    uid = unit["id"]
    if uid == "L01.U01":
        recall, transfer = first_regular_items()
        # All four badges form a balanced name-by-job grid in this first lesson.
        if row["answer"] != recall["modelKo"] or not set((row["wrong_a"], row["wrong_b"])) <= set(recall["choices"]):
            raise ValueError("Check the first-meeting badges against the manuscript")
        return [recall, transfer]
    source = unit["missionSourceKo"]
    recall = unit["missionChecks"]["comprehension"]
    production = unit["missionChecks"]["production"]
    listening = recall["skill"] == "listening"
    stimulus = "" if listening else display_text(source)
    clips = {"audio": spoken_turns(uid, source)} if listening else {}
    production_clips = clips
    if "sourceAudioTurns" in production:
        selected = [clips["audio"][index] for index in production["sourceAudioTurns"]]
        production_clips = {"audio": selected} if selected else {}
    model = recall["sampleAnswerKo"]
    # The manuscript asks an open question. Here the learner selects a reply to it.
    return [
        item(uid + ".recall", "choice", recall["skill"], choice_prompt(recall),
             stimulus, model, recall["feedback"], **response_choices(uid, model, row), **clips),
        item(uid + ".transfer", "selfCheck", production["skill"], production["prompt"],
             # L06.U02 explicitly asks learners to recall the sequence without subtitles.
             production.get("sourceKo", "" if uid == "L06.U02" else stimulus), production["sampleAnswerKo"],
             production["feedback"], **production_clips),
    ]


def regular_lesson(unit, row):
    notes = next(n["textKo"] for n in unit["teachingNotes"] if n["labelKo"].startswith("핵심 표현"))
    example = notes.split(" / ")[int(row["example"]) - 1]
    example = re.sub(r"\s*\([^)]*\)\s*$", "", example).strip()
    sounds = [audio(line) for line in example.split(" → ")]
    note = tr(*(row[f"note_{lang}"] for lang in LANGUAGES))
    lesson = joined(tr(example, example, example), note)
    if unit["id"] == "L01.U01":
        lesson = joined(first_meeting(), lesson)
    return lesson, sounds


def first_meeting():
    """Keep the original first meeting and the occupation lookup for the role card."""
    manuscript = (LESSONS / "L01_U01.md").read_text(encoding="utf-8").split("## 2 ·", 1)[0]
    dialog, words = [], []
    for line in manuscript.splitlines():
        if not line.startswith("|"):
            continue
        fields = [cell.strip() for cell in line.strip("|").split("|")]
        if len(fields) == 4 and fields[0] in ("소피", "크리스티안"):
            dialog.append(fields)
        if len(fields) == 3 and fields[0] not in ("한국어", "---"):
            words.append(fields)
    if len(dialog) != 4 or len(words) != 4:
        raise ValueError("Review the changed first-meeting manuscript and its vocabulary table")
    names = {"소피": "Sophie", "크리스티안": "Christian"}
    paragraphs = {}
    for i, lang in enumerate(LANGUAGES):
        lines = []
        for speaker, ko, de, en in dialog:
            lines.append(f"{speaker if lang == 'ko' else names[speaker]} · {ko}")
            if lang != "ko":
                lines.append(de if lang == "de" else en)
        vocabulary = " · ".join(w[0] for w in words) if lang == "ko" else "\n".join(
            f"{w[0]} ({w[i]})" for w in words)
        paragraphs[lang] = "\n".join(lines) + "\n\n" + vocabulary
    return paragraphs


INTRO_TITLES = [
    ("Himmel, Erde und Mensch", "Heaven, earth and a person"),
    ("Konsonanten und Mundformen", "Consonants and mouth shapes"),
    ("Verwandte Konsonanten", "Related consonants"),
    ("Vokale mit zusätzlichen Strichen", "Adding strokes to vowels"),
    ("Zusammengesetzte Vokale", "Compound vowels"),
    ("Doppelte Konsonanten", "Double consonants"),
    ("Konsonanten am Silbenende", "Final consonants"),
    ("Wenn Laute sich verbinden", "Linking sounds"),
    ("Schilder lesen", "Reading street signs"),
]

# Model words come from the worked examples; the transfer card is withheld until practice.
INTRO_SOUNDS = [
    ["아", "어", "오", "우", "으", "이"], ["나", "무"], ["다", "타"],
    ["아", "야", "어", "여", "오", "요", "우", "유"], ["과", "귀"], ["가", "카", "까", "사", "싸"],
    ["바", "밥", "꽃"], ["옷", "옷이", "좋아요", "읽어요"], ["출구", "화장실"],
]

INTRO_START = [
    tr("첫소리 ㅇ은 여기서 소리가 없어요. ㅇ 오른쪽에 ㅏ를 놓으면 아, 아래에 ㅗ를 놓으면 오예요. 아이는 아와 이 두 칸이에요. 각 칸을 짚으며 읽어 봐요.",
       "Am Silbenanfang ist ㅇ hier stumm. Mit ㅏ rechts entsteht 아, mit ㅗ darunter 오. 아이 („Kind“) besteht aus 아 und 이. Zeig beim Lesen auf beide Blöcke.",
       "At the start of these syllables ㅇ is silent. Put ㅏ to its right to make 아, or ㅗ below it to make 오. 아이 (“child”) has two blocks, 아 and 이. Point to each one as you read."),
    tr("ㅁ은 입 모양을 본뜬 글자예요. 입술을 붙여 마를 시작해요. ㄴ과 ㅏ는 나, ㅁ과 ㅜ는 무. 이제 나무를 한 칸씩 짚으며 혼자 읽어 보세요.",
       "Die Form ㅁ stellt den Mund dar. Schließ für den Anfang von 마 die Lippen. ㄴ und ㅏ ergeben 나, ㅁ und ㅜ ergeben 무. Lies nun 나무 selbst und zeig auf jeden Block.",
       "The shape ㅁ represents the mouth. Close your lips to start 마. ㄴ and ㅏ make 나, and ㅁ and ㅜ make 무. Now read 나무 yourself, pointing to each block."),
]


def intro_transfer(index, intro):
    uid = intro["id"] + ".transfer"
    word = intro["transfer"]["word"]
    card = intro.get("transferCard")
    source = card["displayKo"] if card else word
    prompts = [
        tr("둘째 칸에서 ㅣ는 ㅇ의 어느 쪽에 있나요? 화살표를 고르세요.", "Wo steht ㅣ im zweiten Block, vom ㅇ aus gesehen? Wähle den Pfeil.", "In the second block, where is ㅣ relative to ㅇ? Choose the arrow."),
        tr("이름표를 읽고 나무 바로 앞에 오는 음절을 고르세요.", "Lies das Schild. Welche Silbe steht direkt vor 나무?", "Read the label. Which syllable comes just before 나무?"),
        tr("첫 칸을 읽고 첫 자음만 고르세요.", "Lies den ersten Block. Welcher Konsonant steht am Anfang?", "Read the first block. Which consonant starts it?"),
        None, None,
        tr("첫 칸의 첫 자음은 무엇인가요?", "Welcher Konsonant steht am Anfang des ersten Blocks?", "Which consonant starts the first block?"),
        None,
        tr("이 말을 이어 읽으면 어떻게 들리나요?", "Wie klingt das Wort, wenn du die Silben verbindest?", "How does the word sound when you link its syllables?"),
        None,
    ]
    sets = [
        ("→", ["↓", "←"]), ("소", ["고", "모"]), ("ㅍ", ["ㅂ", "ㅌ"]), ("2", ["1", "3"]),
        ("위", ["사"]), ("ㅉ", ["ㅈ", "ㅊ"]), ("발", ["바", "팔"]), ("우러요", ["울러요", "우어요"]),
        ("↑", ["←", "→"]),
    ]
    extra_feedback = [
        tr("둘째 칸 이는 ㅇ 오른쪽에 ㅣ가 있어요. 오이는 채소 이름이에요.",
           "Im zweiten Block 이 steht ㅣ rechts neben ㅇ. 오이 heißt Gurke.",
           "In the second block 이, ㅣ is to the right of ㅇ. 오이 means cucumber."),
        tr("소와 나무를 이으면 소나무예요. 소나무는 나무의 한 종류예요.",
           "Lies 소 und dann 나무. Zusammen ergibt das 소나무, eine Kiefer.",
           "Read 소 followed by 나무. Together they make 소나무, a pine tree."),
    ]
    model, wrong = sets[index]
    return item(uid, "choice", "reading", prompts[index] or card["prompt"], source, model,
                card["feedback"] if card else extra_feedback[index], modelAudio=[audio(word)],
                **alternatives(uid, model, wrong))


def intro_unit(unit, intro, index):
    uid = unit["id"]
    activities = intro.get("activities", intro.get("listeningCards"))
    recall = next(a for a in activities if a["kind"] == "listen_choice")
    target, = recall["modelKo"]
    options = recall["optionsKo"]
    first = item(uid + ".recall", "choice", "listening", recall["prompt"], "", target,
                 recall["feedback"], choices=options, answerIndex=options.index(target),
                 audio=[audio(target)], sourceId=recall["id"])
    exercises = [first, intro_transfer(index, intro)]
    for task in activities:
        if task is not recall:
            exercise = intro_activity(uid, task)
            exercise["role"] = "practice"
            exercises.append(exercise)
    if "cumulativeReview" in intro:
        for task in intro["cumulativeReview"]["items"]:
            exercise = intro_activity(uid, task)
            exercise["role"] = "review"
            exercises.append(exercise)
    lesson = INTRO_START[index] if index < 2 else intro["explanation"]
    return {"title": tr(unit["titleKo"], *INTRO_TITLES[index]), "lesson": lesson,
            "lessonAudio": [audio(s) for s in INTRO_SOUNDS[index]],
            "items": exercises}


def intro_activity(unit_id, task):
    source_id = task["id"]
    uid = source_id if source_id.startswith("L00.") else f"{unit_id}.{source_id}"
    kind, words = task["kind"], task["modelKo"]
    model, prompt, feedback = " ".join(words), task["prompt"], task["feedback"]
    if kind == "listen_choice":
        return item(uid, "choice", "listening", prompt, "", model, feedback,
                    choices=task["optionsKo"], answerIndex=task["optionsKo"].index(model),
                    audio=[audio(model)], sourceId=source_id)
    if kind == "dictation":
        prompt = tr("낱말이나 음절을 듣고 들린 순서대로 입력하세요. 항목 사이에 한 칸을 띄우세요.",
                    "Hör die Wörter oder Silben an. Tippe sie in der gehörten Reihenfolge mit einem Leerzeichen dazwischen.",
                    "Listen to the words or syllables. Type them in order with a space between them.")
        return item(uid, "dictation", "listening", prompt, "", model, feedback,
                    accepted=[model, ", ".join(words), ",".join(words), "\n".join(words)],
                    audio=[audio(w, pause=1100) for w in words], sourceId=source_id)
    if kind == "read_aloud":
        return item(uid, "selfCheck", "speaking", prompt, " · ".join(words), model,
                    feedback, modelAudio=[audio(w) for w in words], sourceId=source_id)
    if kind in ("handwriting", "assembly"):
        if uid in ("L00.U08.1", "L00.R08.1"):
            sentence = "이 초록색 옷이 예뻐요."
            context = tr(f"문장에서도 들어 보세요. {sentence}",
                         f"Hör dir 옷이 im Satz an: {sentence} (Dieses grüne Kleidungsstück ist hübsch.)",
                         f"Hear 옷이 in a sentence: {sentence} (This green piece of clothing is pretty.)")
            return item(uid, "selfCheck", "writing", prompt, "", model, joined(feedback, context),
                        responseMode="handwritten", modelAudio=[audio(sentence)], sourceId=source_id)
        return item(uid, "selfCheck", "writing", prompt, "", model, feedback,
                    responseMode="handwritten", sourceId=source_id)
    raise ValueError(f"{uid}: unknown Hangul activity {kind}")


def intro_gate(gate):
    result = []
    for section in gate["sections"]:
        for task in section["items"]:
            uid, prompt, feedback = task["id"], section["prompt"], section["feedback"]
            rule = {"criteriaKo": [section["criteriaKo"]], "criteria": section["criteria"]}
            kind = section["kind"]
            if kind == "dictation":
                model = task["answerKo"]
                result.append(item(uid, "dictation", "listening", joined(prompt, task["cue"]), "",
                                   model, feedback, audio=[audio(task["scriptKo"])], accepted=[model], **rule))
            elif kind == "listen_choice":
                target = task["answerKo"]
                options = task["optionsKo"]
                result.append(item(uid, "choice", "listening", prompt, "", target, feedback,
                                   audio=[audio(task["scriptKo"])], choices=options,
                                   answerIndex=options.index(target), **rule))
            elif kind == "read_aloud":
                result.append(item(uid, "selfCheck", "speaking", prompt, task["textKo"],
                                   reading_model_text(task), feedback, modelAudio=[audio(task["textKo"])], **rule))
            elif kind in ("sign", "name"):
                result.append(item(uid, "selfCheck", "reading" if kind == "sign" else "writing",
                                   prompt, task["displayKo"], task["sampleAnswerKo"], feedback,
                                   responseMode="spoken" if kind == "sign" else "handwritten", **rule))
            else:
                raise ValueError(f"Unknown introductory gate section: {kind}")
    return result


def partner_exchange(task):
    """Keep the learner's role card visible and reveal one partner turn at a time."""
    if "partnerTurns" in task:
        return display_text(task["sourceKo"]), [
            audio(line["textKo"], line["speaker"]) for line in task["partnerTurns"]]
    card, turns = [], []
    for line in display_text(task["sourceKo"]).splitlines():
        label, separator, utterance = line.partition(": ")
        speaker = {"손님이 주문한 뒤, 직원": "직원", "직원(첫 질문)": "직원",
                   "직원(손님 답변 후)": "직원", "소피의 다음 말": "소피",
                   "청중의 질문": "주민"}.get(label, label)
        if separator and speaker in VOICES:
            turns.append(audio(utterance.strip("“”"), speaker))
        else:
            card.append(line)
    return "\n".join(card), turns


def reviewed_items(tasks):
    result = []
    for task in tasks:
        uid, skill, source = task["id"], task["skill"], task["sourceKo"]
        if "choices" in task:
            choices = task["choices"]
            answer = task["sampleAnswerKo"]
            if (not isinstance(choices, list) or len(choices) < 2
                    or not all(isinstance(choice, str) and choice.strip() for choice in choices)
                    or len(set(choices)) != len(choices) or answer not in choices):
                raise ValueError(f"{uid}: expected distinct choices including the reviewed answer")
            result.append(item(uid, "choice", skill, task["prompt"], display_text(source), answer,
                               task["feedback"], choices=choices, answerIndex=choices.index(answer),
                               criteriaKo=task["criteriaKo"], criteria=task["criteria"]))
            continue
        listening = skill == "listening" or task.get("sourceMode") == "listening"
        fixed_price = uid == "L01.G02"
        stimulus = "" if listening else display_text(source)
        media = {}
        if listening:
            media["audio"] = spoken_turns(uid, source)
        elif skill == "speaking":
            stimulus, turns = partner_exchange(task)
            if turns:
                media["partnerAudio"] = turns
                if uid == "L12.G02":
                    media["learnerOpens"] = True
        if skill == "speaking" or uid == "L07.G03":
            media["responseMode"] = "recorded"
        result.append(item(uid, "dictation" if fixed_price else "selfCheck", skill, task["prompt"],
                           stimulus, task["sampleAnswerKo"],
                           task["feedback"], criteriaKo=task["criteriaKo"], criteria=task["criteria"],
                           **({"accepted": [amount + suffix for amount in ("2500", "2,500", "2.500", "2 500")
                                            for suffix in ("원", " 원")]} if fixed_price else {}),
                           **media))
    return result


def attach_intro_reading(intro, levels):
    # Prefer the same recording heard in this course. The remaining lookup
    # uses the app's deterministic vocabulary voice, verified in the bucket.
    voices = {}
    for level in levels:
        tasks = list(level["gate"]["items"])
        for unit in level["units"]:
            tasks.extend(unit["items"])
            for line in unit["lessonAudio"]:
                voices.setdefault(line["textKo"], set()).add(line["voice"])
            for sentence in unit.get("sentenceGame", []):
                text = sentence["targetKo"]
                voices.setdefault(text, set()).add(auto_voice(text))
        for task in tasks:
            for line in (*task.get("audio", []), *task.get("modelAudio", [])):
                voices.setdefault(line["textKo"], set()).add(line["voice"])
    for cards in read_json(DATA / "course_practice_words.json").values():
        for card in cards:
            voices.setdefault(card["ko"], set()).add(card.get("voice") or auto_voice(card["ko"]))

    for unit, manuscript in zip(levels[0]["units"], intro["units"], strict=True):
        assert unit["id"] == manuscript["id"]
        rows = []
        for entry in manuscript["reading"]:
            text = entry["text"]
            options = voices.get(text, set())
            voice = auto_voice(text)
            if options and voice not in options:
                voice, = options
            clip = {**audio(text), "voice": voice}
            rows.append({**entry, "audio": [clip]})
        unit["reading"] = rows


def build():
    canon = read_json(DATA / "course_levels.json")
    intro = read_json(DATA / "hangul_l00.json")
    instructions = editorial_rows("practice_instruction.psv")
    distractors = editorial_rows("recall_distractors.psv")
    examples = {}
    evidence_file = LESSONS.parent / "validation/game_words.tsv"
    with evidence_file.open(encoding="utf-8", newline="") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            examples.setdefault(row["unit_id"], {})[row["ko"]] = {
                "form": row["attested_form"], "de": row["quote_de_ui"], "en": row["quote_en_ui"]}
    objectives = {}
    for path in sorted(LESSONS.glob("goal_practice_*.json")):
        for unit_id, items in read_json(path).items():
            if not items or any(
                task["role"] != "objective" or not task["id"].startswith(unit_id + ".") for task in items
            ):
                raise ValueError(f"{path.name}: invalid objective tasks for {unit_id}")
            merged = objectives.setdefault(unit_id, [])
            merged.extend(items)
            if len({item["id"] for item in merged}) != len(merged):
                raise ValueError(f"{path.name}: duplicate objective task ID for {unit_id}")
    allocations = {}
    with (LESSONS.parent / "unit_vocab_allocation.csv").open(encoding="utf-8", newline="") as stream:
        for row in csv.DictReader(stream):
            field = {"핵심": "coreWords", "확장": "extensionWords"}[row["role"]]
            allocations.setdefault(row["unit_id"], {}).setdefault(field, []).append(row["word"])
    levels = []
    for level in canon["levels"]:
        lid, label = level["id"], level["display"]
        introductory = lid == "L00"
        units = []
        for index, unit in enumerate(level["units"]):
            uid = unit["id"]
            out = {k: unit[k] for k in ("id", "titleKo", "missionKo")}
            out["legacyTaskIds"] = unit["taskIds"]
            out["wordExamples"] = examples.pop(uid)
            if uid == "L01.U01":
                # Both lines are introduced in the meeting before opening the word web.
                for word, phrase in {
                    "이름": tr("이름이 뭐예요?", "Wie heißen Sie?", "What’s your name?"),
                    "학생": tr("학생이에요.", "Ich bin Student. (Hier spricht Christian, ein Austauschstudent.)",
                             "I’m a student. (Christian is an exchange student.)"),
                }.items():
                    out["wordExamples"][word].update(
                        phrase=phrase["ko"], phraseDe=phrase["de"], phraseEn=phrase["en"])
            if uid in objectives:
                out["objectivePractice"] = objectives.pop(uid)
            if introductory:
                source = intro["units"][index]
                assert source["id"] == uid
                out.update(intro_unit(unit, source, index))
                out["newLetters"] = source["newLetters"]
            else:
                instruction = instructions.pop(uid)
                out.update(allocations.pop(uid))
                out["usageNote"] = {lang: instruction["note_" + lang] for lang in LANGUAGES}
                out["title"] = tr(unit["titleKo"], instruction["title_de"], instruction["title_en"])
                out["lesson"], out["lessonAudio"] = regular_lesson(unit, instruction)
                out["sentenceGame"] = unit_sentences(unit)
                out["clozeGame"] = unit_cloze(uid, out["sentenceGame"])
                for sentence in out["sentenceGame"]:
                    target = sentence["targetKo"]
                    for lang, gloss_key in (("ko", None), ("de", "promptDe"), ("en", "promptEn")):
                        if target not in out["lesson"][lang]:
                            example = target if not gloss_key else target + "\n" + sentence[gloss_key]
                            out["lesson"][lang] += "\n\n" + example
                out["items"] = regular_items(unit, distractors.pop(uid))
                for review in reviewed_items(t for t in level.get("cumulativeReviews", [])
                                             if t["unitAfter"] == uid):
                    review["role"] = "review"
                    out["items"].append(review)
            out["items"][0]["role"] = "recall"
            out["items"][1]["role"] = "transfer"
            units.append(out)
        title = tr(label, "Einführung", "Introduction") if introductory else tr(label, label, label)
        gate = intro_gate(intro["gate"]) if introductory else reviewed_items(level["gate"]["items"])
        for task in gate:
            task["role"] = "gate"
        levels.append({"id": lid, "display": label, "title": title, "units": units,
                       "gate": {"id": level["gate"]["id"], "items": gate}})
    if instructions or distractors or allocations or examples or objectives:
        raise ValueError("An authored unit has no matching curriculum unit")
    attach_intro_reading(intro, levels)
    copy = read_json(LESSONS / "practice_item_copy.json")
    for level in levels:
        for owner in [*level["units"], level["gate"]]:
            for task in owner["items"]:
                for field, texts in copy.pop(task["id"], {}).items():
                    task[field].update(texts)
    if copy:
        raise ValueError(f"Unmatched practice instructions: {list(copy)}")
    return {"schemaVersion": 1, "levels": levels}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    payload = json.dumps(build(), ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_text(encoding="utf-8") != payload:
            sys.exit("course_practice_units.json needs rebuilding")
    else:
        OUTPUT.write_text(payload, encoding="utf-8")


if __name__ == "__main__":
    main()
