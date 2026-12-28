"""Reproduce the course review counts and stimulus-free answer probes.

The probes never consult the answer key until scoring. An abstention is a tie.
"""
import argparse
import csv
import hashlib
import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

if __package__:
    from .audit_course_practice_alignment import CANON, ROOT, asset, inventory, read_csv
else:
    from audit_course_practice_alignment import CANON, ROOT, asset, inventory, read_csv

sys.path.insert(0, str(CANON))
from build_achievement_map import MAP

REVIEW = CANON / "validation"
SKILLS = dict(L="listening", S="speaking", R="reading", W="writing")
LOCALES = ("korean", "en_US", "de_DE")


def distance(left, right):
    previous = list(range(len(right) + 1))
    for i, a in enumerate(left, 1):
        current = [i]
        for j, b in enumerate(right, 1):
            current.append(min(current[-1] + 1, previous[j] + 1, previous[j-1] + (a != b)))
        previous = current
    return previous[-1]


def nearest_option(options):
    totals = [0] * len(options)
    for i in range(len(options)):
        for j in range(i):
            cost = distance(options[i], options[j])
            totals[i] += cost
            totals[j] += cost
    closest = [option for option, total in zip(options, totals) if total == min(totals)]
    return closest[0] if len(closest) == 1 else None


def missing_token(prompt, options):
    visible = set(re.findall(r"[가-힣ㄱ-ㅎㅏ-ㅣa-zA-Z0-9]+", prompt))
    absent = [option for option in options if option not in visible]
    return absent[0] if len(absent) == 1 else None


def outcome(guess, answer):
    if guess is None:
        return "abstain"
    return "correct" if guess == answer else "incorrect"


def probes(units):
    rows = []
    for uid, unit in units.items():
        if uid.startswith("L00."):
            continue
        recall = next(t for t in unit["items"] if t["id"] == uid + ".recall")
        # Sort to discard all information carried by the original option position.
        guess = nearest_option(sorted(recall["choices"]))
        answer = recall["choices"][recall["answerIndex"]]
        rows.append(dict(id=recall["id"], probe="choices_only", outcome=outcome(guess, answer)))
        for gap in unit["clozeGame"]:
            options = sorted([gap["answer"], *gap["distractors"]])
            guess = missing_token(gap["sentenceKo"], options)
            rows.append(dict(id=gap["id"], probe="visible_tokens", outcome=outcome(guess, gap["answer"])))
    return rows


def skill_links(units):
    rows = []
    for code, assignments in MAP.items():
        for n, refs in enumerate(assignments, 1):
            for uid in refs.split():
                unit = units[uid]
                exercises = [*unit["items"], *unit.get("objectivePractice", [])]
                matches = [t["id"] for t in exercises if t["skill"] == SKILLS[code[0]]]
                rows.append(dict(standard=f"{code}-{n}", unit=uid, primary_skill_items=" ".join(matches)))
    return rows


