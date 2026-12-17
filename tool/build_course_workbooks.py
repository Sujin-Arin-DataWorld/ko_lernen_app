"""Render the authoring catalogs as readable lessons with separate facilitator keys."""
import argparse
import os

if __package__:
    from .build_course_levels import ASSETS, CANON, read_json, reading_model_text
    from .course_sentence_games import variant_glosses
else:
    from build_course_levels import ASSETS, CANON, read_json, reading_model_text
    from course_sentence_games import variant_glosses

BOOKS = CANON / "lessons" / "workbooks"
SKILLS = {"reading": "읽기", "listening": "듣기", "speaking": "말하기", "writing": "쓰기",
          "assembly": "글자 조립", "read_aloud": "소리 내어 읽기", "listen_choice": "듣고 고르기",
          "dictation": "받아쓰기", "handwriting": "손으로 쓰기", "sign": "간판 읽기", "name": "이름 쓰기"}


def copy(value):
    return "\n\n".join(f"**{lang.upper()}** {value[lang]}" for lang in ("ko", "de", "en"))


def folded(label, body):
    return f"<details>\n<summary>{label}</summary>\n\n{body}\n\n</details>"


def stimulus(text, listen=False):
    lines = "<br>\n".join(f"> {line}" for line in text.splitlines())
    return folded("진행자용 듣기 대본", lines) if listen else lines


def answer(sample, feedback, criteria=()):
    parts = [f"**정답·응답 예** {sample}"]
    if criteria:
        parts.append("\n".join("- " + c for c in criteria))
    parts.append(copy(feedback))
    return folded("응답 후 열기 · 모범답과 피드백", "\n\n".join(parts))


def assessment(item, number):
    parts = [f"#### {number} · {SKILLS[item['skill']]}", copy(item["prompt"]),
             stimulus(item["sourceKo"], item.get("sourceMode", item["skill"]) == "listening")]
    if "choices" in item:
        parts.append("\n".join(f"{i}. {choice}" for i, choice in enumerate(item["choices"], start=1)))
    if "partnerScriptKo" in item:
        parts.append(folded("진행자용 상대역 대본", stimulus(item["partnerScriptKo"])))
    parts.append(answer(item["sampleAnswerKo"], item["feedback"], item["criteriaKo"]))
    return parts


def objective_exercise(item, title):
    out = [f"### {title} · {SKILLS[item['skill']]}", copy(item["prompt"])]
    if image := item.get("sourceImage"):
        relative = os.path.relpath(ASSETS.parent.parent / image, BOOKS).replace(os.sep, "/")
        out.append(f"![편집용 컷 카드]({relative})")
    if motion := item.get("sourceAnimation"):
        relative = os.path.relpath(ASSETS.parent.parent / motion, BOOKS).replace(os.sep, "/")
        out.append(f"[무음 장면 I·II·III 보기]({relative})")
    if item.get("audio"):
        script = "\n".join(f"{line['speaker']}: {line['textKo']}" for line in item["audio"])
        out.append(stimulus(script, listen=True))
    learner_opens = item.get("learnerOpens", False)
    if learner_opens and item.get("partnerAudio"):
        out.append("첫 차례에는 학습자가 먼저 말한다.")
    for number, line in enumerate(item.get("partnerAudio", []), start=2 if learner_opens else 1):
        out.append(folded(f"진행자용 상대역 · {number}차례", stimulus(line["textKo"])))
    if item["sourceKo"]:
        source = stimulus(item["sourceKo"])
        out.append(folded("장면 설명으로 풀기", source) if motion else source)
    if item.get("choices"):
        out.append("\n".join(f"{i}. {choice}" for i, choice in enumerate(item["choices"], start=1)))
    model = item["modelKo"]
    if item.get("partnerAudio"):
        model = model.replace("\n", "<br>\n")
    out.append(answer(model, item["feedback"], item.get("criteriaKo", [])))
    return out


def transfer_practice_by_unit():
    transfers = {}
    for path in sorted((CANON / "lessons").glob("goal_practice_transfer_*.json")):
        for unit_id, items in read_json(path).items():
            transfers.setdefault(unit_id, []).extend(items)
    return transfers


