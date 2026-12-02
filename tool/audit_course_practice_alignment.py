"""Reconcile live practice sources with the 13-stage course and historical reviews.

Print counts by surface. --csv writes item-level evidence; --check verifies the
checked-in summary. A headword match alone never promotes a library exercise.
"""
import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

if __package__:
    from .course_source_reviews import library_review_sources
else:
    from course_source_reviews import library_review_sources

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "assets/data"
CANON = ROOT / "docs/curriculum/level_canon"
SUMMARY = CANON / "PRACTICE_COVERAGE.md"
FIELDS = ("surface", "source", "id", "level", "unit", "evidence", "bookUnit", "use",
          "lexicalEstimate", "auditAction")


def read_csv(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def asset(name):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def inventory():
    book = {(r["surface"], r["sourceId"]): r for r in read_csv(ROOT /
            "docs/textbook_project/data/TEXTBOOK_SOURCE_POOL_ALLOCATION_RESOLVED_1A_6B.csv")}
    reviews = library_review_sources()
    names = {"vocab": "korean_vocab", "satz": "sentence_building"}
    estimates = {(names.get(r["kind"], r["kind"]), r["id"]): r
                 for r in read_csv(ROOT / "tool/content_level_suspects.csv")}
    levels = asset("course_levels.json")["levels"]
    task_units = {}
    references = defaultdict(list)
    candidates = defaultdict(list)
    for level in levels:
        for unit in level["units"]:
            for tid in unit["taskIds"]:
                task_units[tid] = unit["id"]
            for ref in unit.get("w1ExampleReferences", []):
                references[ref["vocabId"]].append(unit["id"])
            for vid in unit.get("w1HeadwordCandidateIds", []):
                candidates[vid].append(unit["id"])
        for tid in level["gate"].get("taskIds", []):
            task_units[tid] = level["id"] + ".gate"
    records = []
    def add(surface, source, key, level="", units="", evidence="", use="library", book_key=""):
        previous = book.get((book_key, key), {})
        if surface in {"korean_vocab", "cloze", "sentence_building", "scenario", "smalltalk_lesson", "listening_lesson"}:
            evidence = reviews[(surface, key)]
        estimate = estimates.get((surface, key), {})
        records.append(dict(zip(FIELDS, (surface, source, key, level.upper(), units, evidence,
                                        previous.get("preferredUnitId", ""), use,
                                        estimate.get("estimate", ""), estimate.get("suggested_action", "")))))

    for name in ("korean_vocab", "grammar"):
        source = name + ".csv"
        for r in read_csv(DATA / source):
            vid = r["id"]
            if name == "korean_vocab":
                exact = references.get(vid, [])
                units = exact or candidates.get(vid, [])
                add(name, source, vid, r["level"], " ".join(units), use=
                    "taught_example" if exact else "headword_candidate" if units else "library")
            else:
                add(name, source, vid, r["level"])

    def collection(source, key, name, book_key=""):
        entries = asset(source)[key]
        for r in entries:
            add(name, source, r.get("id") or r.get("ko") or r["arcId"], r.get("level", ""),
                book_key=book_key)
        return entries

    for source, key, name, book_key in (
        ("cloze.json", "items", "cloze", "cloze"),
        ("satz_sentences.json", "items", "sentence_building", "sentence_building"),
        ("smalltalk.json", "phrases", "smalltalk", ""),
        ("pronunciation_phrases.json", "phrases", "pronunciation", ""),
        ("smalltalk_context_cases.json", "cases", "dialogue_case", ""),
        ("usage_notes.json", "notes", "usage", ""),
        ("media_phrases.json", "phrases", "media", ""),
        ("culture_notes.json", "notes", "culture_note", ""),
        ("culture_story_arcs.json", "arcs", "culture_arc", ""),
        ("word_relations.json", "clusters", "word_web", ""),
    ):
        collection(source, key, name, book_key)
    for level in ("a1", "a2", "b1", "b2", "c1", "c2"):
        source = "scenarios_" + level + ".json"
        for r in collection(source, "scenarios", "scenario", "live_scenario"):
            for key in ("dialog", "quests"):
                for n, part in enumerate(r[key], 1):
                    add("scenario_" + key, source, f"{r['id']}/{key}/{n}", level)
    for name in ("listening", "smalltalk"):
        source = name + "_lessons.json"
        for r in collection(source, "lessons", name + "_lesson", name + "_lesson"):
            for q in r["questions"]:
                if "correctIndex" in q and not 0 <= q["correctIndex"] < len(q["options"]):
                    raise ValueError(f"{q['id']}: incorrect answer index")
                add(name + "_question", source, q["id"], r["level"])
    for level, puzzles in asset("silben_puzzles.json")["levels"].items():
        for puzzle in puzzles:
            for word in puzzle["words"]:
                add("crossword_clue", "silben_puzzles.json",
                    f"{puzzle['id']}/{word['row']},{word['col']}/{word['dir']}", level)
    for r in asset("kkeunmari_pool.json")["words"]:
        add("word_chain", "kkeunmari_pool.json", r["word"], r["level"])
    for r in asset("phase_tasks.json")["tasks"]:
        add("legacy_task", "phase_tasks.json", r["id"], r["level"], task_units[r["id"]],
            "course_levels.taskIds", "legacy_practice")
    for source, key, name in (("learning_phases.json","phases","legacy_phase"),
                              ("curriculum_manifest.json","courseUnits","legacy_unit"),
                              ("can_do_segments.json","segments","legacy_segment"),
                              ("hangul_foundation.json","lessons","legacy_foundation")):
        for r in asset(source)[key]:
            add(name, source, r["id"], r.get("level",""), use="legacy_practice")
    foundation = asset("hangul_foundation.json")
    for lesson in foundation["lessons"]:
        for field in ("teach", "build", "listen", "check", "words", "reading"):
            for n, _ in enumerate(lesson.get(field, []), 1):
                add("legacy_foundation_" + field, "hangul_foundation.json",
                    f"{lesson['id']}/{field}/{n}", use="legacy_practice")
    for n, _ in enumerate(foundation["kurztest"]["items"], 1):
        add("legacy_diagnostic", "hangul_foundation.json", f"kurztest/{n}", use="legacy_practice")
    for level, paths in asset("onboarding_journey_paths.json").items():
        for path in paths:
            add("onboarding_path", "onboarding_journey_paths.json", f"{level}/{path['id']}",
                level, use="preview")
    for level, demo in asset("onboarding_v3_demo_content.json")["levels"].items():
        for kind in sorted(set(demo) - {"phaseId"}):
            add("onboarding_preview", "onboarding_v3_demo_content.json", f"{level}/{kind}",
                level, use="preview")
    playable = asset("course_practice_units.json")["levels"]
    vocabulary = asset("course_practice_words.json")
    with (CANON / "validation/game_words.tsv").open(encoding="utf-8", newline="") as stream:
        evidence = {(row["unit_id"], row["ko"]) for row in csv.DictReader(stream, delimiter="\t")}
    if set(vocabulary) != {u["id"] for level in playable[1:] for u in level["units"]}:
        raise ValueError("Unit word decks must cover every post-intro unit")
    for uid, words in vocabulary.items():
        if len(words) < 2:
            raise ValueError(f"{uid}: insufficient words for matching")
        for lang in ("ko", "de", "en"):
            labels = {w[lang].strip() for w in words}
            if "" in labels or len(labels) != len(words):
                raise ValueError(f"{uid}: ambiguous or absent {lang} word-game labels")
        for word in words:
            if (uid, word["ko"]) not in evidence:
                raise ValueError(f"{uid}: {word['ko']} has no teaching evidence")
            add("course_word", "course_practice_words.json", f"{uid}/{word['ko']}",
                uid.split(".")[0], uid, "word in lesson or activity; first sounds and speed pairs", "course")
    for canonical, level in zip(levels, playable, strict=True):
        expected = [u["id"] for u in canonical["units"]]
        if expected != [u["id"] for u in level["units"]]:
            raise ValueError(f"{level['id']}: missing or reordered unit")
        for owner in [*level["units"], level["gate"]]:
            for entry in owner.get("reading", []):
                add("course_reading", "course_practice_units.json", f"{owner['id']}/{entry['text']}",
                    level["id"], owner["id"], entry["mode"], "course")
            for item in owner["items"]:
                add("course_" + item["kind"], "course_practice_units.json", item["id"],
                    level["id"], owner["id"], item["skill"], "course")
            for sentence in owner.get("sentenceGame", []):
                add("course_sentence", "course_practice_units.json", sentence["id"],
                    level["id"], owner["id"], "taught sentence", "course")
            for gap in owner.get("clozeGame", []):
                if gap["sentenceKo"].replace("＿＿＿", gap["answer"]) != gap["fullKo"]:
                    raise ValueError(f"{gap['id']}: gap does not restore the taught sentence")
                add("course_cloze", "course_practice_units.json", gap["id"], level["id"],
                    owner["id"], "taught sentence and word bank", "course")
    ids = Counter((r["surface"],r["id"]) for r in records)
    duplicates = [key for key, n in ids.items() if n > 1]
    if duplicates:
        raise ValueError(f"duplicate inventory keys: {duplicates[:5]}")
    return records


def report(rows):
    counts = defaultdict(Counter)
    for r in rows:
        counts[r["surface"]][r["level"] or "—"] += 1
    lines = ["# 수업과 게임의 콘텐츠 대응표", "",
             "Lernen에서 단원 원고를 읽고 나면 Spiele에서 그 단원의 표현을 다시 만난다. "
             "막 마친 단원, 오답이 남은 단원, 복습할 때가 된 단원부터 연습할 수 있다. "
             "수업에서 보여 준 단어로 초성·뜻 짝맞추기를 하고 같은 예문으로 문장 조립과 빈칸 채우기를 한다. "
             "입문에서는 자모와 음절을 듣고 조립한 뒤 처음 보는 낱말에 적용한다. "
             "자유 연습에서는 다른 단계나 내 단어장을 고를 수 있다.", "",
             "| 교재 | 단원 | 단원 활동 | 단계 관문 문항 | 문장 조립 예문 | 단원 게임 어휘 |",
             "|---|---:|---:|---:|---:|---:|"]
    for level in asset("course_practice_units.json")["levels"]:
        unit_ids = {u["id"] for u in level["units"]}
        total = sum(len(u["items"]) for u in level["units"])
        sentences = sum(len(u.get("sentenceGame", [])) for u in level["units"])
        words = sum(r["surface"] == "course_word" and r["unit"] in unit_ids for r in rows)
        lines.append(f"| {level['display']} | {len(unit_ids)} | {total} | "
                     f"{len(level['gate']['items'])} | {sentences} | {words} |")
    lines.extend(["", "## 자료별 대조", "",
             "아래 숫자는 앱에 들어 있는 원본의 식별자로 센다. 한 시나리오와 그 안의 대사·과제는 서로 다른 행이다. "
             "기존 CEFR 라이브러리에는 기존 등급을, 새 수업에는 단원 원고에서 직접 확인한 단계와 예문을 표시한다.", "",
             "| 자료 | 항목 수 | 원본 단계별 개수 |", "|---|---:|---|"])
    for name, levels in sorted(counts.items()):
        lines.append(f"| {name} | {sum(levels.values()):,} | "
                     + " · ".join(f"{k} {v}" for k,v in sorted(levels.items())) + " |")
    dictionary_size = len(asset("kkeunmari_nouns.json")["words"])
    actions = Counter(r["suggested_action"] for r in read_csv(ROOT / "tool/content_level_suspects.csv"))
    lines.extend(["", f"끝말잇기 자유 입력을 판정하는 사전은 {dictionary_size:,}개 표기를 담고 있다. "
                  "게임이 학습자에게 출제하는 단어 수는 위의 word_chain 행에 있다.", "",
                  "항목별 원본 ID·등급·단원·검수 자료를 확인하려면 다음 명령을 사용한다.", "",
                  "```sh", "python tool/audit_course_practice_alignment.py --csv course_alignment.csv", "```", "",
                  f"기존 라이브러리 난도 감사에서 표시한 {sum(actions.values()):,}건 가운데 "
                  f"{actions['keep_reviewed_owner']:,}건에는 현 배치를 유지하는 판정이 있다. "
                  f"상향·교체 후보 {actions['step_up_or_swap']:,}건, 하향 후보 {actions['downgrade_candidate']:,}건, "
                  f"묶음 이동 후보 {actions['bundle_move']:,}건에는 추정치와 제안이 붙는다. "
                  "다음 편집은 초급에서 어려운 문장을 먼저 보고, 상급의 쉬운 문장은 듣기·해석·협상의 실제 과제까지 확인한다. "
                  "현재 수업의 모델과 단원 연습에 쓰는 자료는 학생에게 먼저 제시한 원고에서 가져온다.", "",
                  "CSV의 unit은 새 교재 단원이다. bookUnit은 이전 교재 편집표의 단원이다. "
                  "headword_candidate는 수업 어휘와 표제어가 일치한다는 뜻이다. "
                  "taught_example은 해당 수업에서 한국어·독일어·영어 예문을 제시하고 같은 문장을 게임에서 연습한다. "
                  "library의 반단계 배치와 실제 학습 난도는 개별 검토가 필요하다.", ""])
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--csv", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    rows = inventory()
    output = report(rows)
    if args.check:
        if SUMMARY.read_text(encoding="utf-8") != output:
            raise SystemExit("Course practice coverage report is stale")
    else:
        SUMMARY.write_text(output, encoding="utf-8")
    if args.csv:
        with args.csv.open("w", encoding="utf-8-sig", newline="") as stream:
            writer = csv.DictWriter(stream, FIELDS)
            writer.writeheader()
            writer.writerows(rows)
    print(f"{len(rows):,} source records; {len({r['surface'] for r in rows})} collections")


if __name__ == "__main__":
    main()
