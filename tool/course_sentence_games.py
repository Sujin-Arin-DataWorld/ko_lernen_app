"""Build sentence tiles from examples explicitly taught in the selected lesson."""
import csv
import json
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
        adapted = adaptations().get(f"{uid}.satz.{ref['vocabId']}")
        if adapted:
            if adapted["sourceKo"] != example["ko"]:
                raise ValueError(f"{uid}: W1 source changed, review the course adaptation")
            example = adapted
        result.append(sentence(ref["vocabId"], example["ko"], example["de"], example["en"]))
    return result


@lru_cache(maxsize=1)
def adaptations():
    path = Path(__file__).resolve().parents[1] / "docs/curriculum/level_canon/lessons/game_example_adaptations.json"
    return json.loads(path.read_text(encoding="utf-8"))


def unit_cloze(uid, sentences):
    """Choose a plausible gap completion using the published bilingual cue."""
    taught = sentences[0]
    row = glosses()[uid]
    answer = row["gap"]
    target = taught["targetKo"]
    tokens = list(re.finditer(r"[가-힣0-9]+", target))
    slot = tokens[int(row["token_index"])]
    if slot.group() != answer:
        raise ValueError(f"{uid}: gap no longer matches the taught sentence")
    blank = target[:slot.start()] + "＿＿＿" + target[slot.end():]
    bank = [row["wrong_a"], row["wrong_b"]]
    if len(set([answer, *bank])) != 3:
        raise ValueError(f"{uid}: gap choices must be distinct")
    return [dict(id=uid + ".cloze.expression", level=taught["level"], sentenceKo=blank,
                 answer=answer, fullKo=target, de=taught["promptDe"], en=taught["promptEn"],
                 distractors=bank)]
