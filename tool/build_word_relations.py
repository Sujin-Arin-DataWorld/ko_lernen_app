#!/usr/bin/env python3
"""Check or add the original word-web seed without erasing promoted content.

Language facts (synonym / antonym pairs) plus independently written DE/EN/KO
examples. Does not copy textbook sentences or pack order.

The seed is partial: Batch 19/20 and later promotions live in the existing
word_relations.json. Preserve their records, ordering, and payload metadata.
If a seed record disagrees with curated content, stop for reconciliation;
this command never silently overwrites an existing cluster. A missing live
file must be restored from Git, not reconstructed from this partial seed.

Default / --check: read-only freshness check. --write: add new seed records.
"""

from __future__ import annotations

import argparse
from copy import deepcopy
import csv
import json
from pathlib import Path
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools" / "content_factory"))
from word_relation_context import apply_reviewed_context

VOCAB = ROOT / "assets" / "data" / "korean_vocab.csv"
OUT = ROOT / "assets" / "data" / "word_relations.json"


def load_vocab() -> dict[str, dict[str, str]]:
    by_id: dict[str, dict[str, str]] = {}
    with VOCAB.open(encoding="utf-8", newline="") as handle:
        for row in csv.DictReader(handle):
            by_id[row["id"]] = row
    return by_id


def neighbor(
    ko: str,
    de: str,
    en: str,
    nuance_de: str = "",
    nuance_en: str = "",
    vocab_id: str = "",
) -> dict[str, str]:
    return {
        "ko": ko,
        "de": de,
        "en": en,
        "nuanceDe": nuance_de,
        "nuanceEn": nuance_en,
        "vocabId": vocab_id,
    }


def expression(
    ko: str,
    de: str,
    en: str,
    example_ko: str,
    example_de: str,
    example_en: str,
) -> dict[str, str]:
    return {
        "ko": ko,
        "de": de,
        "en": en,
        "exampleKo": example_ko,
        "exampleDe": example_de,
        "exampleEn": example_en,
    }


def cluster(
    cid: str,
    source_id: str,
    vocab: dict[str, dict[str, str]],
    *,
    synonyms: list[dict[str, str]] | None = None,
    antonyms: list[dict[str, str]] | None = None,
    related: list[dict[str, str]] | None = None,
    expressions: list[dict[str, str]] | None = None,
) -> dict[str, object]:
    row = vocab[source_id]
    return {
        "id": cid,
        "sourceKo": row["korean"],
        "sourceVocabId": source_id,
        "sourceDe": (row.get("german") or "").strip(),
        "sourceEn": (row.get("english") or "").strip(),
        "level": row["level"],
        "synonyms": synonyms or [],
        "antonyms": antonyms or [],
        "related": related or [],
        "expressions": expressions or [],
    }