def review_rows(levels):
    checksums = json.loads((REVIEW / "review_inputs.json").read_text(encoding="utf-8"))
    signed_levels = None
    for path, digest in checksums["sha256_lf"].items():
        data = (ROOT / path).read_bytes().replace(b"\r\n", b"\n")
        if hashlib.sha256(data).hexdigest() != digest:
            # The signed-off opinions describe the historical files. Never attribute
            # them to edited stimuli, but still allow current answer probes to run.
            data = subprocess.check_output(
                ["git", "show", f"{checksums['revision']}:{path}"], cwd=ROOT,
            ).replace(b"\r\n", b"\n")
            if hashlib.sha256(data).hexdigest() != digest:
                raise ValueError(f"{path}: historical review input hash mismatch")
        if path == "assets/data/course_practice_units.json":
            signed_levels = json.loads(data)["levels"]
    if signed_levels is None:
        raise ValueError("Historical review inputs lack the signed workbook")

    def required_items(course_levels):
        return {item["id"]: item for level in course_levels for owner in [*level["units"], level["gate"]]
                for item in owner["items"]}

    expected = required_items(signed_levels).keys()
    live = required_items(levels)
    if expected - live.keys():
        raise ValueError(f"Missing historical activity IDs: {sorted(expected - live.keys())}")
    additions = live.keys() - expected
    if additions:
        # Keep new judgments separate from the signed historical opinions.
        with (REVIEW / "integrated_semantic_activities.tsv").open(encoding="utf-8-sig", newline="") as stream:
            current = {row["id"]: row for row in csv.DictReader(stream, delimiter="\t")}
        for key in sorted(additions):
            payload = json.dumps(live[key], ensure_ascii=False, sort_keys=True, separators=(",", ":"))
            row = current.get(key, {})
            if not row.get("evidence") or row.get("item_sha256") != hashlib.sha256(payload.encode()).hexdigest():
                raise ValueError(f"New activity lacks a current editorial review: {key}")
    reviews = {}
    for locale in LOCALES:
        reviewed = {}
        with (REVIEW / f"{locale}.tsv").open(encoding="utf-8-sig", newline="") as stream:
            for row in csv.DictReader(stream, delimiter="\t"):
                key = row["id"]
                if key in reviewed or row["status"] not in {"aligned", "revise", "evidence_needed"}:
                    raise ValueError(f"{locale}: duplicate or invalid decision for {key}")
                if not row["dimension"].strip() or not row["rationale"].strip():
                    raise ValueError(f"{key}: judgment lacks evidence")
                reviewed[key] = row
        if set(reviewed) != expected:
            raise ValueError(f"{locale}: unmatched course/review IDs: {sorted(set(reviewed) ^ expected)}")
        reviews[locale] = reviewed
    return reviews


def write_rows(path, rows):
    with path.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export-dir", type=Path, help="Write exact IDs for replication or editorial review")
    args = parser.parse_args()
    levels = asset("course_practice_units.json")["levels"]
    units = {u["id"]: u for level in levels for u in level["units"]}
    choices = probes(units)
    links = skill_links(units)
    reviews = review_rows(levels)
    library = inventory()
    flagged = [row for row in library if row["auditAction"] and row["auditAction"] != "keep_reviewed_owner"]
    vocab = read_csv(CANON / "unit_vocab_allocation.csv")
    print("mapped standards / with same primary skill in a mapped unit:",
          len({r["standard"] for r in links}), len({r["standard"] for r in links if r["primary_skill_items"]}))
    print("mapped unit links / with same primary skill:", len(links), sum(bool(r["primary_skill_items"]) for r in links))
    print("answer probes:", sorted(Counter((r["probe"], r["outcome"]) for r in choices).items()))
    print("ungraded vocabulary uses:", dict(Counter(r["role"] for r in vocab if not r["selected_grade"])))
    print("inventory:", len(library), "legacy candidates:", len(flagged), dict(Counter(r["level"] for r in flagged)))
    print("Historical language opinions at", json.loads(
        (REVIEW / "review_inputs.json").read_text(encoding="utf-8"))["revision"])
    for locale, decisions in reviews.items():
        print(locale, dict(Counter(r["status"] for r in decisions.values())))
    recall_probes = {row["id"]: row["outcome"] for row in choices if row["probe"] == "choices_only"}
    combined = []
    for key in reviews["korean"]:
        votes = {locale: reviews[locale][key]["status"] for locale in LOCALES}
        # A dissent survives. Agreement only covers these desk reviews.
        statuses = set(votes.values())
        triage = ("revise" if "revise" in statuses else
                  "evidence_needed" if "evidence_needed" in statuses else "aligned")
        combined.append(dict(id=key, **votes, triage=triage, disagreement=len(statuses) > 1,
                             current_choices_only=recall_probes.get(key, "")))
    print("combined:", dict(Counter(r["triage"] for r in combined)),
          "differing opinions:", sum(r["disagreement"] for r in combined))
    for level in levels:
        group = [r["triage"] for r in combined if r["id"].startswith(level["id"] + ".")]
        print(level["id"], len(group), dict(Counter(group)))
    if args.export_dir:
        args.export_dir.mkdir(exist_ok=True, parents=True)
        write_rows(args.export_dir / "answer_probes.csv", choices)
        write_rows(args.export_dir / "standard_unit_evidence.csv", links)
        write_rows(args.export_dir / "legacy_candidates.csv", flagged)
        write_rows(args.export_dir / "language_review.csv", combined)


if __name__ == "__main__":
    main()
