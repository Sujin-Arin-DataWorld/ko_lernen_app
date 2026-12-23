"""Package the verified L00 unit sequence for the Flutter app."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

from check_intro_specs import CANON, CLUSTERS, JAMO, reading_cards, spelling, unit_rows, validate

ASSET = CANON.parents[3] / "assets" / "data" / "hangul_l00.json"


def introduction(lesson: str) -> dict:
    sections = re.split(r"^## ", lesson, flags=re.M)
    if len(sections) < 3 or not sections[1].startswith("A · 훈민정음 한글 이야기") or "<!-- syllable:end -->" not in sections[1]:
        raise ValueError("The opening card must contain the Hangul story and the guided first syllable")
    blocks = re.findall(r"<!-- (\w+):start -->(.*?)<!-- \1:end -->", lesson, re.S)
    if [name for name, _ in blocks] != ["story", "recall", "response", "syllable"]:
        raise ValueError("Expected the Hangul story, recall, possible response and first syllable in order")
    copy = {}
    for name, raw in blocks:
        rows = re.findall(r"^\*\*(KO|DE|EN)\*\* (.+)$", raw, re.M)
        tags = [lang for lang, _ in rows]
        if not rows or tags != ["KO", "DE", "EN"] * (len(rows) // 3):
            raise ValueError(f"{name}: each paragraph needs Korean, German and English")
        if name == "syllable" and len(rows) != 9:
            raise ValueError("The first syllable needs a prompt for each letter and for listening after assembly")
        if name not in ("story", "syllable") and len(rows) != 3:
            raise ValueError(f"{name}: expected one instruction in each language")
        copy[name] = {lang.lower(): [line.strip().replace("*", "") for tag, line in rows if tag == lang]
                      for lang in ("KO", "DE", "EN")}
    return {
        "id": "L00.story", "required": True, "nextId": "L00.U01",
        "text": copy["story"], "firstSyllable": "마",
        "activities": [
            {"id": "L00.story.recall", "kind": "open_recall",
             "prompt": {lang: lines[0] for lang, lines in copy["recall"].items()},
             "exampleResponse": {lang: lines[0] for lang, lines in copy["response"].items()}},
            {"id": "L00.story.ma", "kind": "guided_assembly", "modelKo": "마", "letters": ["ㅁ", "ㅏ"],
             "prompt": {lang: lines[0] for lang, lines in copy["syllable"].items()},
             "afterPlacement": [{lang: lines[i] for lang, lines in copy["syllable"].items()}
                                for i in (1, 2)]},
        ],
    }


def listening_cards(lesson: str, prefix: str, taught: set[str]) -> list[dict]:
    languages = ("ko", "de", "en")
    cards = []
    for number, kind in ((1, "listen_choice"), (3, "dictation")):
        key = f"{prefix}{number}"
        prompt = re.search(rf"^\| {key}\. ([^|]+) \| ([^|]+) \| ([^|]+) \|$", lesson, re.M)
        answer = re.search(rf"^\| {key} \| \*\*([가-힣, ]+)\*\* \| (.+) \|$", lesson, re.M)
        if not prompt or not answer or len(answer[2].split(" / ")) != 3:
            raise ValueError(f"{key}: expected a prompt, audio script and trilingual feedback")
        words = answer[1].split(", ")
        prompts = dict(zip(languages, (s.strip() for s in prompt.groups())))
        item = {"id": key, "kind": kind, "modelKo": words,
                "prompt": prompts, "feedback": dict(zip(languages, answer[2].split(" / ")))}
        options = []
        if kind == "listen_choice":
            choices = re.search(r" \*\*([가-힣 /]+)\*\*$", prompts["ko"])
            if not choices:
                raise ValueError(f"{key}: missing listening choices")
            options = choices[1].split(" / ")
            if len(set(options)) != len(options) or len(words) != 1 or words[0] not in options:
                raise ValueError(f"{key}: key must match one available choice")
            prompts["ko"] = prompts["ko"][:choices.start()]
            item["optionsKo"] = options
        if any(position == "coda" or letter not in taught for word in words + options for position, letter in spelling(word)):
            raise ValueError(f"{key}: includes letters outside this lesson")
        cards.append(item)
    return cards


def first_review(lesson: str, units: list[dict]) -> dict:
    def rows(prefix: str, count: int) -> list[list[str]]:
        result = []
        for line in lesson.splitlines():
            if not line.startswith(f"| {prefix}2."):
                continue
            number, *cells = (cell.strip() for cell in line.strip("|").split("|"))
            if number != f"{prefix}2.{len(result) + 1}" or len(cells) != count or not all(cells):
                raise ValueError(f"Invalid cumulative review row {number}")
            result.append(cells)
        if len(result) != 4:
            raise ValueError(f"Expected four {prefix}2 cumulative review rows")
        return result

    taught = {letter for unit in units[:2] for letter in unit["newLetters"]}
    kinds = ("assembly", "listen_choice", "dictation", "read_aloud")
    items = []
    for i, (prompt, key, kind) in enumerate(zip(rows("R", 3), rows("K", 4), kinds), 1):
        answers = [word.strip() for word in key[0].split(",")]
        item = {"id": f"L00.R02.{i}", "kind": kind, "modelKo": answers,
                "prompt": dict(zip(("ko", "de", "en"), prompt)),
                "feedback": dict(zip(("ko", "de", "en"), key[1:]))}
        options = []
        if kind == "listen_choice":
            choices = [re.search(r"([가-힣]+(?: / [가-힣]+)+)[.!]?$", line) for line in prompt]
            if not all(choices) or len({match[1] for match in choices}) != 1:
                raise ValueError("Listening choices must agree in all three languages")
            options = choices[0][1].split(" / ")
            if len(set(options)) != len(options) or len(answers) != 1 or answers[0] not in options:
                raise ValueError("Listening key must identify one available choice")
            item["optionsKo"] = options
        if any(position == "coda" or letter not in taught for word in answers + options for position, letter in spelling(word)):
            raise ValueError(f"{item['id']}: spelling beyond U2")
        items.append(item)
    return {"id": "L00.R02", "items": items}


def attach_workbook(units, lesson):
    directory = CANON.parent / "lessons"
    workbook = json.loads((directory / "L00_U03_U09.json").read_text(encoding="utf-8"))
    gate = json.loads((directory / "L00_gate.json").read_text(encoding="utf-8"))
    extensions = workbook["units"]
    reviews = workbook["reviews"]
    if [u["id"] for u in extensions] != [u["id"] for u in units[2:]]:
        raise ValueError("Expected one activity sequence for U3 through U9")
    if [r["id"] for r in reviews] != ["L00.R04", "L00.R06", "L00.R08"]:
        raise ValueError("Expected reviews after U4, U6 and U8")

    def localized(item, field):
        copy = item[field]
        if set(copy) != {"ko", "de", "en"} or not all(isinstance(s, str) and s.strip() for s in copy.values()):
            raise ValueError(f"{item.get('id', field)}: missing {field} translation")

    for unit, extension in zip(units[2:], extensions):
        localized(extension, "explanation")
        localized(extension, "exploration")
        for field in ("prompt", "feedback"):
            localized(extension["transferCard"], field)
        applied = {letter for item in extension["activities"] for word in item["modelKo"] + item.get("optionsKo", [])
                   for _, letter in spelling(word)}
        if set(unit["newLetters"]) - applied:
            raise ValueError(f"{unit['id']}: a new letter has no practice example")
        kinds = [a["kind"] for a in extension["activities"]]
        if kinds != ["assembly", "read_aloud", "listen_choice", "handwriting", "dictation"]:
            raise ValueError(f"{unit['id']}: incomplete practice sequence")
        unit.update(extension)
    for review in reviews:
        idx = int(review["id"][-2:]) - 1
        if [a["kind"] for a in review["items"]] != ["assembly", "listen_choice", "dictation", "read_aloud"]:
            raise ValueError(f"{review['id']}: incomplete review")
        units[idx]["cumulativeReview"] = review

    seen_ids, taught, practised = set(), set(), set()
    for order, unit in enumerate(units, 1):
        taught.update(unit["newLetters"])
        practised.update(r["text"] for r in unit["reading"])
        transfer = unit["transfer"]["word"]
        practised.add(transfer)
        for group in [unit.get("activities", []), unit.get("listeningCards", []),
                      unit.get("cumulativeReview", {}).get("items", [])]:
            for item in group:
                localized(item, "prompt")
                localized(item, "feedback")
                if item["id"] in seen_ids:
                    raise ValueError(f"Duplicate exercise: {item['id']}")
                seen_ids.add(item["id"])
                options, answers = item.get("optionsKo", []), item["modelKo"]
                if item["kind"] == "listen_choice" and (len(answers) != 1 or answers[0] not in options
                                                       or len(set(options)) != len(options)):
                    raise ValueError(f"{item['id']}: ambiguous listening options")
                for word in options + answers:
                    for pos, char in spelling(word):
                        if (pos == "coda" and (order < 7 or order == 7 and char in CLUSTERS)
                                or char not in taught and not (order >= 8 and char in CLUSTERS)):
                            raise ValueError(f"{item['id']}: {word} exceeds the taught spelling range")
                    practised.add(word)
                if group is unit.get("activities") and transfer in options + answers:
                    raise ValueError(f"{unit['id']}: the transfer word appears before its independent check")
    sections = gate["sections"]
    if [(s["kind"], len(s["items"])) for s in sections] != [
            ("read_aloud", 10), ("dictation", 8), ("listen_choice", 6), ("sign", 1), ("name", 1)]:
        raise ValueError("Graduation requires 10 readings, 8 dictations, 6 contrasts, a sign and a name")
    reading = [i["textKo"] for i in sections[0]["items"]]
    dictation = [i["scriptKo"] for i in sections[1]["items"]]
    if len(set(reading + dictation)) != 18 or set(reading + dictation) & practised:
        raise ValueError("Graduation reading and dictation words must be independent of practice and one another")
    if any(re.search(rf"(?<![가-힣]){word}(?![가-힣])", lesson) for word in reading):
        raise ValueError("Graduation reading words must be new to the opening lesson")
    if sum(any(pos == "coda" for pos, _ in spelling(word)) for word in reading) != 5:
        raise ValueError("Exactly five graduation reading words must include a final consonant")
    for section in sections:
        localized(section, "prompt")
        localized(section, "feedback")
        for item in section["items"]:
            if item["id"] in seen_ids:
                raise ValueError(f"Duplicate exercise: {item['id']}")
            seen_ids.add(item["id"])
            if section["kind"] == "listen_choice" and (len(set(item["optionsKo"])) != 3
                                                       or item["answerKo"] not in item["optionsKo"]):
                raise ValueError(f"{item['id']}: invalid contrast")
    if gate["nextId"] != "L01.U01":
        raise ValueError("L00 must connect to the first self-introduction lesson")
    return gate


def build(document: str, lesson: str) -> dict:
    errors = validate(document)
    if errors:
        raise ValueError("\n".join(errors))
    course = unit_rows(document, "## 4. 단원 흐름", 5)
    transfers = unit_rows(document, "## 13. 처음 보는 예제로 확인", 4)
    review_lines = [line for line in document.splitlines() if line.startswith("누적 복습은 ")]
    if len(review_lines) != 1:
        raise ValueError("expected one cumulative review schedule")
    review_after = {int(unit) for unit in re.findall(r"U([1-9]) 이후", review_lines[0])}
    if not review_after or 9 in review_after:
        raise ValueError("expected cumulative review before the last unit")

    units = []
    for order, (title, principle, letters, examples) in course.items():
        unit_id = f"L00.U{order:02d}"
        word, action, skill = transfers[order]
        units.append({
            "id": unit_id,
            "titleKo": title,
            "principleKo": principle,
            "newLetters": [letter for letter in letters if letter in JAMO],
            "reading": reading_cards(examples),
            "transfer": {"id": f"{unit_id}.transfer", "word": word, "actionKo": action, "skillKo": skill},
            "reviewAfter": order in review_after,
        })
    taught = set()
    for unit, prefix in zip(units[:2], ("D", "H")):
        taught.update(unit["newLetters"])
        unit["listeningCards"] = listening_cards(lesson, prefix, taught)
    units[1]["cumulativeReview"] = first_review(lesson, units)
    gate = attach_workbook(units, lesson)
    return {"schemaVersion": 2, "id": "L00", "entryId": "L00.story",
            "introduction": introduction(lesson), "units": units, "gate": gate}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify the packaged asset is up to date")
    parser.add_argument("--output", type=Path, default=ASSET)
    args = parser.parse_args()
    try:
        lesson = CANON.parent / "lessons/L00_U01_U02.md"
        result = build(CANON.read_text(encoding="utf-8"), lesson.read_text(encoding="utf-8"))
    except ValueError as error:
        print(error)
        return 1
    expected = json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not args.output.is_file() or args.output.read_text(encoding="utf-8") != expected:
            print(f"L00 asset is missing or out of date: {args.output}")
            return 1
        print("L00 packaged asset matches the verified curriculum.")
    else:
        args.output.write_text(expected, encoding="utf-8", newline="\n")
        print(f"Packaged {len(result['units'])} L00 units in {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
