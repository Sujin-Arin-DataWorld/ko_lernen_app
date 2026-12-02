"""Build the offline specimen from the individual lettering masters."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import re


KIT = Path(__file__).resolve().parent


def read(name):
    return (KIT / name).read_text(encoding="utf-8")


def data_url(mime, data):
    return f"data:{mime};base64," + base64.b64encode(data).decode("ascii")


def build_specimen():
    records = json.loads(read("masters.json"))
    sources = []
    catalog = []
    for row in records:
        raw = (KIT / row["png"]).read_bytes()
        if hashlib.sha256(raw).hexdigest() != row["originalSha256"]:
            raise ValueError(f"Original changed: {row['png']}")
        sources.append([row["tab"], row["kind"], row["label"],
                        data_url("image/png", raw), row["bounds"], row["size"]])
        catalog.append({key: row[key] for key in ("tab", "kind", "label", "bounds", "png")})

    def embed_font(match):
        return "url('" + data_url("font/ttf", (KIT / match[1]).read_bytes()) + "')"

    css = re.sub(r"url\('((?:reference-)?fonts/[^']+)'\)", embed_font, read("system.css"))
    script = read("reference-fonts/faces.js") + "\n" + read("system.js")
    registration = "for(const args of " + json.dumps(sources, ensure_ascii=False) + ") HangulSoriLettering.register(...args);"
    page = (read("review.in.html").replace("/*SYSTEM_STYLE*/", css)
            .replace("/*SYSTEM_JS*/", script)
            .replace("/*CATALOG*/", json.dumps(catalog, ensure_ascii=False))
            .replace("/*MASTERS*/", registration))
    # The approved self-contained Windows export used CRLF throughout.
    return page.replace("\n", "\r\n").encode("utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, nargs="?", default=KIT / "Schriftprobe.html")
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(build_specimen())