def regular(level, standard_practice=None, depth_practice=None, variants=None, listening_practice=None,
            standard_extensions=None, transfer_practice=None):
    if standard_practice is None:
        standard_practice = read_json(CANON / "lessons" / "goal_practice_national.json")
    if depth_practice is None:
        depth_practice = read_json(CANON / "lessons" / "goal_practice_depth.json")
    if variants is None:
        variants = variant_glosses()
    if listening_practice is None:
        listening_practice = read_json(CANON / "lessons" / "goal_practice_listening_phase2.json")
    if standard_extensions is None:
        standard_extensions = read_json(CANON / "lessons" / "goal_practice_standard_extensions.json")
    if transfer_practice is None:
        transfer_practice = transfer_practice_by_unit()
    out = [f"# {level['display']} 수업 원고", "[전체 교재](../README.md)",
           "듣기에서는 진행자가 접힌 대본을 읽어 준다. 학습자가 먼저 답한 뒤 피드백을 연다. "
           "열린 과제에서는 맥락에 맞는 다른 응답도 가능하다.",
           "## 이 단계를 마치면", "\n".join("- " + goal["ko"] for goal in level["canDo"])]
    objectives = {goal["id"]: goal["ko"] for goal in level["canDo"]}
    out.extend(["## 이 반단계의 콘텐츠 기준", level["placementCriterionKo"],
                "단원의 ‘배정 근거’에는 이번 미션이 연습하는 졸업 목표를 연결했다. 두 점검에서 실제로 요구하는 행동은 각 문항에 나온다. "
                "[단계 경계와 어휘·표현 판정 기준](../../README.md)"])
    for unit in level["units"]:
        out.extend([f"## {unit['id']} · {unit['titleKo']}", unit["missionKo"]])
        for note in unit["teachingNotes"]:
            if note["labelKo"] == "표준":
                aims = [objectives[key] for key in unit["canDoIds"]]
                out.append(folded("배정 근거 · 주제, 기능, 단원 목표", note["textKo"] + "\n\n"
                                  + "\n".join(f"- {aim}" for aim in aims)))
                continue
            out.append(f"**{note['labelKo']}** {note['textKo']}")
        if unit.get("vocabularyGuidance"):
            notes = []
            for entry in unit["vocabularyGuidance"]:
                use = entry["assessmentUseKo"]
                label = "인정할 표현 예" if use in ("뜻으로 표현", "형태 목표") else "뜻·사용 예"
                notes.append(f"**{entry['word']}** ({entry['roleKo']} · {use})<br>\n"
                             f"{entry['guideKo']}<br>\n{label} — {entry['exampleKo']}")
            out.append(folded("진행자용 · 어휘의 뜻과 응답 판정",
                              "아래 예는 낱말의 뜻을 보여 준다. 전체 응답은 해당 문항이 지정한 과업·근거·목표 문법과 상대에 맞는 말투나 글 형식까지 살핀다."
                              + "\n\n" + "\n\n".join(notes)))
        for ref in unit.get("w1ExampleReferences", []):
            out.append(folded(f"W1 검수 예문 · {ref['useKo']}", copy(ref["example"])))
        if unit["id"] == "L01.U01":
            out.append("첫 만남 대화와 명찰을 준비한다. 이해 점검은 4번, 독립 소개는 6번이다. "
                       "[자기소개 수업 전문](../L01_U01.md)")
        else:
            c, p = (unit["missionChecks"][key] for key in ("comprehension", "production"))
            out.extend([f"### 1 · {SKILLS[c['skill']]}", copy(c["prompt"]),
                        stimulus(unit["missionSourceKo"], c["skill"] == "listening"),
                        answer(c["sampleAnswerKo"], c["feedback"]),
                        f"### 2 · {SKILLS[p['skill']]}", copy(p["prompt"])])
            if "sourceKo" in p:
                out.append(stimulus(p["sourceKo"]))
            out.append(answer(p["sampleAnswerKo"], p["feedback"]))
        for item in standard_practice.get(unit["id"], []):
            out.extend(objective_exercise(item, "표준 성취기준 보충 연습"))
        for item in depth_practice.get(unit["id"], []):
            out.extend(objective_exercise(item, "다른 상황에서 연습하기"))
        for item in listening_practice.get(unit["id"], []):
            out.extend(objective_exercise(item, "단원 듣기 연습"))
        for item in standard_extensions.get(unit["id"], []):
            out.extend(objective_exercise(item, "성취기준 적용 과제"))
        for item in transfer_practice.get(unit["id"], []):
            out.extend(objective_exercise(item, "성취기준 후속 연습"))
        if unit["id"] in variants:
            variant = variants[unit["id"]]
            context = copy(variant)
            if unit["id"] == "L12.U11":
                context = "원고의 ‘거기 앉게’를 현대의 정중한 권유로 바꾸는 예다.\n\n" + context
            out.append(folded("Spiele에서 다시 연습하는 예문", context))
        for review in level["cumulativeReviews"]:
            if review["unitAfter"] == unit["id"]:
                out.append("### 누적 복습")
                out.extend(assessment(review, review["id"]))
    out.extend(["## 단계 관문", level["gate"]["decisionKo"] + " (편집용 시범 판정안)"])
    for item in level["gate"]["items"]:
        out.extend(assessment(item, item["id"]))
    next_id = level["gate"]["nextId"]
    if next_id:
        lid = next_id.partition(".")[0]
        out.append(f"다음 수업은 [{next_id}]({lid}.md)에서 시작한다.")
    else:
        out.append("6-2를 마치면 이 교재의 마지막 단계에 도달한다.")
    return out


