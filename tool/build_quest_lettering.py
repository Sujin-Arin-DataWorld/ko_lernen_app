"""Export tightly cropped transparent lettering for the two reward-ledger surfaces.

Run with Python, Pillow, NumPy, OpenCV and fontTools. --figma-dir exports
both substrates for all labels and the design-only German example captions.
"""
import argparse
import hashlib
import io
import json
import re
from functools import lru_cache
from pathlib import Path

import cv2
import numpy as np
from fontTools.ttLib import TTFont
from PIL import Image, ImageChops, ImageColor, ImageDraw, ImageFont, ImageOps


ROOT = Path(__file__).resolve().parents[1]
CANON = ROOT / "design/canonical/five-tabs/lettering"
OUTPUT = ROOT / "assets/quests/lettering"
QUESTS = ("q_punggyeong", "q_jangdokdae", "q_maehwa", "q_sonamu", "q_pond", "q_seokdeung")
ARB_LABELS = {
    "daily_tasks": "fiveTabsDailyTasks",
    "hanok_tasks": "fiveTabsHanokTasks",
    "ledger_first": "fiveTabsFirstUnit",
    "ledger_second": "fiveTabsSecondUnit",
    "credited": "fiveTabsCredited",
    "pending": "fiveTabsPending",
    "owned": "fiveTabsOwned",
    "open_gift": "questsOpenGiftCta",
    "special_quests": "questsTitle",
    "open_bojagi": "soriStageOpenBojagi",
    "stamps": "soriStageHanokStamps",
    "furnish": "sarangbangStudyFurnish",
    "completed": "questsSectionCompleted",
    "in_progress": "questsSectionInProgress",
}
# The illustrated home scene and ledger have distinct English copy.
SCENE_LABELS = {
    "rewards": ("Belohnungen", "Rewards"),
    "tasks": ("Aufgaben", "Quests"),
    "first": ("Erste neue Einheit", "First new unit"),
    "second": ("Zweite neue Einheit", "Second new unit"),
    "chain": ("Wortkette", "Word chain"),
    "ledger_chain": ("Wortkette", "Kkeunmari"),
    "open": ("Noch offen", "Still open"),
    "collected": ("Gesammelt", "Collected"),
    "ready": ("Bojagi bereit", "Bojagi ready"),
    "preview": ("Vorschau", "Preview"),
    "plus_bojagi": ("+ 1 Bojagi", "+ 1 Bojagi"),
}
FIGMA_LABELS = {
    "example_heading": ("Beispiel · Erfüllte Aufgaben", ("dark",)),
    "hanok_state_heading": ("Statusbeispiele für das Windspiel", ("dark",)),
    "demo_in_progress": ("In Arbeit", ("light", "dark")),
    "demo_fulfilled": ("Erfüllt", ("light", "dark")),
    "demo_claimed": ("Abgeholt", ("light", "dark")),
    "unknown": ("Stand unbekannt", ("dark",)),
}
FIGMA_EXAMPLES = {
    "marks_one": ("◆◇◇", ("light", "dark")),
    "marks_two": ("◆◆◇", ("dark",)),
    "marks_three": ("◆◆◆", ("dark",)),
    "count_one": ("1/3", ("light", "dark")),
    "count_two": ("2/3", ("dark",)),
    "count_three": ("3/3", ("dark",)),
    "chain_count": ("6/10", ("light",)),
    "plus_bojagi": ("+ 1 Bojagi", ("light",)),
    "example_one": ("Eine erfüllt", ("light",)),
    "example_two": ("Zwei erfüllt", ("light",)),
    "example_all": ("Alle erfüllt", ("light",)),
    "six_wins": ("6 von 10 Siegen", ("dark",)),
    "all_wins": ("Erfüllt · 10 von 10 Siegen", ("dark",)),
    "catalog_note": ("Hanok-Katalog · persönlicher Stand nicht geladen", ("dark",)),
    "example_wins": ("Beispiel · 6 von 10 Siegen", ("dark",)),
    "example_ready": ("Beispiel · Erfüllt · Bojagi bereit", ("dark",)),
    "example_claimed": ("Beispiel · Erfüllt · Abgeholt", ("dark",)),
    "chime_goal": ("Gewinne 10 Runden Kkeunmari.", ("dark",)),
    "chime_remaining": ("6 von 10 Siegen. Vier Siege fehlen noch.", ("dark",)),
    "chime_done": ("10 von 10 Siegen. Die Aufgabe ist abgeschlossen.", ("dark",)),
    "chime_bundle": ("Ein Bojagi liegt zum Öffnen bereit.", ("dark",)),
    "chime_claimed_line1": ("Die Aufgabe bleibt abgeschlossen. Die im Bojagi", ("dark",)),
    "chime_claimed_line2": ("gewählte Dekoration gehört jetzt zur Sammlung.", ("dark",)),
}
PENDING = {"open", "pending", "in_progress", "demo_in_progress"}
STATUS = PENDING | {"credited", "collected", "ready", "preview", "plus_bojagi",
                    "completed", "demo_fulfilled", "demo_claimed", "unknown",
                    *FIGMA_EXAMPLES}
