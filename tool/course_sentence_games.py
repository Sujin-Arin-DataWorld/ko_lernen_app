"""Build sentence tiles from examples explicitly taught in the selected lesson."""
import csv
import re
from functools import lru_cache
from pathlib import Path


@lru_cache(maxsize=1)
def glosses():
    path = (Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon"
            / "lessons/sentence_game_glosses.tsv")
    with path.open(encoding="utf-8", newline="") as stream:
        rows = list(csv.DictReader(stream, delimiter="\t"))
    indexed = {r["unit"]: r for r in rows}
    if len(indexed) != len(rows):
        raise ValueError("Duplicate unit in sentence game glosses")
    return indexed


def unit_sentences(unit):
    uid = unit["id"]
    if uid.startswith("L00."):
        return []
    row = glosses()[uid]
    notes = [n["textKo"] for n in unit["teachingNotes"]
             if n["labelKo"].startswith("핵심 표현")]
    if not any(row["ko"] in note for note in notes):
        raise ValueError(f"{uid}: sentence changed in manuscript; review both translations")
    stage = int(uid[1:3])
    level = ("a1", "a2", "b1", "b2", "c1", "c2")[(stage - 1) // 2]
    def sentence(key, ko, de, en):
        if not (len(ko.split()) >= 2 and de.strip() and en.strip()):
            raise ValueError(f"{uid}: incomplete playable sentence")
        if re.search(r"[→\[\]]", ko):
            raise ValueError(f"{uid}: editorial annotation in sentence")
        return dict(id=f"{uid}.satz.{key}", level=level, targetKo=ko,
                    promptDe=de, promptEn=en, distractors=[], vocabKo="")
    result = [sentence("expression", row["ko"], row["de"], row["en"])]
    for ref in unit.get("w1ExampleReferences", []):
        example = ref["example"]
        result.append(sentence(ref["vocabId"], example["ko"], example["de"], example["en"]))
    return result


def unit_cloze(uid, sentences):
    """Reconstruct the unit's own example, drawing every tile from taught text."""
    taught = sentences[0]
    answer = glosses()[uid]["gap"]
    target = taught["targetKo"]
    blank, count = re.subn(r"(?<!\w)" + re.escape(answer) + r"(?!\w)", "＿＿＿", target)
    if count != 1:
        raise ValueError(f"{uid}: select one unambiguous gap in the example")
    bank = list(dict.fromkeys(token for line in sentences
                              for token in re.findall(r"[가-힣0-9]+", line["targetKo"])
                              if token != answer))
    if not bank:
        raise ValueError(f"{uid}: no other taught tiles for the word bank")
    return [dict(id=uid + ".cloze.expression", level=taught["level"], sentenceKo=blank,
                 answer=answer, fullKo=target, de=taught["promptDe"], en=taught["promptEn"],
                 distractors=bank[:3])]