def intro_activity(item):
    out = [f"#### {item['id']} · {SKILLS[item['kind']]}", copy(item["prompt"])]
    if item.get("optionsKo"):
        out.append(" · ".join(item["optionsKo"]))
    if item["kind"] == "read_aloud":
        out.append("　 ".join(item["modelKo"]))
    out.append(answer(" / ".join(item["modelKo"]), item["feedback"]))
    return out


def introductory(intro, level):
    out = ["# 입문 · 한글 첫 수업부터 자기소개까지", "[전체 교재](../README.md)",
           "## 입문의 콘텐츠 기준", level["placementCriterionKo"],
           "새 낱말을 혼자 읽는 과제에는 그날까지 배운 자모와 음절 원리를 쓴다. [9단원의 도입 순서와 졸업 목표](../../L00_intro.md)",
           "## 필수 첫 수업 · 훈민정음 이야기 → 마 → U1·U2",
           "아직 한글을 읽지 못하는 학습자에게는 독일어 또는 영어로 이야기를 들려준다. "
           "세종이 새 글자를 만든 까닭을 자기 말로 떠올리고 함께 마를 조립한다. "
           "[이야기·모음 자리·나무 읽기·첫 누적 복습 전문](../L00_U01_U02.md)"]
    for u in intro["units"]:
        out.append(f"## {u['id']} · {u['titleKo']}")
        cards = []
        for mode, label in (("read_first", "먼저 혼자 읽기 · Erst selbst lesen · Read on your own first"),
                            ("model_first", "듣고 따라 읽기 · Erst zuhören und nachsprechen · Listen first, then repeat")):
            words = [card["text"] for card in u["reading"] if card["mode"] == mode]
            if words:
                cards.append(f"**{label}** " + " · ".join(words))
        if "activities" not in u:  # U1 and U2 are taught in the linked opening lesson.
            out.extend(cards)
            continue
        out.extend([copy(u["explanation"]), copy(u["exploration"])])
        a, reading, *rest = u["activities"]
        out.extend(intro_activity(a))
        out.extend(cards)
        out.extend(intro_activity(reading))
        for item in rest:
            out.extend(intro_activity(item))
        t = u["transfer"]
        card = u["transferCard"]
        out.extend(["### 혼자 해 보기", card["displayKo"], copy(card["prompt"]),
                    answer(t["word"], card["feedback"], [t["skillKo"]])])
        if u["reviewAfter"]:
            out.append("### 누적 복습")
            for item in u["cumulativeReview"]["items"]:
                out.extend(intro_activity(item))
    gate = intro["gate"]
    out.extend(["## 입문 졸업 관문", "읽기 모델과 받아쓰기 대본은 먼저 보여 주지 않는다."])
    for section in gate["sections"]:
        kind = section["kind"]
        out.extend([f"### {SKILLS[kind]}", copy(section["prompt"])])
        for item in section["items"]:
            if kind == "read_aloud":
                card, key = item["textKo"], reading_model_text(item)
            elif kind == "dictation":
                card, key = copy(item["cue"]), item["scriptKo"]
            elif kind == "listen_choice":
                card, key = " · ".join(item["optionsKo"]), item["scriptKo"]
            else:
                card, key = item["displayKo"], item["sampleAnswerKo"]
            out.extend([f"**{item['id']}**", card, folded("진행자 모델·대본", key)])
        out.append(folded("응답 후 열기 · 판정과 피드백", section["criteriaKo"] + "\n\n" + copy(section["feedback"])))
    decision = gate["decision"]
    out.extend(["### 판정과 재시도", decision["criteriaKo"], decision["retryKo"],
                copy(decision["transition"]), "[1-1 자기소개 수업으로](../L01_U01.md)"])
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    levels = read_json(ASSETS / "course_levels.json")["levels"]
    intro = read_json(ASSETS / "hangul_l00.json")
    if not args.check:
        BOOKS.mkdir(exist_ok=True)
    standard_practice = read_json(CANON / "lessons" / "goal_practice_national.json")
    depth_practice = read_json(CANON / "lessons" / "goal_practice_depth.json")
    listening_practice = read_json(CANON / "lessons" / "goal_practice_listening_phase2.json")
    standard_extensions = read_json(CANON / "lessons" / "goal_practice_standard_extensions.json")
    transfer_practice = transfer_practice_by_unit()
    variants = variant_glosses()
    for level in levels:
        path = BOOKS / (level["id"] + ".md")
        parts = (introductory(intro, level) if level["id"] == "L00"
                 else regular(level, standard_practice, depth_practice, variants, listening_practice,
                              standard_extensions, transfer_practice))
        expected = "\n\n".join(parts) + "\n"
        if args.check:
            if not path.is_file() or path.read_text(encoding="utf-8") != expected:
                parser.exit(1, f"Missing or outdated workbook: {path.name}\n")
        else:
            path.write_text(expected, encoding="utf-8", newline="\n")
    print(f"{len(levels)} workbooks {'checked' if args.check else 'written'}")


if __name__ == "__main__":
    main()
