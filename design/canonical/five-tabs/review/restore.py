"""Restore both approved offline pages and verify their original SHA-256 digests."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import re
import sys
import tempfile


HERE = Path(__file__).resolve().parent
CANON = HERE.parent
sys.path.insert(0, str(CANON / "lettering"))
from build_preview import build_specimen


def check(data, expected, label):
    digest = hashlib.sha256(data).hexdigest()
    if digest != expected:
        raise ValueError(f"SHA-256 mismatch for {label}: {digest}")
    return data


def build_phase(media):
    seen = set()

    def embed(match):
        key = match[1].decode("utf-8")
        path = (CANON / key).resolve()
        if not path.is_relative_to(CANON) or key not in media:
            raise ValueError(f"Unexpected media reference: {key}")
        seen.add(key)
        return base64.b64encode(check(path.read_bytes(), media[key], key))

    page = re.sub(rb"\{\{SORI_ASSET:([^{}]+)\}\}", embed, (HERE / "phase1.template.html").read_bytes())
    if seen != set(media):
        raise ValueError("Unused approved media reference in approved-files.json")
    return page


def store(output, data, expected):
    check(data, expected, output.name)
    with tempfile.NamedTemporaryFile(dir=output.parent, delete=False) as handle:
        temp = Path(handle.name)
        try:
            handle.write(data)
        except BaseException:
            handle.close()
            temp.unlink(missing_ok=True)
            raise
    try:
        temp.replace(output)
    finally:
        temp.unlink(missing_ok=True)
    print(f"{output.name}  {expected}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory for the two self-contained HTML files")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    manifest = json.loads((HERE / "approved-files.json").read_text(encoding="utf-8"))
    archive = CANON / "lettering" / "HangulSori-5Tab-Typefaces.zip"
    check(archive.read_bytes(), manifest["typefaces"], archive.name)
    store(args.output / "Schriftprobe.html", build_specimen(), manifest["specimen"])
    store(args.output / "HangulSori-Phase1.html", build_phase(manifest["media"]), manifest["phase1"])


if __name__ == "__main__":
    main()