def build(vocab: dict[str, dict[str, str]]) -> list[dict[str, object]]:
    return [
        cluster(
            "rel_a1_0001",
            "vocab_a1_0001",
            vocab,
            synonyms=[
                neighbor(
                    "안녕",
                    "Hallo / Tschüss (informell)",
                    "Hi / Bye (informal)",
                    "Informelle Begrüßung oder Verabschiedung in vertrauten Beziehungen. Bei Unbekannten und in förmlichen Situationen ist 안녕하세요 angemessener.",
                    "An informal greeting or goodbye in close relationships. Use 안녕하세요 with strangers and in formal situations.",
                    "vocab_a1_0002",
                )
            ],
            related=[
                neighbor(
                    "안녕히 가세요",
                    "Auf Wiedersehen (zum Gehenden)",
                    "Goodbye (to the person leaving)",
                    "Du sagst es, wenn die andere Person geht.",
                    "You say this when the other person is leaving.",
                    "vocab_a1_0165",
                ),
                neighbor(
                    "처음 뵙겠습니다",
                    "Freut mich, Sie kennenzulernen",
                    "Nice to meet you (formal)",
                    "Passt zur ersten Begegnung, oft direkt nach der Begrüßung.",
                    "Fits a first meeting, often right after the greeting.",
                    "vocab_a1_0169",
                ),
            ],
            expressions=[
                expression(
                    "안녕하세요, 처음 뵙겠습니다",
                    "Guten Tag, schön Sie kennenzulernen",
                    "Hello, nice to meet you",
                    "안녕하세요, 처음 뵙겠습니다. 저는 수진이에요.",
                    "Guten Tag, schön Sie kennenzulernen. Ich bin Sujin.",
                    "Hello, nice to meet you. I'm Sujin.",
                )
            ],
        ),
        cluster(
            "rel_a1_0002",
            "vocab_a1_0003",
            vocab,
            synonyms=[
                neighbor(
                    "고마워요",
                    "Danke (höflich-informell)",
                    "Thank you (polite informal)",
                    "Höflich und weniger förmlich als 감사합니다. Passt oft auch im Alltag mit Personen, die du nicht gut kennst; der Umgangston entscheidet.",
                    "Polite and less formal than 감사합니다. It can also suit everyday exchanges with people you do not know well, depending on the tone of the interaction.",
                    "vocab_a1_0004",
                )
            ],
            related=[
                neighbor(
                    "천만에요",
                    "Gern geschehen",
                    "You're welcome",
                    "Antwort auf Dank. Etwas förmlicher als ein kurzes 아니에요.",
                    "A reply to thanks. A bit more formal than a short 아니에요.",
                    "vocab_a1_0172",
                )
            ],
            expressions=[
                expression(
                    "도와주셔서 감사합니다",
                    "Vielen Dank für Ihre Hilfe",
                    "Thank you for your help",
                    "길을 알려 주셔서 감사합니다.",
                    "Danke, dass Sie mir den Weg erklärt haben.",
                    "Thank you for showing me the way.",
                )
            ],
        ),
        cluster(
            "rel_a1_0003",
            "vocab_a1_0005",
            vocab,
            synonyms=[
                neighbor(
                    "미안해요",
                    "Es tut mir leid",
                    "I'm sorry",
                    "Eine höfliche, weniger förmliche Entschuldigung. 죄송합니다 zeigt mehr Respekt und passt besonders in förmlichen Situationen.",
                    "A polite, less formal apology. 죄송합니다 conveys greater deference and is especially useful in formal situations.",
                    "vocab_a1_0006",
                )
            ],
            related=[
                neighbor(
                    "실례합니다",
                    "Entschuldigen Sie",
                    "Excuse me",
                    "Zum höflichen Unterbrechen, Ansprechen oder Vorbeigehen; auch nach einer kleinen Störung, etwa wenn man jemanden anstößt.",
                    "For politely interrupting, getting attention, or passing by; also after a minor intrusion, such as bumping into someone.",
                    "vocab_a1_0174",
                )
            ],
            expressions=[
                expression(
                    "늦어서 죄송합니다",
                    "Entschuldigung, dass ich zu spät bin",
                    "Sorry I'm late",
                    "버스가 막혀서 늦었습니다. 죄송합니다.",
                    "Der Bus steckte fest, deshalb komme ich zu spät. Entschuldigung.",
                    "The bus was stuck, so I'm late. I'm sorry.",
                )
            ],
        ),
        cluster(
            "rel_a1_0004",
            "vocab_a1_0007",
            vocab,
            synonyms=[
                neighbor(
                    "문제없어요",
                    "kein Problem",
                    "there is no problem",
                    "Zur Beruhigung, wenn etwas in Ordnung ist.",
                    "Used to reassure someone that things are okay.",
                    "vocab_a1_0397",
                )
            ],
            related=[
                neighbor(
                    "걱정하다",
                    "sich Sorgen machen",
                    "to worry",
                    "Oft in der Beruhigung: 걱정 마세요.",
                    "Often in reassurance: 걱정 마세요.",
                ),
                neighbor(
                    "괜찮다",
                    "in Ordnung sein",
                    "to be okay",
                    "Grundform der höflichen Alltagsform 괜찮아요.",
                    "The dictionary form. 괜찮아요 is the polite everyday form.",
                )
            ],
            expressions=[
                expression(
                    "괜찮아요, 걱정 마세요",
                    "Schon gut, mach dir keine Sorgen",
                    "It's okay, don't worry",
                    "가방을 떨어뜨렸지만 괜찮아요. 걱정 마세요.",
                    "Die Tasche ist gefallen, aber es ist okay. Mach dir keine Sorgen.",
                    "The bag fell, but it's okay. Don't worry.",
                )
            ],
        ),
        cluster(
            "rel_a1_0005",
            "vocab_a1_0008",
            vocab,
            antonyms=[
                neighbor(
                    "아니요",
                    "Nein",
                    "No",
                    "Klare Absage. 네 bestätigt, 아니요 lehnt ab.",
                    "A clear no. 네 agrees, 아니요 refuses.",
                    "vocab_a1_0009",
                )
            ],
            related=[
                neighbor(
                    "알겠어요",
                    "Verstanden",
                    "I see / Got it",
                    "Bestätigt, dass du etwas verstanden hast oder einer Bitte nachkommen wirst. Kann auch auf eine entsprechende Frage antworten.",
                    "Confirms that you have understood or will follow a request. It can also answer a question asking for that confirmation.",
                )
            ],
            expressions=[
                expression(
                    "네, 맞아요",
                    "Ja, genau",
                    "Yes, that's right",
                    "이게 네 가방이에요? 네, 맞아요.",
                    "Ist das deine Tasche? Ja, genau.",
                    "Is this your bag? Yes, that's right.",
                )
            ],
        ),
        cluster(
            "rel_a1_0006",
            "vocab_a1_0032",
            vocab,
            synonyms=[
                neighbor(
                    "아빠",
                    "Papa",
                    "dad",
                    "Vertraute Bezeichnung für den eigenen Vater, auch unter Erwachsenen. 아버지 ist förmlicher und passt eher in offizielle Texte.",
                    "A familiar word for your own father, also used by adults. 아버지 is more formal and more suitable for official writing.",
                    "vocab_a1_0034",
                )
            ],
            related=[
                neighbor(
                    "어머니",
                    "Mutter (formell)",
                    "mother (formal)",
                    "Das formelle Paar zu 아버지.",
                    "The formal pair with 아버지.",
                    "vocab_a1_0033",
                ),
                neighbor(
                    "가족",
                    "Familie",
                    "family",
                    "Der größere Kreis um Vater und Mutter.",
                    "The wider circle around father and mother.",
                    "vocab_a1_0018",
                ),
            ],
            expressions=[
                expression(
                    "우리 아버지",
                    "mein Vater / unser Vater",
                    "my father / our father",
                    "우리 아버지는 주말에 요리해요.",
                    "Mein Vater kocht am Wochenende.",
                    "My father cooks on the weekend.",
                )
            ],
        ),
        cluster(
            "rel_a1_0007",
            "vocab_a1_0033",
            vocab,
            synonyms=[
                neighbor(
                    "엄마",
                    "Mama",
                    "mom",
                    "In der Familie ist 엄마 auch bei Erwachsenen gebräuchlich. 어머니 klingt neutraler oder respektvoller.",
                    "Adults also use 엄마 within the family. 어머니 is a more neutral or respectful term.",
                    "vocab_a1_0035",
                )
            ],
            related=[
                neighbor(
                    "아버지",
                    "Vater (formell)",
                    "father (formal)",
                    "Das formelle Paar zu 어머니.",
                    "The formal pair with 어머니.",
                    "vocab_a1_0032",
                )
            ],
            expressions=[
                expression(
                    "어머니께 전화하다",
                    "die Mutter anrufen",
                    "to call one's mother",
                    "저녁에 어머니께 전화할게요.",
                    "Am Abend rufe ich meine Mutter an.",
                    "I'll call my mother in the evening.",
                )
            ],
        ),
        cluster(
            "rel_a1_0008",
            "vocab_a1_0036",
            vocab,
            related=[
                neighbor(
                    "오빠",
                    "älterer Bruder (Sicht der Frau)",
                    "older brother (said by a woman)",
                    "Dieselbe Person, aber aus der Sicht einer jüngeren Frau.",
                    "The same person, but from a younger woman's point of view.",
                    "vocab_a1_0037",
                ),
                neighbor(
                    "누나",
                    "ältere Schwester (Sicht des Mannes)",
                    "older sister (said by a man)",
                    "Das Schwesterwort aus männlicher Sicht.",
                    "The sister word from a man's point of view.",
                    "vocab_a1_0038",
                ),
                neighbor(
                    "언니",
                    "ältere Schwester (Sicht der Frau)",
                    "older sister (said by a woman)",
                    "Das Schwesterwort aus weiblicher Sicht.",
                    "The sister word from a woman's point of view.",
                    "vocab_a1_0039",
                ),
            ],
            expressions=[
                expression(
                    "형한테 묻다",
                    "den älteren Bruder fragen",
                    "to ask one's older brother",
                    "이 길을 몰라서 형한테 물어볼게요.",
                    "Ich kenne den Weg nicht, deshalb frage ich meinen älteren Bruder.",
                    "I don't know this road, so I'll ask my older brother.",
                )
            ],
        ),
        cluster(
            "rel_a1_0009",
            "vocab_a1_0015",
            vocab,
            related=[
                neighbor(
                    "남자친구",
                    "Freund (Beziehung)",
                    "boyfriend",
                    "Nur die romantische Beziehung, nicht jeder männliche Freund.",
                    "Only a romantic partner, not every male friend.",
                    "vocab_a1_0016",
                ),
                neighbor(
                    "여자친구",
                    "Freundin (Beziehung)",
                    "girlfriend",
                    "Nur die romantische Beziehung, nicht jede Freundin.",
                    "Only a romantic partner, not every female friend.",
                    "vocab_a1_0017",
                ),
            ],
            expressions=[
                expression(
                    "친구랑 만나다",
                    "sich mit einem Freund treffen",
                    "to meet a friend",
                    "오늘 저녁에 친구랑 만나요.",
                    "Heute Abend treffe ich mich mit einem Freund.",
                    "I'm meeting a friend this evening.",
                )
            ],
        ),
        cluster(
            "rel_a1_0010",
            "vocab_a1_0116",
            vocab,
            synonyms=[
                neighbor(
                    "커다랗다",
                    "sehr groß / riesig",
                    "very large / huge",
                    "Stärker als 크다. Für etwas, das deutlich größer wirkt.",
                    "Stronger than 크다. For something that looks clearly huge.",
                )
            ],
            antonyms=[
                neighbor(
                    "작다",
                    "klein",
                    "small",
                    "Das direkte Gegenteil bei Größe.",
                    "The direct opposite for size.",
                    "vocab_a1_0117",
                )
            ],
            related=[
                neighbor(
                    "사이즈",
                    "Größe",
                    "size",
                    "Beim Kleidung- oder Schuhkauf.",
                    "When buying clothes or shoes.",
                    "vocab_a2_0097",
                )
            ],
            expressions=[
                expression(
                    "큰일 나다",
                    "in große Schwierigkeiten geraten",
                    "to get into big trouble",
                    "열쇠를 집에 두고 와서 큰일 났어요.",
                    "Ich habe den Schlüssel zu Hause gelassen. Jetzt sitze ich in der Patsche.",
                    "I left my keys at home. Now I'm in big trouble.",
                )
            ],
        ),
        cluster(
            "rel_a1_0011",
            "vocab_a1_0117",
            vocab,
            synonyms=[
                neighbor(
                    "조그맣다",
                    "winzig / sehr klein",
                    "tiny / very small",
                    "Betont die geringe Größe; kann liebevoll klingen, muss aber nicht niedlich gemeint sein.",
                    "Emphasizes small size; it can sound affectionate without necessarily implying cuteness.",
                )
            ],
            antonyms=[
                neighbor(
                    "크다",
                    "groß",
                    "big",
                    "Das direkte Gegenteil bei Größe.",
                    "The direct opposite for size.",
                    "vocab_a1_0116",
                )
            ],
            related=[
                neighbor(
                    "조금",
                    "ein bisschen",
                    "a little",
                    "Menge, nicht Körpergröße.",
                    "Amount, not physical size.",
                    "vocab_a2_0082",
                )
            ],
            expressions=[
                expression(
                    "작은 가게",
                    "ein kleiner Laden",
                    "a small shop",
                    "집 앞에 작은 가게가 있어요.",
                    "Vor dem Haus gibt es einen kleinen Laden.",
                    "There is a small shop in front of the house.",
                )
            ],
        ),
        cluster(
            "rel_a1_0012",
            "vocab_a1_0115",
            vocab,
            synonyms=[
                neighbor(
                    "괜찮다",
                    "in Ordnung / ganz gut",
                    "okay / quite good",
                    "In einer Bewertung kann 괜찮다 bedeuten, dass etwas in Ordnung ist. 좋다 drückt oft stärkere Zustimmung aus.",
                    "In an evaluation, 괜찮다 can mean that something is okay. 좋다 often expresses stronger approval.",
                )
            ],
            antonyms=[
                neighbor(
                    "싫다",
                    "nicht mögen / unangenehm finden",
                    "to dislike / to find unpleasant",
                    "Bei Vorlieben stehen sich 커피가 좋아요 und 커피가 싫어요 gegenüber. Für die Qualität einer Sache ist 나쁘다 ein häufiger Gegensatz zu 좋다.",
                    "For preferences, compare 커피가 좋아요 with 커피가 싫어요. When judging quality, 나쁘다 is a common opposite of 좋다.",
                )
            ],
            related=[
                neighbor(
                    "좋아하다",
                    "mögen",
                    "to like",
                    "Ein Verb für die Vorliebe einer Person, etwa 커피를 좋아해요. 좋다 beschreibt eine Eigenschaft oder ein Gefühl, etwa 커피가 좋아요.",
                    "A verb expressing someone’s preference, as in 커피를 좋아해요. 좋다 describes a quality or feeling, as in 커피가 좋아요.",
                    "vocab_a1_0099",
                )
            ],
            expressions=[
                expression(
                    "좋은 생각이에요",
                    "Das ist eine gute Idee",
                    "That's a good idea",
                    "같이 걸어서 가요. 좋은 생각이에요.",
                    "Lass uns zu Fuß gehen. Das ist eine gute Idee.",
                    "Let's walk there. That's a good idea.",
                )
            ],
        ),
        cluster(
            "rel_a1_0013",
            "vocab_a1_0119",
            vocab,
            antonyms=[
                neighbor(
                    "싸다",
                    "günstig / billig",
                    "cheap / inexpensive",
                    "Der Preisgegensatz zu 비싸다.",
                    "The price opposite of 비싸다.",
                    "vocab_a1_0120",
                )
            ],
            related=[
                neighbor(
                    "돈",
                    "Geld",
                    "money",
                    "Der Grund, warum der Preis zählt.",
                    "The reason the price matters.",
                )
            ],
            expressions=[
                expression(
                    "너무 비싸요",
                    "Das ist zu teuer",
                    "That's too expensive",
                    "이 코트는 예쁜데 너무 비싸요.",
                    "Dieser Mantel ist schön, aber zu teuer.",
                    "This coat is pretty, but it's too expensive.",
                )
            ],
        ),
        cluster(
            "rel_a1_0014",
            "vocab_a1_0120",
            vocab,
            synonyms=[
                neighbor(
                    "저렴하다",
                    "preiswert",
                    "inexpensive / reasonably priced",
                    "Etwas förmlicher; betont einen günstigen Preis, ohne die negative Qualitätsbewertung anzudeuten, die 싸다 je nach Kontext haben kann.",
                    "Somewhat more formal; emphasizes a low price without the suggestion of poor quality that 싸다 can carry in context.",
                )
            ],
            antonyms=[
                neighbor(
                    "비싸다",
                    "teuer",
                    "expensive",
                    "Der Preisgegensatz zu 싸다.",
                    "The price opposite of 싸다.",
                    "vocab_a1_0119",
                )
            ],
            related=[
                neighbor(
                    "할인",
                    "Rabatt",
                    "discount",
                    "Wenn etwas günstiger wird.",
                    "When something becomes cheaper.",
                )
            ],
            expressions=[
                expression(
                    "싸게 사다",
                    "günstig kaufen",
                    "to buy something cheaply",
                    "시장에서 과일을 싸게 샀어요.",
                    "Auf dem Markt habe ich Obst günstig gekauft.",
                    "I bought fruit cheaply at the market.",
                )
            ],
        ),
        cluster(
            "rel_a1_0015",
            "vocab_a1_0121",
            vocab,
            antonyms=[
                neighbor(
                    "맛없다",
                    "nicht lecker sein",
                    "to taste bad",
                    "Das direkte Gegenteil beim Essen.",
                    "The direct opposite for food.",
                    "vocab_a1_0209",
                )
            ],
            related=[
                neighbor(
                    "먹다",
                    "essen",
                    "to eat",
                    "Die Handlung zum Geschmack.",
                    "The action that goes with taste.",
                    "vocab_a1_0089",
                )
            ],
            expressions=[
                expression(
                    "정말 맛있어요",
                    "Das schmeckt wirklich gut",
                    "This is really delicious",
                    "이 김치찌개 정말 맛있어요.",
                    "Dieses Kimchi-Jjigae schmeckt wirklich gut.",
                    "This kimchi stew is really delicious.",
                )
            ],
        ),
        cluster(
            "rel_a1_0016",
            "vocab_a1_0123",
            vocab,
            antonyms=[
                neighbor(
                    "시끄럽다",
                    "laut / lärmend",
                    "loud / noisy",
                    "Das Gegenteil von ruhig.",
                    "The opposite of quiet.",
                    "vocab_a1_0124",
                )
            ],
            related=[
                neighbor(
                    "도서관",
                    "Bibliothek",
                    "library",
                    "Ein Ort, an dem 조용하다 erwartet wird.",
                    "A place where 조용하다 is expected.",
                )
            ],
            expressions=[
                expression(
                    "좀 조용히 해 주세요",
                    "Bitte sei etwas leiser",
                    "Please keep it down a bit",
                    "도서관이니까 좀 조용히 해 주세요.",
                    "Wir sind in der Bibliothek, bitte sei etwas leiser.",
                    "We're in the library, so please keep it down a bit.",
                )
            ],
        ),
        cluster(
            "rel_a1_0017",
            "vocab_a1_0124",
            vocab,
            antonyms=[
                neighbor(
                    "조용하다",
                    "leise / ruhig",
                    "quiet",
                    "Das Gegenteil von laut.",
                    "The opposite of loud.",
                    "vocab_a1_0123",
                )
            ],
            related=[
                neighbor(
                    "소리",
                    "Geräusch / Stimme",
                    "sound / voice",
                    "Was laut oder leise sein kann.",
                    "What can be loud or quiet.",
                )
            ],
            expressions=[
                expression(
                    "밖이 너무 시끄러워요",
                    "Draußen ist es zu laut",
                    "It's too noisy outside",
                    "창문을 열면 밖이 너무 시끄러워요.",
                    "Wenn ich das Fenster öffne, ist es draußen zu laut.",
                    "If I open the window, it's too noisy outside.",
                )
            ],
        ),
        cluster(
            "rel_a1_0018",
            "vocab_a1_0125",
            vocab,
            antonyms=[
                neighbor(
                    "쉽다",
                    "einfach / leicht",
                    "easy",
                    "Das Gegenteil von schwierig.",
                    "The opposite of difficult.",
                    "vocab_a1_0126",
                )
            ],
            related=[
                neighbor(
                    "공부하다",
                    "lernen / studieren",
                    "to study",
                    "Was oft schwierig oder leicht wirkt.",
                    "What often feels hard or easy.",
                    "vocab_a2_0039",
                )
            ],
            expressions=[
                expression(
                    "한국어가 어려워요",
                    "Koreanisch ist schwierig",
                    "Korean is difficult",
                    "처음에는 한국어가 어려워요. 그래도 매일 조금 해요.",
                    "Am Anfang ist Koreanisch schwierig. Trotzdem mache ich jeden Tag ein bisschen.",
                    "At first Korean is difficult. Still, I do a little every day.",
                )
            ],
        ),
        cluster(
            "rel_a1_0019",
            "vocab_a1_0126",
            vocab,
            synonyms=[
                neighbor(
                    "간단하다",
                    "einfach / unkompliziert",
                    "simple / straightforward",
                    "Wenig Schritte oder Bestandteile, unkompliziert. Eine einfache Struktur ist nicht automatisch leicht auszuführen.",
                    "Few steps or parts; uncomplicated. A simple structure is not necessarily easy to carry out.",
                )
            ],
            antonyms=[
                neighbor(
                    "어렵다",
                    "schwierig",
                    "difficult",
                    "Das Gegenteil von leicht.",
                    "The opposite of easy.",
                    "vocab_a1_0125",
                )
            ],
            related=[
                neighbor(
                    "이해하다",
                    "verstehen",
                    "to understand",
                    "Wenn etwas leicht ist, versteht man es schneller.",
                    "When something is easy, you understand it faster.",
                    "vocab_a2_0047",
                )
            ],
            expressions=[
                expression(
                    "이 문제는 쉬워요",
                    "Diese Aufgabe ist leicht",
                    "This question is easy",
                    "첫 문제는 쉬워요. 천천히 읽어 보세요.",
                    "Die erste Aufgabe ist leicht. Lies sie langsam.",
                    "The first question is easy. Read it slowly.",
                )
            ],
        ),
        cluster(
            "rel_a1_0020",
            "vocab_a1_0128",
            vocab,
            antonyms=[
                neighbor(
                    "짧다",
                    "kurz",
                    "short",
                    "Gegenteil bei Zeit, Haar oder Weg.",
                    "Opposite for time, hair, or a path.",
                    "vocab_a1_0129",
                )
            ],
            related=[
                neighbor(
                    "시간",
                    "Zeit",
                    "time",
                    "Ein langes Video oder eine lange Wartezeit.",
                    "A long video or a long wait.",
                )
            ],
            expressions=[
                expression(
                    "머리가 길어요",
                    "Die Haare sind lang",
                    "The hair is long",
                    "요즘 머리를 안 잘라서 머리가 길어요.",
                    "Ich habe mir die Haare lange nicht schneiden lassen, deshalb sind sie lang.",
                    "I haven't cut my hair lately, so it's long.",
                )
            ],
        ),
        cluster(
            "rel_a1_0021",
            "vocab_a1_0129",
            vocab,
            antonyms=[
                neighbor(
                    "길다",
                    "lang",
                    "long",
                    "Gegenteil bei Zeit, Haar oder Weg.",
                    "Opposite for time, hair, or a path.",
                    "vocab_a1_0128",
                )
            ],
            related=[
                neighbor(
                    "잠깐",
                    "kurz / einen Moment",
                    "a moment / briefly",
                    "Kurze Zeit, nicht kurze Haare.",
                    "A short time, not short hair.",
                    "vocab_a1_0202",
                )
            ],
            expressions=[
                expression(
                    "짧게 말하다",
                    "sich kurz fassen",
                    "to keep it short",
                    "시간이 없어서 짧게 말할게요.",
                    "Wir haben wenig Zeit, deshalb fasse ich mich kurz.",
                    "We don't have much time, so I'll keep it short.",
                )
            ],
        ),
        cluster(
            "rel_a1_0022",
            "vocab_a1_0087",
            vocab,
            antonyms=[
                neighbor(
                    "오다",
                    "kommen",
                    "to come",
                    "Richtung zum Sprecher. 가다 geht weg, 오다 kommt her.",
                    "Direction toward the speaker. 가다 goes away, 오다 comes here.",
                    "vocab_a1_0088",
                )
            ],
            related=[
                neighbor(
                    "도착하다",
                    "ankommen",
                    "to arrive",
                    "Das Ende des Weggehens.",
                    "The end of going somewhere.",
                    "vocab_a2_0044",
                )
            ],
            expressions=[
                expression(
                    "집에 가다",
                    "nach Hause gehen",
                    "to go home",
                    "이제 집에 갈게요. 내일 봐요.",
                    "Ich gehe jetzt nach Hause. Bis morgen.",
                    "I'm going home now. See you tomorrow.",
                )
            ],
        ),
        cluster(
            "rel_a1_0023",
            "vocab_a1_0088",
            vocab,
            antonyms=[
                neighbor(
                    "가다",
                    "gehen",
                    "to go",
                    "Richtung weg vom Sprecher.",
                    "Direction away from the speaker.",
                    "vocab_a1_0087",
                )
            ],
            related=[
                neighbor(
                    "들어오다",
                    "hereinkommen",
                    "to come in",
                    "Kommen plus Bewegung nach innen.",
                    "Coming plus movement inward.",
                )
            ],
            expressions=[
                expression(
                    "이리 오세요",
                    "Kommen Sie bitte her",
                    "Please come this way",
                    "이쪽으로 오세요. 자리가 있어요.",
                    "Kommen Sie bitte hierher. Es ist noch Platz.",
                    "Please come this way. There's a seat.",
                )
            ],
        ),
        cluster(
            "rel_a1_0024",
            "vocab_a1_0089",
            vocab,
            related=[
                neighbor(
                    "마시다",
                    "trinken",
                    "to drink",
                    "Die Schwesterhandlung zu essen.",
                    "The sister action of eating.",
                    "vocab_a1_0090",
                ),
                neighbor(
                    "밥",
                    "Reis / Mahlzeit",
                    "rice / meal",
                    "밥을 먹다 bedeutet je nach Kontext Reis essen oder eine Mahlzeit einnehmen.",
                    "밥을 먹다 means eating rice or having a meal, depending on context.",
                    "vocab_a1_0022",
                ),
            ],
            expressions=[
                expression(
                    "밥 먹었어요?",
                    "Hast du schon gegessen?",
                    "Have you eaten?",
                    "밥 먹었어요? 아직이면 같이 가요.",
                    "Hast du schon gegessen? Wenn nicht, gehen wir zusammen.",
                    "Have you eaten? If not, let's go together.",
                )
            ],
        ),
        cluster(
            "rel_a1_0025",
            "vocab_a1_0091",
            vocab,
            antonyms=[
                neighbor(
                    "없다",
                    "nicht haben / nicht da sein",
                    "to not have / to not be there",
                    "Existenz oder Besitz verneinen.",
                    "Denies existence or possession.",
                    "vocab_a1_0092",
                )
            ],
            related=[
                neighbor(
                    "집",
                    "Haus / Zuhause",
                    "house / home",
                    "Oft in 집에 있어요.",
                    "Often in 집에 있어요.",
                    "vocab_a1_0019",
                )
            ],
            expressions=[
                expression(
                    "시간 있어요?",
                    "Hast du Zeit?",
                    "Do you have time?",
                    "잠깐 이야기할 시간 있어요?",
                    "Hast du kurz Zeit zum Reden?",
                    "Do you have a moment to talk?",
                )
            ],
        ),
        cluster(
            "rel_a1_0026",
            "vocab_a1_0092",
            vocab,
            antonyms=[
                neighbor(
                    "있다",
                    "sein / haben",
                    "to be / to have",
                    "Existenz oder Besitz bejahen.",
                    "Affirms existence or possession.",
                    "vocab_a1_0091",
                )
            ],
            related=[
                neighbor(
                    "부족하다",
                    "nicht ausreichen",
                    "to be insufficient",
                    "Etwas fehlt ganz (없다) oder reicht nicht aus (부족하다).",
                    "Something can be absent (없다) or insufficient (부족하다).",
                )
            ],
            expressions=[
                expression(
                    "문제 없어요",
                    "Kein Problem",
                    "No problem",
                    "천천히 해도 돼요. 문제 없어요.",
                    "Du kannst dir Zeit lassen. Kein Problem.",
                    "You can take your time. No problem.",
                )
            ],
        ),
        cluster(
            "rel_a1_0027",
            "vocab_a1_0099",
            vocab,
            antonyms=[
                neighbor(
                    "싫어하다",
                    "nicht mögen",
                    "to dislike",
                    "Das aktive Gegenteil von mögen.",
                    "The active opposite of liking.",
                    "vocab_a1_0100",
                )
            ],
            related=[
                neighbor(
                    "사랑하다",
                    "lieben",
                    "to love",
                    "Deutlich stärker als 좋아하다.",
                    "Much stronger than 좋아하다.",
                    "vocab_a1_0101",
                )
            ],
            expressions=[
                expression(
                    "이거 좋아해요",
                    "Ich mag das",
                    "I like this",
                    "매운 음식 좋아해요. 김치찌개요.",
                    "Ich mag scharfes Essen. Kimchi-Jjigae.",
                    "I like spicy food. Kimchi stew.",
                )
            ],
        ),
        cluster(
            "rel_a1_0028",
            "vocab_a1_0100",
            vocab,
            antonyms=[
                neighbor(
                    "좋아하다",
                    "mögen",
                    "to like",
                    "Das aktive Gegenteil von ablehnen.",
                    "The active opposite of disliking.",
                    "vocab_a1_0099",
                )
            ],
            related=[
                neighbor(
                    "피하다",
                    "meiden",
                    "to avoid",
                    "Nicht nur nicht mögen, sondern aus dem Weg gehen.",
                    "Not just disliking, but staying away.",
                )
            ],
            expressions=[
                expression(
                    "커피는 싫어해요",
                    "Kaffee mag ich nicht",
                    "I don't like coffee",
                    "커피는 싫어해요. 차 주세요.",
                    "Kaffee mag ich nicht. Bitte Tee.",
                    "I don't like coffee. Tea, please.",
                )
            ],
        ),
        cluster(
            "rel_a1_0029",
            "vocab_a1_0105",
            vocab,
            antonyms=[
                neighbor(
                    "모르다",
                    "nicht wissen",
                    "to not know",
                    "Das direkte Gegenteil von wissen.",
                    "The direct opposite of knowing.",
                    "vocab_a1_0106",
                )
            ],
            related=[
                neighbor(
                    "기억하다",
                    "sich erinnern",
                    "to remember",
                    "Wissen, das wiederkommt.",
                    "Knowledge that comes back.",
                    "vocab_a2_0046",
                )
            ],
            expressions=[
                expression(
                    "잘 알아요",
                    "Ich kenne das gut",
                    "I know that well",
                    "이 길은 잘 알아요. 제가 안내할게요.",
                    "Diesen Weg kenne ich gut. Ich zeige Ihnen den Weg.",
                    "I know this route well. I'll show you the way.",
                )
            ],
        ),
        cluster(
            "rel_a1_0030",
            "vocab_a1_0106",
            vocab,
            antonyms=[
                neighbor(
                    "알다",
                    "wissen / kennen",
                    "to know",
                    "Das direkte Gegenteil von nicht wissen.",
                    "The direct opposite of not knowing.",
                    "vocab_a1_0105",
                )
            ],
            related=[
                neighbor(
                    "묻다",
                    "fragen",
                    "to ask",
                    "Was man tut, wenn man etwas nicht weiß.",
                    "What you do when you don't know something.",
                )
            ],
            expressions=[
                expression(
                    "잘 모르겠어요",
                    "Ich bin mir nicht sicher",
                    "I'm not sure",
                    "이 단어 뜻은 잘 모르겠어요.",
                    "Die Bedeutung dieses Wortes kenne ich nicht genau.",
                    "I'm not sure what this word means.",
                )
            ],
        ),
        cluster(
            "rel_a1_0031",
            "vocab_a1_0107",
            vocab,
            antonyms=[
                neighbor(
                    "받다",
                    "bekommen / empfangen",
                    "to receive / to get",
                    "Die Gegenrichtung von geben.",
                    "The opposite direction of giving.",
                    "vocab_a1_0108",
                )
            ],
            related=[
                neighbor(
                    "선물",
                    "Geschenk",
                    "gift",
                    "Was man oft gibt oder bekommt.",
                    "What people often give or receive.",
                )
            ],
            expressions=[
                expression(
                    "이거 드릴게요",
                    "Das gebe ich Ihnen",
                    "I'll give this to you",
                    "남은 빵이 있어요. 이거 드릴게요.",
                    "Es ist noch Brot übrig. Das gebe ich Ihnen.",
                    "There's bread left. I'll give this to you.",
                )
            ],
        ),
        cluster(
            "rel_a1_0032",
            "vocab_a1_0108",
            vocab,
            antonyms=[
                neighbor(
                    "주다",
                    "geben",
                    "to give",
                    "Die Gegenrichtung von bekommen.",
                    "The opposite direction of receiving.",
                    "vocab_a1_0107",
                )
            ],
            related=[
                neighbor(
                    "문자",
                    "Nachricht",
                    "text message",
                    "Etwas, das man oft bekommt.",
                    "Something people often receive.",
                )
            ],
            expressions=[
                expression(
                    "메시지를 받다",
                    "eine Nachricht bekommen",
                    "to get a message",
                    "방금 친구에게 메시지를 받았어요.",
                    "Gerade habe ich eine Nachricht von einem Freund bekommen.",
                    "I just got a message from a friend.",
                )
            ],
        ),
        cluster(
            "rel_a1_0033",
            "vocab_a1_0103",
            vocab,
            synonyms=[
                neighbor(
                    "이야기하다",
                    "sich unterhalten / erzählen",
                    "to talk / to tell",
                    "Für Gespräche und Erzählungen, aber auch für eine kurze Mitteilung. Nicht automatisch länger oder freundlicher als 말하다.",
                    "Used for conversations and stories, but also for a brief remark. It does not automatically mean speaking longer or more gently than 말하다.",
                )
            ],
            related=[
                neighbor(
                    "듣다",
                    "hören / zuhören",
                    "to listen / to hear",
                    "Die andere Seite des Sprechens.",
                    "The other side of speaking.",
                    "vocab_a1_0095",
                )
            ],
            expressions=[
                expression(
                    "천천히 말해 주세요",
                    "Bitte sprich langsam",
                    "Please speak slowly",
                    "한국어를 배우고 있어요. 천천히 말해 주세요.",
                    "Ich lerne Koreanisch. Bitte sprich langsam.",
                    "I'm learning Korean. Please speak slowly.",
                )
            ],
        ),
        cluster(
            "rel_a1_0034",
            "vocab_a1_0029",
            vocab,
            related=[
                neighbor(
                    "내일",
                    "morgen",
                    "tomorrow",
                    "Der Tag nach heute.",
                    "The day after today.",
                    "vocab_a1_0030",
                ),
                neighbor(
                    "어제",
                    "gestern",
                    "yesterday",
                    "Der Tag vor heute.",
                    "The day before today.",
                    "vocab_a1_0031",
                ),
            ],
            expressions=[
                expression(
                    "오늘 어때요?",
                    "Wie ist dein Tag heute?",
                    "How's today going?",
                    "오늘 어때요? 바빠요?",
                    "Wie ist dein Tag heute? Bist du beschäftigt?",
                    "How's today going? Are you busy?",
                )
            ],
        ),
        cluster(
            "rel_a1_0035",
            "vocab_a1_0030",
            vocab,
            related=[
                neighbor(
                    "오늘",
                    "heute",
                    "today",
                    "Der Tag vor morgen.",
                    "The day before tomorrow.",
                    "vocab_a1_0029",
                ),
                neighbor(
                    "모레",
                    "übermorgen",
                    "the day after tomorrow",
                    "Noch ein Tag weiter als 내일.",
                    "One more day after 내일.",
                ),
            ],
            expressions=[
                expression(
                    "내일 봐요",
                    "Bis morgen",
                    "See you tomorrow",
                    "오늘은 여기까지 해요. 내일 봐요.",
                    "Für heute reicht es. Bis morgen.",
                    "That's enough for today. See you tomorrow.",
                )
            ],
        ),
        cluster(
            "rel_a1_0036",
            "vocab_a1_0031",
            vocab,
            related=[
                neighbor(
                    "오늘",
                    "heute",
                    "today",
                    "Der Tag nach gestern.",
                    "The day after yesterday.",
                    "vocab_a1_0029",
                ),
                neighbor(
                    "그제",
                    "vorgestern",
                    "the day before yesterday",
                    "Noch ein Tag vor 어제.",
                    "One more day before 어제.",
                ),
            ],
            expressions=[
                expression(
                    "어제 뭐 했어요?",
                    "Was hast du gestern gemacht?",
                    "What did you do yesterday?",
                    "어제 뭐 했어요? 집에서 쉬었어요?",
                    "Was hast du gestern gemacht? Hast du dich zu Hause ausgeruht?",
                    "What did you do yesterday? Did you rest at home?",
                )
            ],
        ),
        cluster(
            "rel_a1_0037",
            "vocab_a1_0086",
            vocab,
            antonyms=[
                neighbor(
                    "천천히",
                    "langsam",
                    "slowly",
                    "Das Gegenteil von schnell.",
                    "The opposite of quickly.",
                    "vocab_a1_0203",
                )
            ],
            related=[
                neighbor(
                    "빠르다",
                    "schnell sein",
                    "to be fast",
                    "Die Eigenschaft hinter 빨리.",
                    "The quality behind 빨리.",
                    "vocab_a2_0070",
                )
            ],
            expressions=[
                expression(
                    "빨리 오세요",
                    "Komm schnell",
                    "Come quickly",
                    "버스가 와요. 빨리 오세요!",
                    "Der Bus kommt. Komm schnell!",
                    "The bus is coming. Come quickly!",
                )
            ],
        ),
        cluster(
            "rel_a1_0038",
            "vocab_a1_0203",
            vocab,
            antonyms=[
                neighbor(
                    "빨리",
                    "schnell",
                    "quickly",
                    "Das Gegenteil von langsam.",
                    "The opposite of slowly.",
                    "vocab_a1_0086",
                )
            ],
            related=[
                neighbor(
                    "느리다",
                    "langsam sein",
                    "to be slow",
                    "Die Eigenschaft hinter 천천히.",
                    "The quality behind 천천히.",
                    "vocab_a2_0071",
                )
            ],
            expressions=[
                expression(
                    "천천히 걸어요",
                    "Ich gehe langsam",
                    "I walk slowly",
                    "비가 와서 천천히 걸어요.",
                    "Es regnet, deshalb gehe ich langsam.",
                    "It's raining, so I walk slowly.",
                )
            ],
        ),
        cluster(
            "rel_a1_0039",
            "vocab_a1_0084",
            vocab,
            antonyms=[
                neighbor(
                    "가끔",
                    "manchmal",
                    "sometimes",
                    "Selten statt immer.",
                    "Sometimes instead of always.",
                    "vocab_a1_0085",
                )
            ],
            related=[
                neighbor(
                    "자주",
                    "oft",
                    "often",
                    "Zwischen immer und manchmal.",
                    "Between always and sometimes.",
                    "vocab_a1_0206",
                )
            ],
            expressions=[
                expression(
                    "항상 고마워요",
                    "Ich bin dir immer dankbar",
                    "I'm always grateful to you",
                    "항상 도와줘서 고마워요.",
                    "Danke, dass du immer hilfst.",
                    "Thank you for always helping.",
                )
            ],
        ),
        cluster(
            "rel_a1_0040",
            "vocab_a1_0019",
            vocab,
            related=[
                neighbor(
                    "학교",
                    "Schule",
                    "school",
                    "Der andere Alltagsort neben dem Zuhause.",
                    "The other everyday place besides home.",
                    "vocab_a1_0020",
                ),
                neighbor(
                    "가족",
                    "Familie",
                    "family",
                    "Menschen, die durch Verwandtschaft oder Partnerschaft verbunden sind; sie müssen nicht zusammenwohnen.",
                    "People connected by kinship or partnership; they do not have to live together.",
                    "vocab_a1_0018",
                ),
            ],
            expressions=[
                expression(
                    "집에 있다",
                    "zu Hause sein",
                    "to be at home",
                    "오늘은 약속이 없어서 집에 있어요.",
                    "Heute habe ich keinen Termin, deshalb bin ich zu Hause.",
                    "I have no plans today, so I'm at home.",
                )
            ],
        ),
        cluster(
            "rel_a1_0041",
            "vocab_a1_0022",
            vocab,
            synonyms=[
                neighbor(
                    "식사",
                    "Mahlzeit",
                    "a meal",
                    "식사 bezeichnet eine Mahlzeit oder das Essen als Tätigkeit und klingt oft förmlicher. 밥 kann auch gekochten Reis bezeichnen.",
                    "식사 refers to a meal or the act of eating and often sounds more formal. 밥 can also mean cooked rice.",
                )
            ],
            related=[
                neighbor(
                    "먹다",
                    "essen",
                    "to eat",
                    "Die Handlung zu 밥.",
                    "The action for 밥.",
                    "vocab_a1_0089",
                )
            ],
            expressions=[
                expression(
                    "밥 먹으러 가요",
                    "Lass uns essen gehen",
                    "Let's go eat",
                    "배고프면 밥 먹으러 가요.",
                    "Wenn du Hunger hast, gehen wir essen.",
                    "If you're hungry, let's go eat.",
                )
            ],
        ),
        cluster(
            "rel_a1_0042",
            "vocab_a1_0013",
            vocab,
            related=[
                neighbor(
                    "선생님",
                    "Lehrer/in",
                    "teacher",
                    "Die Person, die den Schüler unterrichtet.",
                    "The person who teaches the student.",
                    "vocab_a1_0014",
                ),
                neighbor(
                    "학교",
                    "Schule",
                    "school",
                    "Der Ort des Schülers.",
                    "The student's place.",
                    "vocab_a1_0020",
                ),
            ],
            expressions=[
                expression(
                    "학생이에요",
                    "Ich bin Schüler/in oder Student/in",
                    "I'm a student",
                    "안녕하세요. 저는 학생이에요. 한국어를 배워요.",
                    "Guten Tag. Ich bin Schüler/in oder Student/in und lerne Koreanisch.",
                    "Hello. I'm a student. I'm learning Korean.",
                )
            ],
        ),
        cluster(
            "rel_a2_0001",
            "vocab_a2_0063",
            vocab,
            antonyms=[
                neighbor(
                    "슬프다",
                    "traurig sein",
                    "to be sad",
                    "Das Gefühlgegenteil von glücklich.",
                    "The feeling opposite of happy.",
                    "vocab_a2_0064",
                )
            ],
            related=[
                neighbor(
                    "웃다",
                    "lachen / lächeln",
                    "to laugh / to smile",
                    "Was oft mit Glück zusammenkommt.",
                    "What often comes with happiness.",
                )
            ],
            expressions=[
                expression(
                    "오늘 정말 행복해요",
                    "Heute bin ich wirklich glücklich",
                    "I'm really happy today",
                    "친구를 오랜만에 만나서 오늘 정말 행복해요.",
                    "Heute bin ich wirklich glücklich, weil ich nach langer Zeit jemanden aus meinem Freundeskreis wiedergesehen habe.",
                    "I'm really happy today because I saw a friend for the first time in a long while.",
                )
            ],
        ),
        cluster(
            "rel_a2_0002",
            "vocab_a2_0064",
            vocab,
            antonyms=[
                neighbor(
                    "행복하다",
                    "glücklich sein",
                    "to be happy",
                    "Das Gefühlgegenteil von traurig.",
                    "The feeling opposite of sad.",
                    "vocab_a2_0063",
                )
            ],
            related=[
                neighbor(
                    "울다",
                    "weinen",
                    "to cry",
                    "Was Trauer oft sichtbar macht.",
                    "What sadness often makes visible.",
                )
            ],
            expressions=[
                expression(
                    "슬픈 이야기",
                    "eine traurige Geschichte",
                    "a sad story",
                    "그 영화는 슬픈 이야기라서 중간에 울었어요.",
                    "Der Film ist eine traurige Geschichte, deshalb habe ich zwischendurch geweint.",
                    "The film is a sad story, so I cried in the middle.",
                )
            ],
        ),
        cluster(
            "rel_a2_0003",
            "vocab_a2_0061",
            vocab,
            antonyms=[
                neighbor(
                    "한가하다",
                    "frei / nicht beschäftigt sein",
                    "to be free / not busy",
                    "Zeit haben. Das Gegenteil von voller Termine.",
                    "Having time. The opposite of a full calendar.",
                )
            ],
            related=[
                neighbor(
                    "일하다",
                    "arbeiten",
                    "to work",
                    "Ein häufiger Grund, beschäftigt zu sein.",
                    "A common reason to be busy.",
                    "vocab_a1_0114",
                )
            ],
            expressions=[
                expression(
                    "요즘 너무 바빠요",
                    "Ich bin zurzeit sehr beschäftigt",
                    "I'm very busy these days",
                    "시험이 있어서 요즘 너무 바빠요.",
                    "Ich habe Prüfungen, deshalb bin ich zurzeit sehr beschäftigt.",
                    "I have exams, so I'm very busy these days.",
                )
            ],
        ),
        cluster(
            "rel_a2_0004",
            "vocab_a2_0048",
            vocab,
            antonyms=[
                neighbor(
                    "가르치다",
                    "lehren / unterrichten",
                    "to teach",
                    "Die Gegenrichtung: jemand gibt Wissen, jemand nimmt es auf.",
                    "The opposite direction: someone gives knowledge, someone takes it in.",
                    "vocab_a2_0049",
                )
            ],
            related=[
                neighbor(
                    "수업",
                    "Unterricht",
                    "class or lesson",
                    "In einer 수업 kann man eine Sprache lernen.",
                    "A class is one setting in which people learn a language.",
                    "vocab_a1_0436",
                )
            ],
            expressions=[
                expression(
                    "한국어를 배우고 있어요",
                    "Ich lerne gerade Koreanisch",
                    "I'm learning Korean",
                    "작년부터 한국어를 배우고 있어요.",
                    "Seit letztem Jahr lerne ich Koreanisch.",
                    "I've been learning Korean since last year.",
                )
            ],
        ),
        cluster(
            "rel_a2_0005",
            "vocab_a2_0084",
            vocab,
            antonyms=[
                neighbor(
                    "같이",
                    "zusammen",
                    "together",
                    "Nicht allein, sondern mit jemandem.",
                    "Not alone, but with someone.",
                    "vocab_a2_0085",
                )
            ],
            related=[
                neighbor(
                    "외롭다",
                    "einsam sein",
                    "to be lonely",
                    "Das Gefühl, dass Nähe oder Gesellschaft fehlt. Man kann sich auch unter anderen Menschen einsam fühlen.",
                    "The feeling of lacking closeness or companionship. You can also feel lonely among other people.",
                    "vocab_a2_0079",
                )
            ],
            expressions=[
                expression(
                    "혼자 살아요",
                    "Ich wohne allein",
                    "I live alone",
                    "지금은 서울에서 혼자 살아요.",
                    "Im Moment wohne ich allein in Seoul.",
                    "I live alone in Seoul right now.",
                )
            ],
        ),
        cluster(
            "rel_a2_0006",
            "vocab_a2_0085",
            vocab,
            antonyms=[
                neighbor(
                    "혼자",
                    "allein",
                    "alone",
                    "Ohne die andere Person.",
                    "Without the other person.",
                    "vocab_a2_0084",
                )
            ],
            related=[
                neighbor(
                    "동행",
                    "gemeinsamer Weg",
                    "traveling together",
                    "Zwei Menschen sind gemeinsam unterwegs.",
                    "Two people are making a journey together.",
                )
            ],
            expressions=[
                expression(
                    "같이 갈래요?",
                    "Willst du mitkommen?",
                    "Want to go together?",
                    "커피 마시러 같이 갈래요?",
                    "Möchtest du mit mir einen Kaffee trinken gehen?",
                    "Want to go get coffee together?",
                )
            ],
        ),
        cluster(
            "rel_a2_0007",
            "vocab_a2_0062",
            vocab,
            synonyms=[
                neighbor(
                    "지치다",
                    "erschöpft sein",
                    "to be worn out",
                    "Nach großer Anstrengung. 피곤하다 kann eine leichtere Müdigkeit bezeichnen.",
                    "Used after exertion. 피곤하다 can describe milder tiredness.",
                )
            ],
            related=[
                neighbor(
                    "쉬다",
                    "sich ausruhen",
                    "to rest",
                    "Was man bei Müdigkeit braucht.",
                    "What you need when you're tired.",
                    "vocab_a2_0045",
                ),
                neighbor(
                    "졸리다",
                    "schläfrig sein",
                    "to be sleepy",
                    "Betont das Bedürfnis zu schlafen. 피곤하다 bezeichnet körperliche oder geistige Müdigkeit, auch ohne Schläfrigkeit.",
                    "Emphasizes wanting to sleep. 피곤하다 describes physical or mental tiredness, which need not include sleepiness.",
                )
            ],
            expressions=[
                expression(
                    "오늘 너무 피곤해요",
                    "Ich bin heute sehr müde",
                    "I'm very tired today",
                    "일을 많이 해서 오늘 너무 피곤해요.",
                    "Ich habe viel gearbeitet, deshalb bin ich heute sehr müde.",
                    "I worked a lot, so I'm very tired today.",
                )
            ],
        ),
        cluster(
            "rel_a2_0008",
            "vocab_a2_0069",
            vocab,
            antonyms=[
                neighbor(
                    "건강하다",
                    "gesund sein",
                    "to be healthy",
                    "Der Körperzustand gegenüber Krankheit oder Schmerz.",
                    "The body state opposite illness or pain.",
                    "vocab_a2_0068",
                )
            ],
            related=[
                neighbor(
                    "병원",
                    "Krankenhaus / Arztpraxis",
                    "hospital / clinic",
                    "Wohin man bei 아프다 oft geht.",
                    "Where people often go when they 아프다.",
                )
            ],
            expressions=[
                expression(
                    "머리가 아파요",
                    "Ich habe Kopfschmerzen",
                    "I have a headache",
                    "잠을 못 자서 머리가 아파요.",
                    "Ich habe schlecht geschlafen, deshalb tut der Kopf weh.",
                    "I didn't sleep well, so I have a headache.",
                )
            ],
        ),
        cluster(
            "rel_b1_0001",
            "vocab_b1_0039",
            vocab,
            synonyms=[
                neighbor(
                    "이루다",
                    "erreichen / verwirklichen",
                    "to achieve / to realize",
                    "성공하다 betont das Gelingen. 이루다 betont, dass ein Ziel wirklich wird.",
                    "성공하다 stresses succeeding. 이루다 stresses making a goal real.",
                    "vocab_b2_0182",
                )
            ],
            antonyms=[
                neighbor(
                    "실패하다",
                    "scheitern",
                    "to fail",
                    "Das klare Gegenstück: der Versuch geht nicht auf.",
                    "The clear opposite: the attempt does not work out.",
                    "vocab_b1_0038",
                )
            ],
            related=[
                neighbor(
                    "노력하다",
                    "sich anstrengen",
                    "to make an effort",
                    "Was man vor dem Erfolg oft tun muss.",
                    "What you often have to do before success.",
                    "vocab_b1_0035",
                )
            ],
            expressions=[
                expression(
                    "성공을 거두다",
                    "Erfolg haben",
                    "to achieve success",
                    "이번 프로젝트에서 성공을 거뒀어요.",
                    "Bei diesem Projekt hatte ich Erfolg.",
                    "I achieved success with this project.",
                )
            ],
        ),
        cluster(
            "rel_b1_0002",
            "vocab_b1_0046",
            vocab,
            synonyms=[
                neighbor(
                    "난해하다",
                    "schwer verständlich sein",
                    "to be hard to follow",
                    "Schwer zu verstehen, etwa ein Text oder Gedankengang. 복잡하다 beschreibt viele verknüpfte Teile und kann auch eine unübersichtliche Lage bezeichnen.",
                    "Hard to understand, for example a text or line of reasoning. 복잡하다 describes many interconnected parts and can also describe a confusing situation.",
                )
            ],
            antonyms=[
                neighbor(
                    "단순하다",
                    "einfach / schlicht sein",
                    "to be simple",
                    "Wenig Teile, wenig Umwege.",
                    "Few parts, few detours.",
                    "vocab_b1_0047",
                )
            ],
            related=[
                neighbor(
                    "문제",
                    "Problem / Aufgabe",
                    "problem / question",
                    "Was oft kompliziert wirkt, wenn zu viele Teile zusammenkommen.",
                    "What often feels complicated when too many parts meet.",
                    "vocab_b1_0008",
                )
            ],
            expressions=[
                expression(
                    "너무 복잡해요",
                    "Das ist zu kompliziert",
                    "That's too complicated",
                    "이 설명은 너무 복잡해요. 다시 말해 주세요.",
                    "Diese Erklärung ist zu kompliziert. Sag es bitte noch einmal.",
                    "This explanation is too complicated. Please say it again.",
                )
            ],
        ),
        cluster(
            "rel_b1_0003",
            "vocab_b1_0096",
            vocab,
            synonyms=[
                neighbor(
                    "능동적이다",
                    "aktiv / initiativ sein",
                    "to be proactive",
                    "Betont selbstständiges Handeln, statt nur auf Anweisungen zu reagieren. 적극적이다 betont entschlossenes oder engagiertes Mitwirken.",
                    "Emphasizes acting on your own initiative rather than only responding to instructions. 적극적이다 emphasizes determined or engaged participation.",
                )
            ],
            antonyms=[
                neighbor(
                    "소극적이다",
                    "zurückhaltend sein",
                    "to be reserved / passive",
                    "Man hält sich zurück, statt den ersten Schritt zu tun.",
                    "You hold back instead of taking the first step.",
                    "vocab_b1_0097",
                )
            ],
            related=[
                neighbor(
                    "참여하다",
                    "teilnehmen",
                    "to participate",
                    "Wohin aktive Haltung oft führt: man macht mit.",
                    "Where an active stance often leads: you take part.",
                    "vocab_b1_0036",
                )
            ],
            expressions=[
                expression(
                    "적극적으로 나서다",
                    "sich engagiert einbringen",
                    "to take an active part",
                    "회의에서 적극적으로 나섰어요.",
                    "In der Besprechung habe ich mich engagiert eingebracht.",
                    "I took an active part in the meeting.",
                )
            ],
        ),
        cluster(
            "rel_b1_0004",
            "vocab_b1_0234",
            vocab,
            synonyms=[
                neighbor(
                    "환하다",
                    "hell / leuchtend sein",
                    "to be bright / well-lit",
                    "Oft Licht und offene Räume. 밝다 kann auch eine Stimmung sein.",
                    "Often light and open rooms. 밝다 can also be a mood.",
                )
            ],
            antonyms=[
                neighbor(
                    "어둡다",
                    "dunkel sein",
                    "to be dark",
                    "Wenig Licht. Auch eine schwere Stimmung.",
                    "Little light. Also a heavy mood.",
                    "vocab_b1_0235",
                )
            ],
            related=[
                neighbor(
                    "형광등",
                    "Leuchtstofflampe",
                    "fluorescent light",
                    "Eine alltägliche Lichtquelle, die einen Raum hell macht.",
                    "An everyday light that makes a room bright.",
                    "vocab_b2_0138",
                )
            ],
            expressions=[
                expression(
                    "방이 밝아요",
                    "Das Zimmer ist hell",
                    "The room is bright",
                    "커튼을 여니 방이 밝아요.",
                    "Seit ich den Vorhang geöffnet habe, ist das Zimmer hell.",
                    "Now that I've opened the curtain, the room is bright.",
                )
            ],
        ),
        cluster(
            "rel_b1_0005",
            "vocab_b1_0044",
            vocab,
            synonyms=[
                neighbor(
                    "소중하다",
                    "wertvoll / wichtig sein",
                    "to be precious / valued",
                    "소중하다 drückt aus, dass jemand oder etwas einem viel bedeutet. 중요하다 kann auch die sachliche Bedeutung meinen.",
                    "소중하다 describes someone or something you treasure. 중요하다 can also refer to practical importance.",
                )
            ],
            antonyms=[
                neighbor(
                    "사소하다",
                    "unwichtig / geringfügig sein",
                    "to be minor / trivial",
                    "Klein genug, dass man es oft weglässt.",
                    "Small enough that people often skip it.",
                )
            ],
            related=[
                neighbor(
                    "의미",
                    "Bedeutung / Sinn",
                    "meaning",
                    "Warum etwas wichtig wirkt.",
                    "Why something feels important.",
                    "vocab_b1_0083",
                )
            ],
            expressions=[
                expression(
                    "중요한 일",
                    "eine wichtige Sache",
                    "an important matter",
                    "오늘은 중요한 일이 있어요.",
                    "Heute steht etwas Wichtiges an.",
                    "I have something important to do today.",
                )
            ],
        ),
        cluster(
            "rel_b1_0006",
            "vocab_b1_0076",
            vocab,
            synonyms=[
                neighbor(
                    "찬성하다",
                    "dafür sein",
                    "to be in favor",
                    "Oft bei einer Abstimmung. 동의하다 kann auch nur zustimmen.",
                    "Often in a vote. 동의하다 can also just mean agreeing.",
                )
            ],
            antonyms=[
                neighbor(
                    "반대하다",
                    "dagegen sein",
                    "to oppose",
                    "Man stellt sich gegen den Vorschlag.",
                    "You stand against the proposal.",
                )
            ],
            related=[
                neighbor(
                    "의견",
                    "Meinung",
                    "opinion",
                    "Das, dem man zustimmt oder widerspricht.",
                    "What you agree with or push against.",
                    "vocab_b1_0023",
                )
            ],
            expressions=[
                expression(
                    "의견에 동의하다",
                    "einer Meinung zustimmen",
                    "to agree with an opinion",
                    "그 의견에 동의해요.",
                    "Dieser Meinung stimme ich zu.",
                    "I agree with that opinion.",
                )
            ],
        ),
        cluster(
            "rel_b1_0007",
            "vocab_b1_0173",
            vocab,
            synonyms=[
                neighbor(
                    "통과하다",
                    "durchkommen / bestehen",
                    "to pass / to get through",
                    "Ein Filter, eine Prüfung, eine Kontrolle. 합격하다 ist oft die Prüfung selbst.",
                    "A filter, a test, a check. 합격하다 is often the exam itself.",
                )
            ],
            antonyms=[
                neighbor(
                    "떨어지다",
                    "durchfallen",
                    "to fail (an exam)",
                    "Die Prüfung ist nicht geschafft.",
                    "The exam is not passed.",
                )
            ],
            related=[
                neighbor(
                    "시험",
                    "Prüfung / Test",
                    "exam / test",
                    "Der Ort, an dem 합격하다 zählt.",
                    "The place where 합격하다 counts.",
                    "vocab_a2_0020",
                )
            ],
            expressions=[
                expression(
                    "시험에 합격하다",
                    "eine Prüfung bestehen",
                    "to pass an exam",
                    "한국어 시험에 합격했어요.",
                    "Ich habe die Koreanischprüfung bestanden.",
                    "I passed the Korean exam.",
                )
            ],
        ),
        cluster(
            "rel_b1_0008",
            "vocab_b1_0095",
            vocab,
            synonyms=[
                neighbor(
                    "성실하다",
                    "gewissenhaft sein",
                    "to be conscientious",
                    "성실하다 betont Gewissenhaftigkeit und Zuverlässigkeit. 부지런하다 hebt hervor, dass jemand fleißig und ausdauernd arbeitet.",
                    "성실하다 emphasizes being conscientious and reliable. 부지런하다 emphasizes sustained, diligent effort.",
                )
            ],
            antonyms=[
                neighbor(
                    "게으르다",
                    "faul sein",
                    "to be lazy",
                    "Man schiebt auf oder bleibt liegen.",
                    "You put things off or stay put.",
                    "vocab_b1_0094",
                )
            ],
            related=[
                neighbor(
                    "습관",
                    "Gewohnheit",
                    "habit",
                    "Regelmäßige Gewohnheiten können helfen, Tätigkeiten konsequent auszuführen.",
                    "Regular habits can help you carry out activities consistently.",
                    "vocab_b1_0016",
                )
            ],
            expressions=[
                expression(
                    "부지런히 살다",
                    "ein arbeitsames Leben führen",
                    "to lead a hard-working life",
                    "할머니는 평생 부지런히 사셨어요.",
                    "Meine Großmutter war ihr Leben lang fleißig.",
                    "My grandmother was hard-working throughout her life.",
                )
            ],
        ),
        cluster(
            "rel_b2_0001",
            "vocab_b2_0029",
            vocab,
            synonyms=[
                neighbor(
                    "관념적이다",
                    "begrifflich / ideell sein",
                    "to be conceptual",
                    "관념적이다 betont die Ausrichtung an Ideen und Vorstellungen. 추상적이다 beschreibt etwas ohne konkrete Einzelheiten.",
                    "관념적이다 emphasizes a focus on ideas or concepts. 추상적이다 describes something without concrete details.",
                )
            ],
            antonyms=[
                neighbor(
                    "구체적이다",
                    "konkret sein",
                    "to be concrete",
                    "Nennt bestimmte Einzelheiten oder Beispiele; muss nicht etwas körperlich Greifbares sein.",
                    "Gives specific details or examples; it need not refer to something physically tangible.",
                    "vocab_b2_0030",
                )
            ],
            related=[
                neighbor(
                    "의미",
                    "Bedeutung",
                    "meaning",
                    "Was bei abstrakten Wörtern oft erst erklärt werden muss.",
                    "What abstract words often still need explained.",
                    "vocab_b1_0083",
                )
            ],
            expressions=[
                expression(
                    "추상적인 개념",
                    "ein abstrakter Begriff",
                    "an abstract concept",
                    "추상적인 개념을 예로 설명했어요.",
                    "Ich habe einen abstrakten Begriff mit einem Beispiel erklärt.",
                    "I explained an abstract concept with an example.",
                )
            ],
        ),
        cluster(
            "rel_b2_0002",
            "vocab_b2_0070",
            vocab,
            synonyms=[
                neighbor(
                    "분명하다",
                    "klar / offensichtlich sein",
                    "to be plain / obvious",
                    "Man sieht es sofort. 명확하다 klingt etwas förmlicher.",
                    "You see it at once. 명확하다 sounds a bit more formal.",
                )
            ],
            antonyms=[
                neighbor(
                    "모호하다",
                    "vage / unklar sein",
                    "to be vague / unclear",
                    "Die Grenze bleibt weich. Man weiß nicht genau, was gemeint ist.",
                    "The edge stays soft. You are not sure what is meant.",
                    "vocab_b2_0071",
                )
            ],
            related=[
                neighbor(
                    "의미",
                    "Bedeutung",
                    "meaning",
                    "Was klar oder vage bleiben kann.",
                    "What can stay clear or vague.",
                    "vocab_b1_0083",
                )
            ],
            expressions=[
                expression(
                    "명확하게 설명하다",
                    "klar erklären",
                    "to explain clearly",
                    "조건을 명확하게 설명해 주세요.",
                    "Erklär die Bedingung bitte klar.",
                    "Please explain the condition clearly.",
                )
            ],
        ),
        cluster(
            "rel_b2_0003",
            "vocab_b2_0158",
            vocab,
            synonyms=[
                neighbor(
                    "무사하다",
                    "unversehrt / in Sicherheit sein",
                    "to be unharmed / safe",
                    "Nichts ist passiert. 안전하다 beschreibt oft den Zustand eines Orts.",
                    "Nothing happened. 안전하다 often describes the state of a place.",
                )
            ],
            antonyms=[
                neighbor(
                    "위험하다",
                    "gefährlich sein",
                    "to be dangerous",
                    "Beschreibt eine Situation mit einem Risiko.",
                    "Describes a situation involving risk.",
                )
            ],
            related=[
                neighbor(
                    "사고",
                    "Unfall",
                    "accident",
                    "Ein unerwünschtes Ereignis, etwa ein Verkehrsunfall. Sicherheitsmaßnahmen können das Risiko verringern.",
                    "An unwanted event, such as a traffic accident. Safety measures can reduce the risk.",
                    "vocab_b2_0164",
                ),
                neighbor(
                    "위험",
                    "Gefahr",
                    "danger",
                    "Das Nomen für eine Gefahr.",
                    "The noun for a danger.",
                    "vocab_b2_0157",
                )
            ],
            expressions=[
                expression(
                    "안전한 길로 가다",
                    "einen sicheren Weg nehmen",
                    "to take a safe route",
                    "밤에는 안전한 길로 가세요.",
                    "Nimm nachts einen sicheren Weg.",
                    "Take a safe route at night.",
                )
            ],
        ),
        cluster(
            "rel_b2_0004",
            "vocab_b2_0102",
            vocab,
            synonyms=[
                neighbor(
                    "막다",
                    "untersagen / blockieren",
                    "to block / to stop",
                    "Alltagssprache. 금지하다 steht oft auf Schildern.",
                    "Everyday speech. 금지하다 often sits on signs.",
                )
            ],
            antonyms=[
                neighbor(
                    "허용하다",
                    "erlauben",
                    "to allow",
                    "Man gibt die Erlaubnis, die 금지하다 nimmt.",
                    "You give the permission that 금지하다 takes away.",
                )
            ],
            related=[
                neighbor(
                    "출입",
                    "Zutritt",
                    "entry",
                    "Was Schilder oft verbieten oder erlauben.",
                    "What signs often forbid or allow.",
                    "vocab_b2_0103",
                )
            ],
            expressions=[
                expression(
                    "출입을 금지하다",
                    "den Zutritt verbieten",
                    "to prohibit entry",
                    "공사 중이라 출입을 금지해요.",
                    "Wegen der Baustelle ist der Zutritt verboten.",
                    "Entry is prohibited because of construction.",
                )
            ],
        ),
        cluster(
            "rel_b2_0005",
            "vocab_b2_0069",
            vocab,
            synonyms=[
                neighbor(
                    "알맞다",
                    "passend sein",
                    "to be fitting",
                    "Etwas wärmer und alltäglicher als 적절하다.",
                    "A bit warmer and more everyday than 적절하다.",
                )
            ],
            antonyms=[
                neighbor(
                    "부적절하다",
                    "unangemessen sein",
                    "to be inappropriate",
                    "Falscher Ton, falscher Ort, falscher Moment.",
                    "Wrong tone, wrong place, wrong moment.",
                )
            ],
            related=[
                neighbor(
                    "상황",
                    "Situation",
                    "situation",
                    "Ob etwas passt, hängt oft hiervon ab.",
                    "Whether something fits often depends on this.",
                    "vocab_b1_0019",
                )
            ],
            expressions=[
                expression(
                    "적절하게 말하다",
                    "angemessen sprechen",
                    "to speak appropriately",
                    "그 자리에서는 적절하게 말해야 해요.",
                    "An dem Ort muss man angemessen sprechen.",
                    "In that setting you have to speak appropriately.",
                )
            ],
        ),
        cluster(
            "rel_b2_0006",
            "vocab_b2_0136",
            vocab,
            synonyms=[
                neighbor(
                    "메마르다",
                    "ausgetrocknet sein",
                    "to be parched",
                    "Stärker und bildlicher. 건조하다 ist der Alltags- und Wetterwortschatz.",
                    "Stronger and more pictorial. 건조하다 is the everyday and weather word.",
                )
            ],
            antonyms=[
                neighbor(
                    "습하다",
                    "feucht sein",
                    "to be humid / damp",
                    "Luft oder Stoff hält Wasser.",
                    "Air or cloth holds water.",
                )
            ],
            related=[
                neighbor(
                    "습도",
                    "Luftfeuchtigkeit",
                    "humidity",
                    "Die Zahl hinter trocken oder feucht.",
                    "The number behind dry or damp.",
                    "vocab_b2_0134",
                )
            ],
            expressions=[
                expression(
                    "공기가 건조해요",
                    "Die Luft ist trocken",
                    "The air is dry",
                    "겨울에는 공기가 건조해요.",
                    "Im Winter ist die Luft trocken.",
                    "In winter the air is dry.",
                )
            ],
        ),
        cluster(
            "rel_b2_0007",
            "vocab_b2_0206",
            vocab,
            synonyms=[
                neighbor(
                    "끊다",
                    "kündigen / abbrechen",
                    "to cut off / to cancel",
                    "Alltag: Handy, Abo, Gespräch. 해지하다 ist der Vertragston.",
                    "Everyday: phone, subscription, a talk. 해지하다 is contract tone.",
                )
            ],
            antonyms=[
                neighbor(
                    "갱신하다",
                    "erneuern",
                    "to renew",
                    "Man verlängert, statt zu beenden.",
                    "You extend instead of ending.",
                    "vocab_b2_0207",
                )
            ],
            related=[
                neighbor(
                    "계약",
                    "Vertrag",
                    "contract",
                    "Eine Vereinbarung mit festgelegten Rechten und Pflichten; nicht zwingend ein Papierdokument.",
                    "An agreement setting out rights and obligations; not necessarily a paper document.",
                    "vocab_b2_0034",
                )
            ],
            expressions=[
                expression(
                    "계약을 해지하다",
                    "einen Vertrag kündigen",
                    "to terminate a contract",
                    "이번 달에 계약을 해지할 거예요.",
                    "Diesen Monat kündige ich den Vertrag.",
                    "I will terminate the contract this month.",
                )
            ],
        ),
        cluster(
            "rel_b2_0008",
            "vocab_b2_0413",
            vocab,
            synonyms=[
                neighbor(
                    "침착하다",
                    "ruhig / gefasst sein",
                    "to be composed",
                    "Man bleibt klar. 태연하다 kann auch heißen: man zeigt nichts.",
                    "You stay clear. 태연하다 can also mean you show nothing.",
                )
            ],
            antonyms=[
                neighbor(
                    "심란하다",
                    "aufgewühlt sein",
                    "to be unsettled",
                    "Innen ist Unruhe, auch wenn man still sitzt.",
                    "There is unrest inside, even if you sit still.",
                    "vocab_b2_0412",
                )
            ],
            related=[
                neighbor(
                    "평정심",
                    "innere Ruhe",
                    "composure",
                    "Wer ruhig bleibt, bewahrt 평정심.",
                    "Someone who stays calm keeps their composure.",
                )
            ],
            expressions=[
                expression(
                    "태연한 척하다",
                    "so tun, als sei nichts",
                    "to pretend to be unfazed",
                    "걱정돼도 태연한 척했어요.",
                    "Obwohl ich besorgt war, tat ich, als sei nichts.",
                    "Even though I was worried, I pretended to be unfazed.",
                )
            ],
        ),
    ]


