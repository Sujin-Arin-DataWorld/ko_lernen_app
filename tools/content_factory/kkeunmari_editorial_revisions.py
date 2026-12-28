"""Preserve authored noun-sense copies without treating quarantine as invalidity."""
import copy
import csv
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LEDGER = ROOT / 'tools/content_factory/review/kkeunmari_editorial_revisions_20261002.json'


NOUN_GLOSSES = ROOT / 'tools/content_factory/review/kkeunmari_noun_glosses.tsv'

# Retain dictionary recognition and glosses when a learner chooses these terms.
# Random character turns lack the setting needed for historical titles,
# socially marked forms of address, and sensitive terms.
# The third group are rare or dated noun senses whose spoken form a learner
# hears as something else (a swear word, a verb form, a particle, an
# interjection or a number phrase), so a character never opens with them.
LEARNER_INITIATED = {
    '강간', '계집', '난쟁이', '살인', '살해', '섹스', '아가리', '암살', '염병',
    '인디언', '자살', '창녀',
    '각하', '니들', '당신', '동무', '마누라', '마님', '마마', '아씨', '애비', '여보',
    '자네', '전하', '폐하',
    '가야', '가이', '간의', '갈래', '공이', '굴지', '꼬부랑', '남아', '두개', '드림',
    '등에', '레지', '마담', '마실', '먹지', '변한', '본적', '살기', '성은', '시발',
    '아악', '아참', '양은', '어우', '오기', '오오', '용의', '위의', '이비', '인해',
    '일어', '작고', '적의', '전의', '죽기', '중인', '차로', '타기', '터무니', '파란',
    '하오', '한대',
}

# Subtitle frequency counts common grammatical fragments, not these rare
# standalone noun senses. Levels are editorial difficulty estimates.
NOUN_SENSE_LEVELS = {
    'B2': {'계집', '골치', '마누라', '발로', '성에', '시발', '악한', '이랑'},
    'C1': {'굴지', '두개', '성은', '아악', '양은', '양반', '위의', '전의', '중인', '하오'},
    'C2': {'가이', '간의', '변한', '아참', '어우', '오오', '이비', '죽기', '타기'},
}



def noun_glosses():
    with NOUN_GLOSSES.open(encoding='utf-8', newline='') as handle:
        glosses = {}
        for row in csv.DictReader(handle, delimiter='\t'):
            word = row['word']
            if word in glosses or not all(row.values()):
                raise ValueError(f'Incomplete or duplicate noun gloss: {word}')
            glosses[word] = {'german': row['german'], 'english': row['english']}
        return glosses


def apply_review(entries):
    if not LEDGER.exists():
        return entries
    reviews = json.loads(LEDGER.read_text(encoding='utf-8'))['entries']
    by_word = {r['word']: r for r in reviews}
    if len(by_word) != len(reviews):
        raise ValueError('Duplicate kkeunmari editorial word')
    glosses = noun_glosses()
    levels = {word: level for level, words in NOUN_SENSE_LEVELS.items() for word in words}
    result = []
    for entry in entries:
        row = copy.deepcopy(entry)
        review = by_word.get(row['word'])
        if review:
            if review['result'] == 'quarantined_wrong_or_unresolved_noun_sense':
                continue
            if review['result'] != 'reviewed_bilingual_copy':
                raise ValueError('Unknown kkeunmari editorial decision')
            if set(review['copy']) != {'german', 'english'}:
                raise ValueError('Copy review cannot change level or dictionary status')
            row.update(review['copy'])
        word = row['word']
        row.update(glosses.get(word, {}))
        if word in LEARNER_INITIATED:
            row['learnerInitiated'] = True
        if word in levels:
            row['level'] = levels[word]
        result.append(row)
    counts = Counter(row['word'][0] for row in result)
    for row in result:
        word = row['word']
        row.update(first=word[0], last=word[-1],
                   next_count=counts[word[-1]] - (word[0] == word[-1]))
        row['is_dead_end'] = row['next_count'] == 0
    return result
