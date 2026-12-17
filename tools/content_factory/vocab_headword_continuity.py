"""Resolve frozen source labels for reviewed, ID-preserving headword changes."""
from __future__ import annotations

from collections import Counter
from collections.abc import Iterable
import csv
from pathlib import Path


REVIEW_LEDGER = (
    Path(__file__).resolve().parents[2]
    / "docs/data/naturalness_v2/W1_headword_continuity.csv"
)


def reviewed_headword_aliases(
    live_vocab: Iterable[dict[str, str]],
) -> dict[str, dict[str, str]]:
    """Map a retired label to its exact live row, including its current route."""
    rows = list(live_vocab)
    by_id = {row["id"]: row for row in rows}
    counts = Counter(row["korean"] for row in rows)
    aliases = {}
    with REVIEW_LEDGER.open(encoding="utf-8", newline="") as handle:
        for revision in csv.DictReader(handle):
            current = by_id.get(revision["id"])
            old = revision["old_storage_key"]
            new = revision["new_headword"]
            if current is None or current["korean"] != new:
                # A generator can also be run against a historical asset copy.
                continue
            if counts[old] or counts[new] != 1 or old in aliases:
                raise ValueError(f"ambiguous headword revision for {revision['id']}")
            aliases[old] = current
    return aliases


def frozen_source_rows(
    live_vocab: Iterable[dict[str, str]],
) -> list[dict[str, str]]:
    """Live rows with reviewed renames shown under their frozen source label.

    Promotion-era checks (pack headwords, NIKL gap arithmetic) compare against
    the labels a batch was authored and counted with. A reviewed, ID-preserving
    rename keeps that row's identity, so those checks read the old label here.
    """
    rows = [dict(row) for row in live_vocab]
    by_label = {current["id"]: old for old, current in reviewed_headword_aliases(rows).items()}
    for row in rows:
        if row["id"] in by_label:
            row["korean"] = by_label[row["id"]]
    return rows
