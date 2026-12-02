"""Verify the stored achievement statements and lexicons against official downloads."""
import argparse
import csv
import hashlib
import json
import re
import unicodedata
from collections import Counter
from dataclasses import astuple
from pathlib import Path

if __package__:
    from . import ingest_nikl_grade_lists as nikl
else:
    import ingest_nikl_grade_lists as nikl

ROOT = Path(__file__).resolve().parents[1]
CANON = ROOT / "docs/curriculum/level_canon"
LEXICON = ROOT / "tools/content_factory/lexicon"


def compact(text):
    return "".join(unicodedata.normalize("NFC", text).split())


def verify_statements(path):
    import pymupdf

    standards = json.loads((CANON / "standard_2020_achievement.json").read_text(encoding="utf-8"))
    count = 0
    with pymupdf.open(path) as document:
        for i, skill in enumerate("LSRW"):
            # Tables 3–6, printed pages 11–18. Restrict each lookup to its grade.
            for grade in range(1, 7):
                page = 14 + i * 2 + (grade - 1) // 3
                pages = compact(document[page].get_text())
                group = re.search(rf"{grade}급목표(.*?)(?:{grade+1}급목표|$)", pages)
                items = standards[f"{skill}{grade}"]["items"]
                if group is None or len(items) != 5:
                    raise ValueError(f"{skill}{grade}: missing table or incorrect number of statements")
                table = group[1].partition("성취기준")[2]
                numbered = re.fullmatch(r"1\.(.*?)2\.(.*?)3\.(.*?)4\.(.*?)5\.(.*?다\.)", table)
                if numbered is None:
                    raise ValueError(f"{skill}{grade}: could not isolate five complete table cells")
                for n, (statement, official) in enumerate(zip(items, numbered.groups()), 1):
                    if compact(statement) != official:
                        raise ValueError(f"{skill}{grade}-{n}: official wording differs")
                    count += 1
    return count


def fields(row, grammar):
    values = [str(x) for x in row]
    if grammar:
        # A trailing comma in the original variants cell introduces no form.
        values[3] = tuple(x.strip() for x in values[3].split(",") if x.strip())
    return tuple(values)


def verify_lexicon(path, name, parser):
    grammar = name == "grammar"
    expected = Counter(fields(astuple(row), grammar) for row in parser(path))
    with (LEXICON / f"nikl_kiiq_2017_{name}.csv").open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.reader(stream)
        next(reader)
        actual = Counter(fields(row, grammar) for row in reader)
    if actual != expected:
        raise ValueError(f"{name}: {sum((expected-actual).values())} missing and "
                         f"{sum((actual-expected).values())} extra rows")
    return sum(actual.values())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("standard_pdf", type=Path)
    parser.add_argument("grade_list_xlsx", type=Path)
    args = parser.parse_args()
    for path in (args.standard_pdf, args.grade_list_xlsx):
        print(path.name, hashlib.sha256(path.read_bytes()).hexdigest())
    print("achievement statements", verify_statements(args.standard_pdf))
    print("normalized vocabulary rows", verify_lexicon(args.grade_list_xlsx, "vocab", nikl.parse_kiiq_vocab))
    print("grammar rows", verify_lexicon(args.grade_list_xlsx, "grammar", nikl.parse_kiiq_grammar))
