"""Historical source evidence by surface and exact ID, independent of course placement."""

import csv
import json
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
BOOK = Path("docs/textbook_project/data/TEXTBOOK_SOURCE_POOL_ALLOCATION_RESOLVED_1A_6B.csv")
DRAFTS = Path("tools/content_factory/drafts")
W1 = Path("docs/data/naturalness_v2")
BATCHES = (31, 32, 33, 34, 39, 42, 43, 44, 45)


def _csv(path):
    with (ROOT / path).open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def _json(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def library_review_sources() -> dict[tuple[str, str], str]:
    """Return original row decisions and publication contexts, including retired rows.

    An exact ID can have multiple sources, for example a textbook placement
    and a later batch review. Each source retains its own decision and scope.
    """
    sources = defaultdict(list)
    for row in _csv(BOOK):
        original = row["surface"]
        surface = "scenario" if original in ("live_scenario", "canonical_scenario") else original
        sources[surface, row["sourceId"]].append(
            f"{BOOK.as_posix()} [{original}, textbook {row['secondPassDecision']} "
            f"{row['finalTextbookLevel']}, "
            f"{row['allocationState']}, {row['publicationUse']}]"
        )

    for path in sorted((ROOT / W1).glob("W1_*_final.csv")):
        for row in _csv(path):
            decision = row.get("verdict") or row["final"]
            sources["korean_vocab", row["id"]].append(
                f"{path.relative_to(ROOT).as_posix()} [W1 final: {decision}]"
            )

    surfaces = {"vocab": "korean_vocab", "cloze": "cloze", "satz": "sentence_building",
                "scenario": "scenario"}
    for batch in BATCHES:
        for path in sorted((ROOT / DRAFTS).glob(f"batch_{batch}_*_manifest.json")):
            manifest = _json(path)
            if manifest["status"] != "merged":
                continue
            for artifact in manifest["artifacts"]:
                surface = surfaces.get(artifact["kind"])
                if surface:
                    review = artifact["review"]
                    for row in _csv(review):
                        sources[surface, row["id"]].append(
                            f"{review} [batch {batch} merged, row: {row['상태']}]"
                        )
            listening = manifest.get("listeningDraft")
            if listening:
                for row in _json(listening)["lessons"]:
                    dialogue = ", ".join(row["contentIds"])
                    sources["listening_lesson", row["id"]].append(
                        f"{listening} [batch {batch} merged, source dialogue: {dialogue}]"
                    )

    return {key: " | ".join(evidence) for key, evidence in sources.items()}
