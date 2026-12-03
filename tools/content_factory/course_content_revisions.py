"""Replay the exact model-reviewed December 3 changes before checking older promotion evidence."""

from __future__ import annotations

import copy
import hashlib
import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
LEDGER_PATH = Path("tools/content_factory/review/course_content_revisions_20261203.json")
BASE_COMMIT = "1c164b3c26b349b3f36241db75fab43daaf1a5e6"
LEDGER_SHA256 = "554e24f2f102ec90f2f249e6cc86dcabde6f86b8612a2630cce42c15b60c4d2f"


def fingerprint(value: Any) -> str:
    data = json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(data.encode("utf-8")).hexdigest()


def read(root: Path = ROOT) -> dict[tuple[str, str], dict]:
    payload = json.loads((root / LEDGER_PATH).read_text(encoding="utf-8"))
    if (fingerprint(payload) != LEDGER_SHA256
            or payload.get("predecessorGitCommit") != BASE_COMMIT
            or payload.get("reviewStatus") != "MODEL_REVIEW_ONLY"
            or payload.get("humanApprovalClaim") is not False):
        raise ValueError("course-content revision ledger or review provenance changed")
    result = {(item["kind"], item["id"]): item for item in payload["entries"]}
    if len(result) != len(payload["entries"]):
        raise ValueError("duplicate course-content revision")
    return result


def predecessor(kind: str, live: dict, entries: dict) -> dict:
    key = kind, live["id"]
    entry = entries.get(key)
    if entry is None:
        return live
    if fingerprint(live) != entry["afterSha256"]:
        raise ValueError(f"{kind}:{key[1]}: stale course-content revision afterSha256")
    before = copy.deepcopy(live)
    for edit in entry["edits"]:
        parent = before
        for part in edit["path"][:-1]:
            parent = parent[part]
        leaf = edit["path"][-1]
        if "after" in edit:
            if parent[leaf] != edit["after"]:
                raise ValueError(f"{kind}:{key[1]}: revision differs at {edit['path']}")
        elif leaf in parent:
            raise ValueError(f"{kind}:{key[1]}: unexpected field {leaf}")
        if "before" in edit:
            parent[leaf] = edit["before"]
        else:
            del parent[leaf]
    if fingerprint(before) != entry["beforeSha256"]:
        raise ValueError(f"{kind}:{key[1]}: stale course-content revision beforeSha256")
    return before



def verify_snapshot(*, root: Path = ROOT, git_predecessor: bool = False) -> int:
    """Check all repaired live rows. With Git history, prove every before and coverage."""
    import csv
    import io
    import subprocess
    from validate_promoted_batch import TARGETS

    entries = read(root)
    ledger = json.loads((root / LEDGER_PATH).read_text(encoding="utf-8"))
    seen = set()

    def records(data: bytes, collection: str | None) -> dict:
        text = data.decode("utf-8-sig")
        rows = (json.loads(text)[collection] if collection is not None
                else list(csv.DictReader(io.StringIO(text))))
        result = {row["id"]: row for row in rows}
        if len(result) != len(rows):
            raise ValueError("duplicate ID in source asset")
        return result

    data_dir = root / "assets" / "data"
    for kind, (name, collection) in TARGETS.items():
        paths = [data_dir / name] if name else sorted(data_dir.glob("scenarios_??.json"))
        for path in paths:
            relative = path.relative_to(root).as_posix()
            live = records(path.read_bytes(), collection)
            old = None
            if git_predecessor:
                object_name = f"{BASE_COMMIT}:{relative}"
                blob = subprocess.check_output(
                    ["git", "rev-parse", object_name], cwd=root, text=True
                ).strip()
                if ledger["predecessorSourceBlobs"].get(relative) != blob:
                    raise ValueError(f"{relative}: wrong Git predecessor blob")
                old = records(subprocess.check_output(
                    ["git", "cat-file", "blob", object_name], cwd=root
                ), collection)
                if old.keys() != live.keys():
                    raise ValueError(f"{relative}: record IDs differ from Git predecessor")
            for ident, row in live.items():
                key = kind, ident
                if key in entries:
                    if entries[key]["source"] != relative or key in seen:
                        raise ValueError(f"{kind}:{ident}: incorrect source location")
                    seen.add(key)
                before = predecessor(kind, row, entries)
                if old is not None and before != old[ident]:
                    raise ValueError(f"{kind}:{ident}: differs from Git predecessor")
    if seen != entries.keys():
        raise ValueError(f"missing live revisions: {sorted(entries.keys() - seen)[:5]}")
    return len(seen)


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--git-predecessor", action="store_true",
                        help="also compare every source row with its original main commit")
    options = parser.parse_args()
    print(f"Verified {verify_snapshot(git_predecessor=options.git_predecessor)} course-content revisions")
