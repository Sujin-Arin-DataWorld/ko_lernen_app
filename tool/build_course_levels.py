"""Build the 13-level authoring catalog. Existing KP tasks keep their stable IDs."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CANON = ROOT / "docs/curriculum/level_canon"
ASSETS = ROOT / "assets/data"
CATALOG = ASSETS / "course_levels.json"
CEFR = ("A1", "A2", "B1", "B2", "C1", "C2")

def read_json(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def reading_model_text(card):
    spelling, pronunciation = card["textKo"], card["modelSoundKo"]
    return spelling if pronunciation == spelling else f"{spelling} [{pronunciation}]"


def indexed_rows(path, key):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        index = {}
        for row in csv.DictReader(stream):
            value = row[key]
            if value in index:
                raise ValueError(f"{path.name}: duplicate {value}")
            index[value] = row
        return index


def bare_form(value):
    """Match unnumbered short forms in unit prose, never conflate explicit senses."""
    text = re.sub(r"\((?!\d+\))[^)]*\)", "", value)
    return re.sub(r"\d+(?:\(\d+\))?$", "", text).strip()


def unit_forms(text):
    # A slash within an explanatory parenthesis is not a separator.
    cleaned = re.sub(r"\((?!\d+\))[^)]*\)", "", text)
    return {part.strip() for part in re.split("[,·/]", cleaned) if part.strip()}


def load_levels():
    intro = read_json(ASSETS / "hangul_l00.json")
    goals = indexed_rows(CANON / "unit_can_do.csv", "unit_id")
    levels, forms, core_words = [], {}, {}
    lesson_content = {}
    for path in sorted(CANON.glob("L[0-9][0-9]_*.md")):
        lid, half = path.stem.split("_")
        text = path.read_text(encoding="utf-8")
        goals_section = re.search(r"^## \d+\. 졸업 Can-do[^\n]*\n(.*?)(?=^## )", text, re.M | re.S)
        objectives = [{"id": f"{lid}.cd{n}", "ko": value.strip()} for n, value in
                      re.findall(r"^(\d+)\. (.+)$", goals_section[1], re.M)]
        if not objectives:
            raise ValueError(f"{lid}: missing graduation objectives")
        profile = re.search(r"^## 1\. 이 레벨의 한 문장\s*\n([^\n]+)", text, re.M)
        if not profile:
            raise ValueError(f"{lid}: missing level placement criterion")
        level = {
            "placementCriterionKo": profile[1].strip().replace("**", ""),
            "id": lid, "display": "입문" if lid == "L00" else half,
            "cefrLabel": "Pre-A1" if lid == "L00" else CEFR[int(half[0]) - 1],
            "canDo": objectives, "units": [], "gate": {"taskIds": [], "status": "needs_authoring"},
        }
        if lid == "L00":
            story = intro["introduction"]
            if intro["entryId"] != story["id"] or story["required"] is not True or story["nextId"] != intro["units"][0]["id"]:
                raise ValueError("L00 must start with its required Hangul story before U1")
            level["entryId"] = intro["entryId"]
            level["introduction"] = {k: story[k] for k in ("id", "required", "firstSyllable", "nextId")}
            level["introduction"].update(canDoIds=["L00.cd1"], reviewLesson="lessons/L00_U01_U02.md")
            level["gate"] = {"taskIds": [], "asset": "assets/data/hangul_l00.json", "id": intro["gate"]["id"],
                             "status": "manuscript", "nextId": intro["gate"]["nextId"]}
            entries = [(u["id"], u["titleKo"], u["principleKo"], set()) for u in intro["units"]]
        else:
            spec = text.split("## 단원 명세", 1)[1]
            blocks = re.findall(r"^### (U\d\d) ([^\n]+)\n(.*?)(?=^### |^## |\Z)", spec, re.M | re.S)
            entries = []
            for uid, title, block in blocks:
                mission = re.search(r"^- 미션: (.+)$", block, re.M)
                grammar = re.search(r"^- 문법: (.+)$", block, re.M)
                if not mission or not grammar:
                    raise ValueError(f"{lid}.{uid}: missing mission or grammar")
                entries.append((f"{lid}.{uid}", title, mission[1], unit_forms(grammar[1])))
                words = re.search(r"^- 핵심 어휘(?:\([^)]*\))?: (.+)$", block, re.M)
                if not words:
                    raise ValueError(f"{lid}.{uid}: missing productive vocabulary")
                lesson_content[f"{lid}.{uid}"] = [
                    {"labelKo": label, "textKo": value.strip()} for label, value in
                    re.findall(r"^- ([^:\n]+): (.+)$", block, re.M) if label != "미션"]
                if sum(n["labelKo"] == "표준" for n in lesson_content[f"{lid}.{uid}"]) != 1:
                    raise ValueError(f"{lid}.{uid}: missing or duplicate topic, function and text reference")
                core_words[f"{lid}.{uid}"] = [w.strip().rstrip("*") for w in words[1].split(",")]
        for uid, title, mission, tags in entries:
            goal_ids = goals.pop(uid)["can_do_ids"].split()
            if not goal_ids or len(set(goal_ids)) != len(goal_ids) or not set(goal_ids) <= {g["id"] for g in objectives}:
                raise ValueError(f"{uid}: missing, duplicate or unknown Can-do")
            unit = {"id": uid, "titleKo": title, "missionKo": mission, "canDoIds": goal_ids,
                    "grammarKeys": [], "taskIds": [], "status": "needs_authoring"}
            if uid in lesson_content:
                unit["teachingNotes"] = lesson_content[uid]
            if lid == "L00":
                unit.update(status="manuscript", introAsset="assets/data/hangul_l00.json")
            lesson = {"L00.U01": "L00_U01_U02.md", "L00.U02": "L00_U01_U02.md",
                      "L01.U01": "L01_U01.md"}.get(uid)
            if lesson:
                manuscript = CANON / "lessons" / lesson
                if not manuscript.is_file():
                    raise ValueError(f"{uid}: missing review manuscript {lesson}")
                unit.update(reviewLesson=f"lessons/{lesson}", status="manuscript")
            level["units"].append(unit)
            forms[uid] = tags
        levels.append(level)
    if goals or [lv["id"] for lv in levels] != [f"L{i:02d}" for i in range(13)]:
        raise ValueError("Unit/level list differs from the canon")
    return levels, forms, core_words


def grammar_homes(levels, forms):
    units = {u["id"]: u for lv in levels for u in lv["units"]}
    by_half = {lv["display"]: lv for lv in levels}
    placements = {}
    with (CANON / "grammar_allocation.csv").open(encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            form = row["form"]
            key = f"G{row['nikl_grade']}:{form}"
            level = by_half[row["level_id"]]
            exact = [u["id"] for u in level["units"] if form in forms[u["id"]]]
            unnumbered = [u["id"] for u in level["units"] if bare_form(form) in forms[u["id"]]]
            candidates = exact or unnumbered
            if not candidates or key in placements:
                raise ValueError(f"Unresolved or duplicate curriculum grammar key {key}")
            if any(not uid.startswith(level["id"] + ".") for uid in candidates):
                raise ValueError(f"{key} assigned outside {level['id']}")
            placements[key] = candidates
            for uid in candidates:
                units[uid]["grammarKeys"].append(key)
    return placements


def reviewed_vocabulary(levels, core_words):
    live = indexed_rows(ASSETS / "korean_vocab.csv", "id")
    reviewed = set()
    counts = {}
    review_dir = ROOT / "docs/data/naturalness_v2"
    for level in CEFR:
        rows = indexed_rows(review_dir / f"W1_{level}_final.csv", "id")
        if not rows or rows.keys() - live.keys() or reviewed.intersection(rows):
            raise ValueError(f"{level}: missing or duplicate W1 vocabulary IDs")
        reviewed.update(rows)
        counts[level] = len(rows)
    by_word = defaultdict(list)
    for vid, row in live.items():
        by_word[row["korean"]].append(vid)
    units = {u["id"]: u for lv in levels[1:] for u in lv["units"]}
    for level in levels[1:]:
        for unit in level["units"]:
            ids = []
            for word in core_words[unit["id"]]:
                matches = by_word.get(word, [])
                if len(matches) == 1 and matches[0] in reviewed:
                    vid = matches[0]
                    if CEFR.index(live[vid]["level"]) <= CEFR.index(level["cefrLabel"]) and vid not in ids:
                        ids.append(vid)
            unit["w1HeadwordCandidateIds"] = ids
    # Follow-ups postdate some W1 verdicts. Use the reviewed live row (including
    # its actual level), never re-apply changed_fields from an older verdict.
    for vid, ref in indexed_rows(CANON / "w1_followup_refs.csv", "vocab_id").items():
        row = live[vid]
        normalized = json.dumps(row, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
        if vid not in reviewed or hashlib.sha256(normalized.encode()).hexdigest() != ref["sha256"]:
            raise ValueError(f"{vid}: approved follow-up differs; compare with the current main row")
        unit = units[ref["unit_id"]]
        target_grade = (int(ref["unit_id"][1:3]) + 1) // 2
        if CEFR.index(row["level"]) + 1 > target_grade:
            raise ValueError(f"{vid}: follow-up example is above {ref['unit_id']}")
        unit.setdefault("w1ExampleReferences", []).append({
            "vocabId": vid, "useKo": ref["usage_ko"],
            "example": {"ko": row["example_korean"], "de": row["example_german"], "en": row["example_english"]},
        })
    return {"source": "assets/data/korean_vocab.csv", "liveIds": len(live),
            "finalLedgerIds": len(reviewed), "finalLedgerCounts": counts}


CHECK_SKILLS = {"comprehension": {"reading", "listening"}, "production": {"speaking", "writing"}}


def manuscripts(prefix):
    combined = {}
    for group in ("L01_L04", "L05_L08", "L09_L12"):
        path = CANON / "lessons" / f"{prefix}_{group}.json"
        data = read_json(path)
        if combined.keys() & data.keys():
            raise ValueError(f"{path.name}: duplicate manuscript")
        combined.update(data)
    return combined


def check_exercise(item, skills, uid):
    if (item.get("skill") not in skills or not item.get("sampleAnswerKo", "").strip()
            or any(set(item[field]) != {"ko", "de", "en"} or not all(v.strip() for v in item[field].values())
                   for field in ("prompt", "feedback"))):
        raise ValueError(f"{uid}: incomplete exercise")


def choice_prompt(check):
    # The manuscript can override individual languages for the multiple-choice version.
    skip = r"^(대본을 가리고 들으세요\. |Hör zu, ohne das Skript mitzulesen\. |Listen without looking at the script\. )"
    prompt = {lang: re.sub(skip, "", text) for lang, text in check["prompt"].items()}
    return {**prompt, **check.get("choicePrompt", {})}


def attach_manuscripts(levels):
    samples = read_json(CANON / "mission_check_samples.json")
    new = manuscripts("mission")
    if samples.keys() & new.keys() or "L01.U01" in (samples.keys() | new.keys()):
        raise ValueError("A new manuscript would hide an existing pilot lesson")
    samples.update(new)
    gates = manuscripts("gates")
    ids = set()
    for level in levels[1:]:
        lid = level["id"]
        uids = {u["id"] for u in level["units"]}
        for unit in level["units"]:
            uid = unit["id"]
            checks = {}
            if uid == "L01.U01":
                for direction, n in (("comprehension", 4), ("production", 6)):
                    checks[direction] = {"status": "manuscript", "lesson": unit["reviewLesson"], "item": n}
            else:
                sample = samples.pop(uid)
                if not sample["sourceKo"].strip():
                    raise ValueError(f"{uid}: missing source")
                unit["missionSourceKo"] = sample["sourceKo"]
                for direction, skills in CHECK_SKILLS.items():
                    item = sample[direction]
                    check_exercise(item, skills, uid)
                    checks[direction] = {"status": "manuscript", **item}
                    if "choicePrompt" in item:
                        checks[direction]["choicePrompt"] = choice_prompt(item)
            unit.update(missionChecks=checks, status="manuscript")
        gate = gates.pop(lid)
        if not gate["items"]:
            raise ValueError(f"{lid}: empty graduation assessment")
        for item in gate["items"] + gate["reviews"]:
            iid = item["id"]
            if not iid.startswith(lid + ".") or iid in ids or not item["sourceKo"].strip() or not all(item["criteriaKo"]) or not item["criteriaKo"]:
                raise ValueError(f"{iid}: invalid assessment or missing criteria")
            check_exercise(item, set.union(*CHECK_SKILLS.values()), iid)
            ids.add(iid)
        for review in gate["reviews"]:
            if review["unitAfter"] not in uids:
                raise ValueError(f"{review['id']}: unknown review location")
        level["cumulativeReviews"] = gate["reviews"]
        order = int(lid[1:])
        if any("choices" in task for task in gate["items"]):
            decision = ("자유 응답은 모범 답과 표현이 달라도 뜻과 과업이 맞으면 인정한다. "
                        "각 자유 응답을 기준에 따라 스스로 확인한 뒤, 마지막 선택형에서는 자료에 맞는 보기 하나를 고른다. "
                        "틀리면 피드백을 보고 다시 푼다. 앞선 자기점검을 모두 마치고 이 문항을 맞혀야 관문이 완료된다.")
        else:
            decision = ("각 과제의 판정 기준을 충족하면 이 반단계를 마친다. "
                        "모범 답과 다른 표현도 뜻과 과업이 맞으면 인정한다. "
                        "부분 충족한 과제는 피드백을 보고 다시 수행한다.")
        level["gate"].update(id=f"{lid}.gate", items=gate["items"], status="manuscript",
                             nextId=f"L{order + 1:02}.U01" if order < 12 else None,
                             decisionKo=decision,
                             decisionStatus="editorial_proposal")
    if samples or gates:
        raise ValueError(f"Unknown manuscript keys: {[*samples, *gates]}")


def place_legacy_tasks():
    levels, forms, core_words = load_levels()
    units = {u["id"]: u for level in levels for u in level["units"]}
    homes = grammar_homes(levels, forms)
    manual = indexed_rows(CANON / "skill_task_placement.csv", "task_id")
    unmatched = set(manual)
    tasks = read_json(ASSETS / "phase_tasks.json")["tasks"]
    seen, seen_grammar = set(), set()
    for task in tasks:
        tid = task["id"]
        if tid in seen:
            raise ValueError(f"Duplicate task {tid}")
        seen.add(tid)
        keys = [k for k in task["requirementKeys"] if k.startswith("G")]
        if keys:
            # Introduce the task only once all its target forms have appeared.
            uid = max(min(homes[key]) for key in keys)
            seen_grammar.update(keys)
        else:
            row = manual[tid]
            unmatched.remove(tid)
            uid = row["unit_id"]
            if row["content_hash"] != task["contentHash"] or row["task_title_ko"] != task["title"]["ko"]:
                raise ValueError(f"{tid}: source changed; re-read practice and assessment before assigning")
            if row["disposition"] not in {"review_mission", "adapt_scene"}:
                raise ValueError(f"{tid}: unknown disposition")
            if row["disposition"] == "adapt_scene":
                units[uid].setdefault("adaptSceneTaskIds", []).append(tid)
        units[uid]["taskIds"].append(tid)
        units[uid]["status"] = "partial"
    if unmatched or seen_grammar != homes.keys():
        raise ValueError(f"Unmatched skill tasks {unmatched} or grammar {homes.keys() - seen_grammar}")
    return levels, core_words, manual, tasks


def attach_vocabulary_guidance(levels):
    """Link the editorial notes for ungraded 3–6급 vocabulary to their actual units."""
    units = {unit["id"]: unit for level in levels if level["display"][:1] in ("3", "4", "5", "6")
             for unit in level["units"]}
    with (CANON / "unit_vocab_allocation.csv").open(encoding="utf-8-sig", newline="") as stream:
        expected = {(r["unit_id"], r["word"]): r["role"] for r in csv.DictReader(stream)
                    if r["unit_id"] in units and not r["selected_grade"]}
    choices = {"뜻으로 표현", "자료에서 이해", "보충", "형태 목표"}
    with (CANON / "unit_vocab_guidance.csv").open(encoding="utf-8-sig", newline="") as stream:
        for row in csv.DictReader(stream):
            uid, word = row["unit_id"], row["word"]
            role = expected.pop((uid, word), None)
            if role is None:
                raise ValueError(f"{uid} {word}: duplicate or unexpected ungraded vocabulary note")
            use = row["assessment_use"]
            guide, example = row["guide_ko"].strip(), row["accepted_ko"].strip()
            if use not in choices or not guide or not example:
                raise ValueError(f"{uid} {word}: incomplete vocabulary teaching decision")
            if role == "확장" and use == "형태 목표":
                raise ValueError(f"{uid} {word}: receptive vocabulary cannot require exact production")
            units[uid].setdefault("vocabularyGuidance", []).append({
                "word": word, "roleKo": role, "assessmentUseKo": use, "guideKo": guide, "exampleKo": example,
            })
    if expected:
        raise ValueError(f"Missing ungraded vocabulary notes: {sorted(expected)}")


def build():
    levels, core_words, manual, _ = place_legacy_tasks()
    review = indexed_rows(CANON / "skill_task_level_review.csv", "task_id")
    if review.keys() != manual.keys() or any(review[k]["unit_id"] != v["unit_id"] for k, v in manual.items()):
        raise ValueError("Skill task language review does not match the placement table")
    vocab = reviewed_vocabulary(levels, core_words)
    attach_manuscripts(levels)
    attach_vocabulary_guidance(levels)
    return {"schemaVersion": 3, "status": "editorial_review", "taskIdsRole": "legacy_practice_bank",
            "w1Vocabulary": vocab, "levels": levels}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--output", type=Path, default=CATALOG)
    args = parser.parse_args()
    catalog = build()
    value = json.dumps(catalog, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        if not args.output.is_file() or args.output.read_text(encoding="utf-8") != value:
            parser.exit(1, f"Catalog missing or stale: {args.output}\n")
    else:
        args.output.write_text(value, encoding="utf-8", newline="\n")
    print(f"{len(catalog['levels'])} levels, {sum(len(u['taskIds']) for lv in catalog['levels'] for u in lv['units'])} assigned tasks")
    vocab = catalog["w1Vocabulary"]
    checks = Counter(check["status"] for level in catalog["levels"][1:]
                     for unit in level["units"] for check in unit["missionChecks"].values())
    print(f"W1 final ledgers: {vocab['finalLedgerIds']}/{vocab['liveIds']} live vocabulary IDs")
    print(f"Mission checks: {checks['manuscript']} written, {checks['candidate']} candidates, "
          f"{checks['needs_authoring']} to write or adapt")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
