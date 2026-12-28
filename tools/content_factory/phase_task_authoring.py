"""Small authoring helpers. Writing source never grants publication approval."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / 'tools/content_factory/cefr_matrix/phase_content'
PHASES = {p['id']: p for p in json.loads((FOLDER.parent / 'phases.json').read_text(encoding='utf-8'))['phases']}


def loc(ko, en, de):
    return dict(ko=ko, en=en, de=de)


def choice(qid, prompt, options, explanation, *, required=True):
    return dict(id=qid, kind='choice', prompt=prompt, required=required,
                options=[dict(id=str(i), text=text) for i, text in enumerate(options)],
                acceptedAnswers=['0'], explanation=explanation)


def sentence(qid, prompt, accepted, rejected, explanation):
    return dict(id=qid, kind='boundedSentence', prompt=prompt, required=True,
                options=[], acceptedAnswers=accepted, rejectedAnswers=rejected,
                explanation=explanation)


def packet(text, questions, kind='text'):
    return dict(sourceKind=kind, sourceKo=text, questions=questions)


def free_text(qid, prompt, rubric):
    """A required writing response with review guidance, never an answer key."""
    return dict(id=qid, kind='freeText', prompt=prompt, required=True,
                options=[], acceptedAnswers=[], explanation=rubric)


def task(phase_id, suffix, skill, title, teaching, practice, assessment,
         *, keys=(), examples=(), minimum=1, prerequisites=()):
    tid = f'{phase_id}:{suffix}'
    result = dict(id=tid, phaseId=phase_id, level=PHASES[phase_id]['level'],
                  objectiveId=tid, requirementKeys=list(keys), skill=skill,
                  mode='P' if skill in ('writing', 'speaking') else 'R',
                  contentRevision=1, rubricVersion=1, title=title, teaching=teaching,
                  examplesKo=list(examples), minimumScore=minimum,
                  prerequisiteTaskIds=list(prerequisites),
                  practice=practice, assessment=assessment)
    # Stable, varied positions prevent a catalogue-wide first-answer shortcut.
    for mode in ('practice', 'assessment'):
        for question in result[mode]['questions']:
            if question['kind'] == 'choice':
                seed = f'{tid}/{mode}/{question["id"]}'
                question['options'].sort(key=lambda option: hashlib.sha256(
                    (seed + '/' + option['id']).encode()).hexdigest())
    return result


def grammar_task(phase_id, index, key, teaching, practice, assessment):
    grammar = next(g for g in PHASES[phase_id]['koreanGrammar'] if g['grammarKey'] == key)
    prompt = loc('문장에 맞는 뜻을 고르세요.', 'Choose the meaning that matches the text.',
                 'Wähle die Bedeutung, die zum Text passt.')
    def make(row):
        text, right, wrong = row
        return packet(text, [choice('meaning', prompt, [right, wrong], teaching)])
    result = task(phase_id, f'grammar:{index:02}', 'reading',
                loc(grammar['form'], grammar['form'], grammar['form']), teaching,
                make(practice), make(assessment), keys=[key],
                examples=[practice[0]])
    result['contentRevision'] = 2
    return result


def register_recasts(phase_id, rows, *, start_index=1, revision=3, source_label='작품 속 표현'):
    """Read the marked source, then write its meaning for a present-day audience."""
    tasks = []
    for index, (form, audience, practice, assessment) in enumerate(rows, start_index):
        title = loc(f'{form.split(":")[1]} · 오늘 쓰는 말로 바꾸기',
                    f'{form.split(":")[1]} · Rephrase in modern Korean',
                    f'{form.split(":")[1]} · In heutigem Koreanisch ausdrücken')
        teaching = loc(
            '원문의 뜻을 읽고, 지금 이 상황이라면 어떻게 말하거나 쓸지 생각해 보세요.',
            'Read the original and consider how you would express its meaning in this situation today.',
            'Lies den Ausgangssatz und überlege, wie du seinen Sinn heute in dieser Situation ausdrücken würdest.')

        def material(row):
            original, answers, wrong = row
            prompt = loc('원문의 뜻을 살려 바꿔 쓰세요.',
                         'Rephrase the original, keeping its meaning.',
                         'Formuliere den Ausgangstext um und erhalte seinen Sinn.')
            if phase_id in ('KP29', 'KP30'):
                prompt = loc('원문의 뜻을 살려 한 문장으로 바꿔 쓰세요.',
                             'Rephrase the original in one sentence, keeping its meaning.',
                             'Formuliere den Ausgangssatz in einem Satz um und erhalte seinen Sinn.')
            feedback = loc(f'이렇게 쓸 수 있어요. “{answers[0]}”',
                           f'One possible answer is “{answers[0]}”',
                           f'Eine mögliche Antwort lautet „{answers[0]}“')
            return packet(f'{source_label}: “{original}”\n{audience}', [
                sentence('sentence', prompt, list(answers), [wrong], feedback)], 'form')

        item = task(phase_id, f'production:{index:02}', 'writing', title, teaching,
                    material(practice), material(assessment), keys=[form], examples=[practice[1][0]])
        item['contentRevision'] = revision
        tasks.append(item)
    return tasks


def write_source(phase_id, tasks):
    """Leave an unsigned source for a separate KO/EN/DE/rubric review."""
    FOLDER.mkdir(parents=True, exist_ok=True)
    path = FOLDER / f'{phase_id.lower()}.json'
    path.write_text(json.dumps(dict(schemaVersion=1, phaseId=phase_id,
                                   status='partial', tasks=tasks),
                               ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return path