RELATED_QUIZ_EXCLUSIONS = {
    "rel_a1_0006": ["오빠", "누나", "언니"],
    "rel_a1_0007": ["가족", "오빠", "누나", "언니"],
    "rel_a1_0008": ["가족"],
    "rel_a1_0011": ["사이즈"],
    "rel_a1_0013": ["할인"],
    "rel_a1_0014": ["돈"],
    "rel_a1_0015": ["밥"],
    "rel_a1_0018": ["문제", "시험"],
    "rel_a1_0019": ["문제"],
    "rel_a1_0021": ["시간"],
    "rel_a1_0023": ["도착하다"],
    "rel_a1_0026": ["돈", "시간"],
    "rel_a1_0030": ["공부하다", "이해하다"],
    "rel_a1_0031": ["돈", "문자"],
    "rel_a1_0032": ["선물", "돈"],
    "rel_a1_0033": ["소리"],
    "rel_a1_0034": ["모레", "그제"],
    "rel_a1_0035": ["어제"],
    "rel_a1_0036": ["내일", "모레"],
    "rel_a1_0042": ["공부하다", "시험"],
    "rel_a2_0002": ["외롭다"],
    "rel_a2_0003": ["시간"],
    "rel_a2_0004": ["학교", "선생님", "이해하다"],
    "rel_a2_0007": ["일하다"],
    "rel_a2_0008": ["쉬다"],
    "rel_b1_0001": ["시험", "공부하다"],
    "rel_b1_0002": ["상황"],
    "rel_b1_0003": ["노력하다"],
    "rel_b1_0007": ["공부하다", "노력하다"],
    "rel_b1_0008": ["노력하다", "일하다"],
}


