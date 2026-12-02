"""Screen the practice and assessment texts of legacy skill tasks for follow-up review."""
from __future__ import annotations

import argparse
import csv
import re
from functools import lru_cache
from pathlib import Path

from build_course_levels import ROOT, place_legacy_tasks
from cefr_lexicon import CefrLexicon, GrammarIndex


def learner_text(task):
    """Keep instructions, feedback, prompts, input and answer options distinguishable."""
    for example in task["examplesKo"]:
        yield "example", example
    for phase in ("practice", "assessment"):
        exercise = task[phase]
        yield f"{phase}.source", exercise["sourceKo"]
        for question in exercise["questions"]:
            field = f"{phase}.{question['id']}"
            yield field + ".prompt", question["prompt"]["ko"]
            for option in question.get("options", []):
                yield field + ".option", option["text"]
            for answer in question.get("acceptedAnswers", []):
                if re.search("[가-힣]", answer):
                    yield field + ".answer", answer
            yield field + ".feedback", question["explanation"]["ko"]


def grammar_lookup(levels):
    first = {}
    for level in levels:
        for unit in level["units"]:
            for key in unit["grammarKeys"]:
                grade, form = key.split(":", 1)
                slug = re.sub(r"[^0-9A-Za-z가-힣]+", "_", form).strip("_")
                first.setdefault(f"nikl_{grade.lower()}_{slug}", (key, unit["id"]))
    return first


# Include common contractions missed by the general matcher, e.g. 봤어요.
PAST_POLITE = re.compile(r"[가-힣]*[았었였했봤왔갔됐뒀줬셨썼샀잤](?:어(?:요)?|습니다)(?![가-힣])")


def audit():
    levels, _, placement, tasks = place_legacy_tasks()
    homes = {tid: u["id"] for lv in levels for u in lv["units"] for tid in u["taskIds"]}
    first = grammar_lookup(levels)
    lexicon = CefrLexicon.load(ROOT)
    grammar = GrammarIndex.load(ROOT)
    grades = {}
    with (ROOT / "tools/content_factory/lexicon/nikl_kiiq_2017_vocab.csv").open(encoding="utf-8-sig") as source:
        for row in csv.DictReader(source):
            word = row["headword"]
            grades[word] = min(grades.get(word, 6), int(row["grade"]))

    @lru_cache(maxsize=8192)
    def profile(sentence):
        return lexicon.sentence_profile(sentence, grammar)

    for task in tasks:
        tid = task["id"]
        if tid not in placement:
            continue
        uid = homes[tid]
        grade = (int(uid[1:3]) + 1) // 2
        evidence = {}
        for field, text in learner_text(task):
            for line in text.splitlines():
                if not re.search("[가-힣]", line):
                    continue
                result = profile(line)
                for token in result.tokens:
                    word = token.matched
                    # Check actual surface boundaries. A fragment such as 유 in
                    # the name 유나 is not evidence that the lesson teaches 유.
                    if token.source != "kiiq" or len(word) < 2 or grades.get(word, 0) <= grade:
                        continue
                    if re.search(r"(?<![가-힣])" + re.escape(word) + r"(?:은|는|이|가|을|를|의|에|에서|으로|와|과|도|만)?(?![가-힣])", line):
                        evidence.setdefault("lexical", (field, f"{word} (G{grades[word]})", line))
                for hit in result.grammar_hits:
                    target = first.get(re.sub(r"_v\d+$", "", hit.pattern_id))
                    if hit.grade > grade:
                        evidence.setdefault("grammar", (field, f"{hit.text} ({hit.cefr})", line))
                    elif target and target[1][:3] > uid[:3]:
                        evidence.setdefault("later_half", (field, f"{target[0]} → {target[1]}", line))
                past = PAST_POLITE.search(line)
                if uid.startswith("L01.") and past:
                    form, unit = first["nikl_g1_었"]
                    evidence.setdefault("later_half", (field, f"{past[0]} ({form} → {unit})", line))
        yield {"task_id": tid, "unit_id": uid, "disposition": placement[tid]["disposition"],
               **{kind: " | ".join(evidence.get(kind, ())) for kind in ("lexical", "grammar", "later_half")}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    rows = list(audit())
    with args.output.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    print(f"{len(rows)} tasks screened; {sum(any(r[k] for k in ('lexical','grammar','later_half')) for r in rows)} with review signals")


if __name__ == "__main__":
    main()
