"""Index the vocabulary actually selected for the manuscripts, retaining evidence for its level."""
import argparse
import csv
import io
import re
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
LEXICON = HERE.parents[2] / "tools/content_factory/lexicon/nikl_kiiq_2017_vocab.csv"
INDEX = HERE / "unit_vocab_allocation.csv"
SENSES = HERE / "unit_vocab_senses.csv"


def words(line):
    body = re.sub(r"\([^)]*\)", "", line.split(":", 1)[1])
    return [word.strip() for word in re.split(r"[,·/]", body) if word.strip()]


def read_csv(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def resolve_sense(uid, term, by_word, decision):
    lookup = term if term in by_word or not term.endswith("하다") else term[:-2]
    if decision and decision["lookup"]:
        lookup = decision["lookup"]
    noun_root = lookup != term
    if noun_root and not (term.endswith("하다") and lookup == term[:-2]):
        raise ValueError(f"{uid} {term}: lookup {lookup!r} is not its noun root")
    candidates = by_word.get(lookup, [])
    if noun_root:
        candidates = [row for row in candidates if row["pos"] == "명사"]
    grades = sorted({int(row["grade"]) for row in candidates})
    row = None
    resolved = ""
    if decision:
        grade, sense, pos = (decision[key] for key in ("grade", "homograph", "pos"))
        status = decision["status"]
        if status in ("unlisted", "uncertain"):
            if grade or sense or pos or not decision["reason"].strip():
                raise ValueError(f"{uid} {term}: ungraded sense requires a reason and no selected entry")
            label = "단원 뜻 미등재" if status == "unlisted" else "단원 뜻의 급수 미확인"
            basis = f"{label} · {decision['reason']}"
        elif status == "listed":
            matches = [r for r in candidates if (r["grade"], r["homograph"], r["pos"]) == (grade, sense, pos)]
            if len(matches) != 1:
                raise ValueError(f"{uid} {term}: selected NIKL entry does not resolve uniquely")
            row = matches[0]
            resolved = row["grade"]
            basis = "단원 용법 대조"
        else:
            raise ValueError(f"{uid} {term}: invalid sense decision {status!r}")
    elif len(grades) > 1:
        raise ValueError(f"{uid} {term}: select the contextual sense (candidate grades {grades})")
    else:
        if grades:
            resolved = str(grades[0])
        if len(candidates) == 1:
            row = candidates[0]
        basis = "목록 급수" if grades else "등급 미확인"
    # Separate the queried headword's candidate grades from the grade established for this unit.
    return {"lookup": lookup if candidates or decision else "",
            "candidate_grades": "/".join(map(str, grades)), "selected_grade": resolved,
            "homograph": row["homograph"] if row else "", "pos": row["pos"] if row else "",
            "nikl_guide": row["guide"] if row else "",
            "evidence": ("명사 어근 · " if noun_root and candidates else "") + basis}


def vocabulary_rows(only=None):
    if isinstance(only, str):
        only = {only}
    by_word = defaultdict(list)
    for row in read_csv(LEXICON):
        by_word[row["headword"]].append(row)
    decisions = {}
    for decision in read_csv(SENSES):
        if only and decision["unit_id"].partition(".")[0] not in only:
            continue
        key = (decision["unit_id"], decision["word"])
        if key in decisions:
            raise ValueError(f"{key}: duplicate sense decision")
        decisions[key] = decision
    for path in sorted(HERE.glob("L[0-9][0-9]_*.md")):
        lid, half = path.stem.split("_")
        if lid == "L00" or (only and lid not in only):
            continue
        grade = int(half[0])
        source = path.read_text(encoding="utf-8").split("## 단원 명세", 1)[1]
        declarations = "\n".join(line for line in source.splitlines() if line.startswith(">") and "예외" in line)
        blocks = re.findall(r"^### (U\d\d) [^\n]+\n(.*?)(?=^### |^## |\Z)", source, re.M | re.S)
        for short_id, block in blocks:
            uid = f"{lid}.{short_id}"
            seen = set()
            for role, limit in (("핵심", grade), ("확장", grade + 1)):
                label = re.findall(rf"^- {role} 어휘(?:\([^)]*\))?: .+$", block, re.M)
                if len(label) != 1 or not words(label[0]):
                    raise ValueError(f"{uid}: expected one {role} vocabulary list")
                for marked in words(label[0]):
                    term = marked.rstrip("*")
                    exception = marked != term
                    if term in seen:
                        raise ValueError(f"{uid}: duplicate or conflicting vocabulary roles for {term}")
                    seen.add(term)
                    if exception and term not in declarations:
                        raise ValueError(f"{uid} {term}: missing exception in the level manuscript")
                    entry = resolve_sense(uid, term, by_word, decisions.pop((uid, term), None))
                    resolved = entry["selected_grade"]
                    if resolved and int(resolved) > limit and not exception:
                        raise ValueError(f"{uid}: {term} ({entry['nikl_guide']}) is grade {resolved}, above {role} limit {limit}")
                    yield {"unit_id": uid, "role": role, "word": term, **entry, "exception": "*" if exception else ""}
    if decisions:
        raise ValueError(f"Sense decisions refer to absent vocabulary: {list(decisions)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    try:
        rows = list(vocabulary_rows())
    except ValueError as exc:
        parser.exit(1, f"{exc}\n")
    output = io.StringIO(newline="")
    writer = csv.DictWriter(output, fieldnames=rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    expected = output.getvalue()
    if args.check:
        if not INDEX.is_file() or INDEX.read_text(encoding="utf-8") != expected:
            parser.exit(1, f"Outdated vocabulary index: {INDEX.name}\n")
    else:
        INDEX.write_text(expected, encoding="utf-8", newline="\n")
    units = {row["unit_id"] for row in rows}
    print(f"{len(rows)} unit vocabulary entries across {len(units)} units")


if __name__ == "__main__":
    main()