def enrich(clusters: list[dict[str, object]]) -> list[dict[str, object]]:
    """Fill empty synonym lists with honest near-synonyms.

    Antonyms stay empty for greetings, kinship, meals, and time nouns.
    """
    extra: dict[str, dict[str, list[dict[str, str]]]] = {
        "rel_a1_0005": {
            "synonyms": [
                neighbor(
                    "예",
                    "ja (förmlich)",
                    "yes (formal)",
                    "In der Schule und vor Älteren. 네 ist der Alltagsstandard.",
                    "At school and with older people. 네 is the everyday standard.",
                )
            ]
        },
        "rel_a1_0008": {
            "synonyms": [
                neighbor(
                    "형님",
                    "älterer Bruder (ehrerbietig)",
                    "older brother (honorific)",
                    "Ein Mann kann seinen älteren Bruder respektvoll 형님 nennen. Die Anrede kann auch in einer vertrauten Beziehung Respekt ausdrücken.",
                    "A man may address his older brother respectfully as 형님. It can express respect within a close relationship.",
                )
            ]
        },
        "rel_a1_0009": {
            "synonyms": [
                neighbor(
                    "벗",
                    "Freund (schriftsprachlich)",
                    "friend (literary)",
                    "In Texten und Reden. Im Café bleibt 친구 natürlicher.",
                    "In writing and speeches. In a café, 친구 stays more natural.",
                )
            ]
        },
        "rel_a1_0013": {
            "synonyms": [
                neighbor(
                    "값이 나가다",
                    "einen hohen Preis haben / viel wert sein",
                    "to fetch a high price / to be worth a lot",
                    "Betont einen beachtlichen Preis oder Wert. Anders als 비싸다 kann es auch den Wert eines Gegenstands loben.",
                    "Emphasizes a substantial price or value. Unlike 비싸다, it can also express appreciation of an item’s value.",
                )
            ]
        },
        "rel_a1_0015": {
            "synonyms": [
                neighbor(
                    "맛나다",
                    "lecker sein",
                    "to taste good",
                    "Etwas lockerer. 맛있다 bleibt die neutrale Form.",
                    "A bit looser. 맛있다 stays the neutral form.",
                )
            ]
        },
        "rel_a1_0016": {
            "synonyms": [
                neighbor(
                    "고요하다",
                    "still / ruhig sein",
                    "to be still / calm",
                    "고요하다 beschreibt eine stille, ruhige Atmosphäre. Mit 조용히 해 주세요 bittet man jemanden, leise zu sein.",
                    "고요하다 describes a still, peaceful atmosphere. 조용히 해 주세요 asks someone to be quiet.",
                )
            ]
        },
        "rel_a1_0017": {
            "synonyms": [
                neighbor(
                    "떠들썩하다",
                    "laut und unruhig sein",
                    "to be noisy and bustling",
                    "Viele Stimmen auf einmal. 시끄럽다 kann schon ein Lautsprecher sein.",
                    "Many voices at once. 시끄럽다 can already be one speaker.",
                )
            ]
        },
        "rel_a1_0018": {
            "synonyms": [
                neighbor(
                    "힘들다",
                    "anstrengend sein",
                    "to be hard / tiring",
                    "Betont Anstrengung oder Belastung, körperlich wie seelisch. 어렵다 bezeichnet eine Schwierigkeit, etwa beim Verstehen oder Ausführen einer Aufgabe.",
                    "Emphasizes physical or emotional effort or strain. 어렵다 describes difficulty, for example in understanding or carrying out a task.",
                )
            ]
        },
        "rel_a1_0020": {
            "synonyms": [
                neighbor(
                    "길쭉하다",
                    "länglich sein",
                    "to be elongated",
                    "Die Form ist gestreckt. 길다 misst einfach die Länge.",
                    "The shape is stretched. 길다 just measures length.",
                )
            ]
        },
        "rel_a1_0021": {
            "synonyms": [
                neighbor(
                    "짤막하다",
                    "recht kurz sein",
                    "to be fairly short",
                    "Betont, dass etwas ziemlich kurz ist, etwa eine Nachricht oder ein Text. 짧다 ist die allgemeinere Grundform.",
                    "Emphasizes that something is fairly short, such as a message or text. 짧다 is the more general form.",
                )
            ]
        },
        "rel_a1_0022": {
            "synonyms": [
                neighbor(
                    "이동하다",
                    "sich bewegen / wechseln",
                    "to move / to transfer",
                    "Bezeichnet das Wechseln von einem Ort zu einem anderen, auch bei Fahrzeugen oder Gegenständen. Förmlicher als 가다.",
                    "Means moving from one place to another, including vehicles or objects. More formal than 가다.",
                )
            ]
        },
        "rel_a1_0023": {
            "synonyms": [
                neighbor(
                    "찾아오다",
                    "vorbeikommen",
                    "to come by / to visit",
                    "찾아오다 kann einen gezielten Besuch bezeichnen. 오다 beschreibt allgemeiner eine Bewegung zum Sprecher oder zum genannten Ort.",
                    "찾아오다 can describe coming to visit someone. 오다 more generally describes movement toward the speaker or a place of reference.",
                )
            ]
        },
        "rel_a1_0024": {
            "synonyms": [
                neighbor(
                    "드시다",
                    "essen (ehrerbietig)",
                    "to eat (honorific)",
                    "Mit 드시다 zeigt man der Person, die isst, Respekt. Für das eigene Essen verwendet man gewöhnlich 먹다.",
                    "Use 드시다 to show respect for the person who eats. When speaking about your own eating, normally use 먹다.",
                    "vocab_b2_0202",
                )
            ]
        },
        "rel_a1_0025": {
            "synonyms": [
                neighbor(
                    "존재하다",
                    "existieren",
                    "to exist",
                    "존재하다 betont, dass etwas existiert. 있다 kann auch angeben, wo etwas ist oder was jemand hat.",
                    "존재하다 emphasizes that something exists. 있다 can also say where something is or what someone has.",
                )
            ]
        },
        "rel_a1_0026": {
            "synonyms": [
                neighbor(
                    "결여되다",
                    "fehlen / mangeln",
                    "to be lacking",
                    "Etwas Nötiges ist nicht da. 없다 ist der Alltagssatz.",
                    "Something needed is not there. 없다 is the everyday sentence.",
                )
            ]
        },
        "rel_a1_0027": {
            "synonyms": [
                neighbor(
                    "아끼다",
                    "schätzen / liebhaben",
                    "to cherish / to care about",
                    "Hier: jemanden oder etwas wertschätzen und sorgsam behandeln. Kein allgemeiner Ersatz für 좋아하다 bei Essen oder Hobbys.",
                    "Here: valuing and taking care of someone or something. Not a general substitute for 좋아하다 when talking about food or hobbies.",
                )
            ]
        },
        "rel_a1_0028": {
            "synonyms": [
                neighbor(
                    "미워하다",
                    "nicht leiden können",
                    "to dislike / to resent",
                    "Stärker und persönlicher als 싫어하다.",
                    "Stronger and more personal than 싫어하다.",
                )
            ]
        },
        "rel_a1_0029": {
            "synonyms": [
                neighbor(
                    "이해하다",
                    "verstehen",
                    "to understand",
                    "이해하다 betont das Verstehen einer Bedeutung oder eines Zusammenhangs. 알다 kann sich auch auf eine bekannte Tatsache beziehen.",
                    "이해하다 emphasizes understanding a meaning or connection. 알다 can also refer to knowing a fact.",
                    "vocab_a2_0047",
                )
            ]
        },
        "rel_a1_0030": {
            "synonyms": [
                neighbor(
                    "알지 못하다",
                    "nicht wissen",
                    "to not know",
                    "Dieselbe Lücke, nur als verneintes 알다.",
                    "The same gap, just as negated 알다.",
                )
            ]
        },
        "rel_a1_0031": {
            "synonyms": [
                neighbor(
                    "드리다",
                    "geben (demütig)",
                    "to give (humble)",
                    "Bescheidene Form von 주다, die der empfangenden Person Respekt zeigt. Zu vertrauten Freunden ist meist 주다 passend.",
                    "A humble form of 주다 that shows respect for the recipient. 주다 usually suits close friends.",
                    "vocab_b2_0198",
                )
            ]
        },
        "rel_a1_0032": {
            "synonyms": [
                neighbor(
                    "얻다",
                    "bekommen / erlangen",
                    "to obtain / to get",
                    "Betont, dass man etwas erlangt, etwa Wissen oder eine Gelegenheit. 받다 betont das Empfangen, auch von Nachrichten oder Hilfe.",
                    "Emphasizes obtaining something, such as knowledge or an opportunity. 받다 emphasizes receiving, including messages or help.",
                )
            ]
        },
        "rel_a1_0034": {
            "synonyms": [
                neighbor(
                    "금일",
                    "heute (schriftlich)",
                    "today (written)",
                    "Aushang und Behörde. Im Gespräch bleibt 오늘.",
                    "Notices and offices. In speech, keep 오늘.",
                )
            ]
        },
        "rel_a1_0035": {
            "synonyms": [
                neighbor(
                    "명일",
                    "morgen (schriftlich)",
                    "tomorrow (written)",
                    "Formeller Kalender. Im Chat bleibt 내일.",
                    "A more formal calendar. In chat, keep 내일.",
                )
            ]
        },
        "rel_a1_0036": {
            "synonyms": [
                neighbor(
                    "작일",
                    "gestern (schriftlich)",
                    "yesterday (written)",
                    "Selten und förmlich. Im Gespräch bleibt 어제.",
                    "Rare and formal. In speech, keep 어제.",
                )
            ]
        },
        "rel_a1_0037": {
            "synonyms": [
                neighbor(
                    "빠르게",
                    "schnell",
                    "quickly",
                    "Die Adverbform zu 빠르다. 빨리 ist kürzer und gesprochener.",
                    "The adverb form of 빠르다. 빨리 is shorter and more spoken.",
                )
            ]
        },
        "rel_a1_0038": {
            "synonyms": [
                neighbor(
                    "느리게",
                    "langsam",
                    "slowly",
                    "Tempo. 천천히 bittet oft um Vorsicht, nicht nur um Zeit.",
                    "Pace. 천천히 often asks for care, not only time.",
                )
            ]
        },
        "rel_a1_0039": {
            "synonyms": [
                neighbor(
                    "언제나",
                    "immer / jederzeit",
                    "always / at any time",
                    "Sehr nah. 항상 klingt ein wenig fester und regelmäßiger.",
                    "Very close. 항상 sounds a bit more fixed and regular.",
                )
            ]
        },
        "rel_a1_0040": {
            "synonyms": [
                neighbor(
                    "댁",
                    "Haus (ehrerbietig)",
                    "house (honorific)",
                    "Respektvolle Bezeichnung für das Zuhause einer anderen Person, nicht nur bei älteren Menschen. Für das eigene Zuhause meist 집.",
                    "A respectful word for another person’s home, not limited to older people. Usually use 집 for your own home.",
                    "vocab_b2_0197",
                )
            ]
        },
        "rel_a1_0042": {
            "synonyms": [
                neighbor(
                    "학습자",
                    "Lernende / Lernender",
                    "learner",
                    "학습자 sind Menschen, die etwas lernen. 학생 bezeichnet meist jemanden, der eine Schule oder Hochschule besucht.",
                    "A 학습자 is someone who is learning. 학생 usually refers to someone enrolled in a school or university.",
                )
            ]
        },
        "rel_a2_0001": {
            "synonyms": [
                neighbor(
                    "즐겁다",
                    "fröhlich / angenehm sein",
                    "to be glad / enjoyable",
                    "Betont Freude an einem Erlebnis oder einer Tätigkeit. 행복하다 bezeichnet Glück oder Zufriedenheit; beides kann kurz oder länger anhalten.",
                    "Emphasizes enjoyment of an experience or activity. 행복하다 describes happiness or contentment; either feeling can be brief or lasting.",
                )
            ]
        },
        "rel_a2_0002": {
            "synonyms": [
                neighbor(
                    "우울하다",
                    "niedergeschlagen sein",
                    "to be down / gloomy",
                    "Beschreibt eine gedrückte Stimmung; 슬프다 betont Traurigkeit. Im Alltag ist 우울하다 für sich genommen keine medizinische Diagnose.",
                    "Describes a low mood, while 슬프다 emphasizes sadness. In everyday speech, 우울하다 by itself is not a medical diagnosis.",
                )
            ]
        },
        "rel_a2_0003": {
            "synonyms": [
                neighbor(
                    "정신없다",
                    "den Kopf nicht frei haben",
                    "to be swamped",
                    "정신없다 betont, dass gerade so viel passiert, dass die Konzentration schwerfällt. Auch ein gut organisierter Tag kann 바쁘다 sein.",
                    "정신없다 suggests that so much is happening that it is hard to concentrate. An orderly day can also be 바쁘다.",
                )
            ]
        },
        "rel_a2_0004": {
            "synonyms": [
                neighbor(
                    "공부하다",
                    "lernen / studieren",
                    "to study",
                    "Betont die Beschäftigung mit einem Lernstoff. 배우다 betont den Erwerb von Wissen oder Fähigkeiten, auch über längere Zeit.",
                    "Emphasizes studying a subject. 배우다 emphasizes acquiring knowledge or skills, including over a longer period.",
                    "vocab_a2_0039",
                )
            ]
        },
        "rel_a2_0005": {
            "synonyms": [
                neighbor(
                    "홀로",
                    "allein / für sich",
                    "alone / by oneself",
                    "Etwas schriftlicher. 혼자 ist der Alltagsatz.",
                    "A bit more written. 혼자 is the everyday sentence.",
                )
            ]
        },
        "rel_a2_0006": {
            "synonyms": [
                neighbor(
                    "함께",
                    "gemeinsam",
                    "together",
                    "Etwas förmlicher als 같이, aber dieselbe Richtung.",
                    "A bit more formal than 같이, but the same direction.",
                )
            ]
        },
        "rel_a2_0007": {
            "antonyms": [
                neighbor(
                    "개운하다",
                    "ausgeschlafen / frisch sein",
                    "to feel refreshed",
                    "Der Körper ist wieder klar. Das Gegenstück zu 피곤하다.",
                    "The body is clear again. The counterpart to 피곤하다.",
                )
            ]
        },
        "rel_a2_0008": {
            "synonyms": [
                neighbor(
                    "고통스럽다",
                    "schmerzhaft sein",
                    "to be painful",
                    "Betont starkes körperliches oder seelisches Leiden. Auch 아프다 kann je nach Kontext körperlichen oder seelischen Schmerz beschreiben.",
                    "Emphasizes intense physical or emotional suffering. 아프다 can also describe physical or emotional pain, depending on context.",
                )
            ]
        },
    }
    for cluster in clusters:
        if exclusions := RELATED_QUIZ_EXCLUSIONS.get(str(cluster["id"])):
            cluster["relatedQuizExclusions"] = exclusions
        patch = extra.get(str(cluster["id"]))
        if patch is None:
            continue
        for key, items in patch.items():
            current = cluster.get(key)
            if isinstance(current, list) and current:
                continue
            cluster[key] = items
    return apply_reviewed_context(clusters, include_new_seeds=True)