# Home has a light sheet and a dark title. The detail ledger has a dark page,
# and its two tabs exchange surfaces with selection. Both locales keep their
# own words wherever the home and ledger use different copy.
HOME_ON_LIGHT = {"first", "second", "chain", "credited", "open", "q_punggyeong",
                 "collected", "ready", "preview", "plus_bojagi"}
LEDGER_ON_DARK = {*QUESTS, "credited", "pending", "completed", "in_progress",
                  "owned", "open_gift", "special_quests", "open_bojagi", "stamps", "furnish"}
TABS = {"daily_tasks", "hanok_tasks"}


def runtime_labels(locale):
    if locale == "de":
        return {"light": HOME_ON_LIGHT | TABS,
                "dark": LEDGER_ON_DARK | TABS | {"first", "second", "chain"}}
    return {"light": HOME_ON_LIGHT | TABS | {"tasks"},
            "dark": LEDGER_ON_DARK | TABS | {"rewards", "ledger_first", "ledger_second", "ledger_chain"}}


# Substrate -> role -> face in shadow, face in light, outline, lower relief.
PALETTES = {
    "dark": {
        "name": ("#E5C99D", "#FFF1CF", "#412E29", "#262B22"),
        "status": ("#EBD3AA", "#FFF3D2", "#412E29", "#252C23"),
        "pending": ("#A8DEC7", "#DBFFE9", "#244639", "#17372F"),
    },
    "light": {
        "name": ("#35222C", "#65424A", "#291A24", "#3B2827"),
        "status": ("#3B2A31", "#674752", "#2B1D25", "#3C292A"),
        "pending": ("#104A45", "#29665B", "#173B35", "#193630"),
    },
}


def localized(locale):
    arb = json.loads((ROOT / f"lib/l10n/app_{locale}.arb").read_text("utf-8"))
    labels = {key: arb[arb_key] for key, arb_key in ARB_LABELS.items()}
    language = ("de", "en").index(locale)
    labels.update({key: pair[language] for key, pair in SCENE_LABELS.items()})
    catalog = (ROOT / "lib/data/quest_catalog.dart").read_text("utf-8")
    names = {key: (de, en) for key, de, en in re.findall(
        r"id: '(q_\w+)',\s+type: QuestType\.\w+,\s+name: \(de: '([^']+)', en: '([^']+)'\)",
        catalog,
    )}
    labels.update({key: names[key][language] for key in QUESTS})
    return labels


@lru_cache(maxsize=None)
def face_data(face):
    path = CANON / "reference-fonts" / f"{face}.ttf"
    pixels = 192
    paint_font = ImageFont.truetype(path, pixels, layout_engine=ImageFont.Layout.BASIC)
    with TTFont(path) as table:
        glyphs = table.getBestCmap()
        scale = pixels / table["head"].unitsPerEm
        advance = {name: width * scale for name, (width, _) in table["hmtx"].metrics.items()}
        kern = {}
        # These canonical faces use one explicit pair-positioning table for
        # kerning. Read it directly so exports also match on machines without
        # libraqm or a system-installed font.
        for lookup in table["GPOS"].table.LookupList.Lookup:
            for subtable in lookup.SubTable:
                if (lookup.LookupType, subtable.Format, subtable.ValueFormat1,
                    subtable.ValueFormat2) != (2, 1, 4, 0):
                    raise ValueError(f"Unsupported positioning in {face}")
                for left, pairs in zip(subtable.Coverage.glyphs, subtable.PairSet):
                    for pair in pairs.PairValueRecord:
                        kern[left, pair.SecondGlyph] = pair.Value1.XAdvance * scale
    return paint_font, glyphs, advance, kern


def typeset(label, face):
    font, glyphs, advance, kern = face_data(face)
    cursor = 64
    previous = None
    pieces = []
    for character in label:
        glyph = glyphs[ord(character)]
        cursor += kern.get((previous, glyph), 0)
        pieces.append((character, round(cursor)))
        cursor += advance[glyph]
        previous = glyph
    alpha = Image.new("L", (round(cursor) + 96, 512))
    for character, x in pieces:
        # Combine masks instead of letting an overlapping glyph's bounding box
        # erase its neighbour's antialiased edge.
        bounds = font.getbbox(character, anchor="ls")
        if bounds[3] <= bounds[1] or bounds[2] <= bounds[0]:
            continue
        ink = Image.new("L", (bounds[2] - bounds[0], bounds[3] - bounds[1]))
        ImageDraw.Draw(ink).text((-bounds[0], -bounds[1]), character, anchor="ls",
                                 font=font, fill=255)
        box = (x + bounds[0], 300 + bounds[1], x + bounds[2], 300 + bounds[3])
        alpha.paste(ImageChops.lighter(alpha.crop(box), ink), box)
    return alpha.crop(alpha.getbbox()), None


