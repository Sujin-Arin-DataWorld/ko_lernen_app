"""Verify L00 reading prerequisites and unseen transfer examples."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ONSETS = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
VOWELS = "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
CODAS = " ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"
CLUSTERS = set("ㄳㄵㄶㄺㄻㄼㄽㄾㄿㅀㅄ")
JAMO = set(ONSETS + VOWELS)
CANON = Path(__file__).with_name("L00_intro.md")


def unit_rows(document: str, heading: str, columns: int) -> dict[int, list[str]]:
    _, separator, section = document.partition(heading)
    if not separator:
        raise ValueError(f"missing section: {heading}")
    section = section.split("\n##", 1)[0]
    rows = {}
    for line in section.splitlines():
        match = re.match(r"^\| U([1-9]) \|", line)
        if not match:
            continue
        unit = int(match[1])
        cells = [cell.strip() for cell in line.strip("|").split("|")]
        if unit in rows or len(cells) != columns:
            raise ValueError(f"{heading}: invalid or duplicate U{unit} row")
        rows[unit] = cells[1:]
    if list(rows) != list(range(1, 10)):
        raise ValueError(f"{heading}: expected U1 through U9 in order")
    return rows


def spelling(text: str) -> set[tuple[str, str]]:
    """Return written onset, vowel and final independently of pronunciation."""
    parts = set()
    for char in text:
        if char.isspace():
            continue
        syllable = ord(char) - 0xAC00
        if not 0 <= syllable < 11172:
            raise ValueError(f"expected a Hangul syllable in {text!r}, found {char!r}")
        onset, remainder = divmod(syllable, 588)
        vowel, coda = divmod(remainder, 28)
        parts.update((("onset", ONSETS[onset]), ("vowel", VOWELS[vowel])))
        if coda:
            parts.add(("coda", CODAS[coda]))
    if not parts:
        raise ValueError("empty reading example")
    return parts


def reading_cards(field: str) -> list[dict[str, str]]:
    if " + 인사말(" in field:
        words, greetings = field.removesuffix(")").split(" + 인사말(", 1)
        field = f"{words}, {greetings.replace('·', ',')}"
    cards = []
    for item in field.split(","):
        match = re.fullmatch(r"([가-힣 ]+)(?:\[([가-힣 ]+)\])?(†)?", item.strip())
        if not match:
            raise ValueError(f"invalid reading example: {item.strip()!r}")
        card = {"text": match[1].strip(), "mode": "model_first" if match[3] else "read_first"}
        if match[2]:
            card["sound"] = match[2]
        cards.append(card)
    return cards


def validate(document: str) -> list[str]:
    units = unit_rows(document, "## 4. 단원 흐름", 5)
    transfers = unit_rows(document, "## 13. 처음 보는 예제로 확인", 4)
    taught: set[str] = set()
    seen: set[str] = set()
    errors = []
    for unit, (_, _, new_letters, words) in units.items():
        introduced = [char for char in new_letters if char in JAMO]
        repeated = {char for char in introduced if introduced.count(char) > 1}
        repeated |= taught.intersection(introduced)
        if repeated:
            errors.append(f"U{unit}: duplicate introductions {''.join(sorted(repeated))}")
        taught.update(introduced)
        allowed = {("onset", char) for char in set(ONSETS) & taught}
        allowed |= {("vowel", char) for char in set(VOWELS) & taught}
        if unit >= 7:
            finals = set(CODAS.strip())
            if unit == 7:
                finals -= CLUSTERS
            allowed |= {("coda", char) for char in finals}
        examples = [card["text"] for card in reading_cards(words)]
        test_word, _, _ = transfers[unit]
        if test_word in seen or test_word in examples:
            errors.append(f"U{unit}: transfer example {test_word!r} was already shown")
        for word in [*examples, test_word]:
            missing = spelling(word) - allowed
            if missing:
                errors.append(f"U{unit} {word!r}: untaught {sorted(missing)}")
        seen.update([*examples, test_word])
    if taught != JAMO:
        errors.append(f"missing modern initials or vowels: {''.join(sorted(JAMO - taught))}")
    return errors


def main() -> int:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else CANON
    try:
        errors = validate(path.read_text(encoding="utf-8"))
    except ValueError as error:
        errors = [str(error)]
    if errors:
        print("\n".join(errors))
        return 1
    print("L00: U1–U9, all 19 onsets and 21 vowels, nine unseen transfer examples.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