def validate_clusters(clusters: list[dict[str, object]]) -> None:
    if not clusters:
        raise ValueError("clusters must not be empty; restore the curated file from Git")
    def require_strings(record, fields):
        if not isinstance(record, dict) or any(
            not isinstance(record.get(field), str) or not record[field].strip()
            for field in fields
        ):
            raise ValueError(f"cluster content requires nonempty string fields: {fields}")

    for record in clusters:
        require_strings(record, ("id", "sourceKo", "sourceVocabId", "sourceDe", "sourceEn", "level"))
        if record["level"] not in ("A1", "A2", "B1", "B2", "C1", "C2"):
            raise ValueError(f"invalid cluster level: {record['id']}")
        for field in ("synonyms", "antonyms", "related", "expressions"):
            if not isinstance(record.get(field), list):
                raise ValueError(f"{record['id']}: {field} must be an array")
            for item in record[field]:
                require_strings(item, ("ko", "de", "en"))
                optional = (("exampleKo", "exampleDe", "exampleEn") if field == "expressions"
                            else ("nuanceDe", "nuanceEn", "vocabId", "quizSenseDe", "quizSenseEn"))
                if any(key in item and not isinstance(item[key], str) for key in optional):
                    raise ValueError(f"{record['id']}: malformed {field} metadata")
                if "quizSenseDe" in item or "quizSenseEn" in item:
                    require_strings(item, ("quizSenseDe", "quizSenseEn"))
                if "quizDistractorsKo" in item:
                    options = item["quizDistractorsKo"]
                    if (
                        not isinstance(options, list) or len(options) < 3
                        or any(not isinstance(w, str) or not w or w != w.strip() for w in options)
                        or len(options) != len(set(options))
                        or item["ko"] in options or record["sourceKo"] in options
                    ):
                        raise ValueError(f"{record['id']}: invalid Korean quiz distractors")
    for field, label in (("id", "cluster ids"), ("sourceKo", "source words")):
        values = [c[field] for c in clusters]
        if len(values) != len(set(values)):
            raise ValueError(f"duplicate {label}")