def diamonds(label):
    # The canonical Latin face has no geometric symbols. The two diamond
    # states follow the same four vertices, with the centre removed when open.
    size, spacing = 145, 22
    alpha = Image.new("L", (len(label) * (size + spacing) - spacing, size))
    draw = ImageDraw.Draw(alpha)
    for i, symbol in enumerate(label):
        x, y = i * (size + spacing) + size // 2, size // 2
        for r, fill in [(size // 2, 255), (size // 2 - 15, 0)]:
            draw.polygon(((x, y-r), (x+r, y), (x, y+r), (x-r, y)), fill)
            if symbol == "◆":
                break
    return alpha, None


@lru_cache(maxsize=None)
def silhouette(label, face):
    if set(label) <= {"◆", "◇"}:
        return diamonds(label)
    masters = json.loads((CANON / "masters.json").read_text("utf-8"))
    for entry in masters:
        if entry["tab"] != "Belohnungen" or entry["label"] != label:
            continue
        path = CANON / entry["png"]
        if hashlib.sha256(path.read_bytes()).hexdigest() != entry["originalSha256"]:
            raise ValueError(f"Changed lettering master: {path}")
        x, y, w, h = entry["bounds"]
        with Image.open(path) as src:
            ink = src.convert("RGBA").crop((x, y, x + w, y + h))
        return ink.getchannel("A"), ink.convert("L")
    return typeset(label, face)


def paint(alpha_source, texture_source, height, palette):
    width = max(1, round(alpha_source.width * height / alpha_source.height))
    alpha = alpha_source.resize((width, height), Image.Resampling.LANCZOS)
    pad = max(4, round(height * .045))
    alpha = np.asarray(ImageOps.expand(alpha, pad)).copy()
    distance = cv2.distanceTransform((alpha > 100).astype("uint8"), cv2.DIST_L2, 5)
    bevel = cv2.GaussianBlur(distance, (0, 0), 1.0)
    dy, dx = np.gradient(bevel)
    direction = np.clip((dx + dy) * .55, -1, 1)
    y = (np.arange(alpha.shape[0])[:, None] - pad) / height
    light = .72 - .29 * y + .24 * direction * np.exp(-distance / (height * .035))
    if texture_source is not None:
        texture = np.asarray(texture_source.resize((width, height), Image.Resampling.LANCZOS))
        texture = np.pad(texture.astype("float32"), pad)
        lo, hi = np.percentile(texture[alpha > 230], [5, 95])
        if hi > lo:
            light += (np.clip((texture - lo) / (hi - lo), 0, 1) - .5) * .28
    shadow, shine, edge, foot = (np.array(ImageColor.getrgb(c)) for c in palette)
    mix = np.clip(light, 0, 1)[:, :, None]
    color = np.uint8(np.round(shadow + mix * (shine - shadow)))
    face = Image.fromarray(color).convert("RGBA")
    face.putalpha(Image.fromarray(alpha))
    radius = max(1, round(height * .012))
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * radius + 1, 2 * radius + 1))
    edge_mask = Image.fromarray(cv2.dilate(alpha, kernel))
    outline = Image.new("RGBA", face.size, tuple(edge))
    outline.putalpha(edge_mask)
    depth = max(1, round(height * .018))
    result = Image.new("RGBA", face.size)
    result.paste(tuple(foot) + (255,), (1, depth, width + 2 * pad + 1, height + 2 * pad + depth),
                 edge_mask)
    result.alpha_composite(outline)
    result.alpha_composite(face)
    return result


def export(key, label, surface, folders):
    role = "pending" if key in PENDING else "status" if key in STATUS else "name"
    face = {"rewards": "BelohnungenTitel", "tasks": "AufgabenKopf"}.get(key, "BelohnungenAufgabe")
    height = 152 if key in {"rewards", "tasks"} else 80 if key in STATUS else 112
    alpha, material = silhouette(label, face)
    image = paint(alpha, material, height, PALETTES[surface][role])
    stream = io.BytesIO()
    image.save(stream, format="PNG", compress_level=9)
    data = stream.getvalue()
    for folder in folders:
        folder.mkdir(parents=True, exist_ok=True)
        path = folder / f"{key}_{surface}.png"
        if not path.exists() or path.read_bytes() != data:
            path.write_bytes(data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--figma-dir", type=Path)
    args = parser.parse_args()
    for locale in ("de", "en"):
        used = runtime_labels(locale)
        for key, label in localized(locale).items():
            for surface, keys in used.items():
                folders = [OUTPUT / locale] if key in keys else []
                if args.figma_dir:
                    folders.append(args.figma_dir / "exports" / locale)
                if folders:
                    export(key, label, surface, folders)
    if args.figma_dir:
        for key, (label, surfaces) in FIGMA_LABELS.items():
            for surface in surfaces:
                export(key, label, surface, [args.figma_dir / "lettering"])
        for key, (label, surfaces) in FIGMA_EXAMPLES.items():
            for surface in surfaces:
                export(key, label, surface, [args.figma_dir / "dynamic"])
        (args.figma_dir / "dynamic/labels.json").write_text(
            json.dumps(FIGMA_EXAMPLES, ensure_ascii=False, indent=2) + "\n", "utf-8"
        )


if __name__ == "__main__":
    main()