def build_payload(
    vocab: dict[str, dict[str, str]], existing: dict[str, object],
) -> dict[str, object]:
    """Keep curated records verbatim and append only new, nonconflicting seeds."""
    if not isinstance(existing, dict) or not isinstance(existing.get("clusters"), list):
        raise ValueError("existing payload must contain a clusters list")
    if type(existing.get("version")) is not int or existing["version"] != 1:
        raise ValueError("existing payload must have supported version 1")
    payload = deepcopy(existing)
    clusters = payload["clusters"]
    validate_clusters(clusters)
    seeds = enrich(build(vocab))
    validate_clusters(seeds)
    by_id = {c["id"]: c for c in clusters}
    for seed in seeds:
        current = by_id.get(seed["id"])
        if current is not None:
            if current != seed:
                raise ValueError(
                    f"seed/curated conflict for {seed['id']}; reconcile reviewed content first"
                )
        else:
            clusters.append(seed)
    validate_clusters(clusters)
    return payload


def reject_duplicate_keys(pairs: list[tuple[str, object]]) -> dict[str, object]:
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON key: {key}")
        result[key] = value
    return result


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="check without writing (default)")
    mode.add_argument("--write", action="store_true", help="append new seed records atomically")
    args = parser.parse_args(argv)
    temporary = None
    try:
        original = OUT.read_bytes()
        existing = json.loads(original, object_pairs_hook=reject_duplicate_keys)
        payload = build_payload(load_vocab(), existing)
        count = len(payload["clusters"])
        if payload == existing:
            print(f"checked {count} clusters; existing bytes unchanged")
            return 0
        if not args.write:
            print("new seed records pending; review before running --write", file=sys.stderr)
            return 1
        with tempfile.NamedTemporaryFile(
            mode="w", encoding="utf-8", newline="\n",
            dir=OUT.parent, prefix=f".{OUT.name}.", suffix=".tmp", delete=False,
        ) as handle:
            temporary = Path(handle.name)
            handle.write(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
        if OUT.read_bytes() != original:
            raise ValueError("existing content changed during generation; retry after review")
        temporary.replace(OUT)
        print(f"wrote {count} clusters to {OUT}; existing records preserved")
        return 0
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"word relations unchanged: {exc}", file=sys.stderr)
        return 1
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()


if __name__ == "__main__":
    raise SystemExit(main())
