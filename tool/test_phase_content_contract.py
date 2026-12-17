import copy
import json
import unittest
import tempfile
import shutil
from pathlib import Path

from tool.build_phase_tasks import build, validate_task, fingerprint
from tool import build_learning_phase_catalog as catalog

ROOT = Path(__file__).resolve().parents[1]


class PhaseContentContractTest(unittest.TestCase):
    def test_kp01_has_four_skills_and_twelve_exact_grammar_keys(self):
        bundle = build(ROOT)
        tasks = [t for t in bundle['tasks'] if t['phaseId'] == 'KP01']
        self.assertEqual(len(tasks), 33)
        self.assertEqual({t['skill'] for t in tasks}, {'reading', 'writing', 'listening', 'speaking'})
        self.assertEqual(len({k for t in tasks for k in t['requirementKeys']}), 12)
        self.assertEqual(bundle['publications']['KP01'], 'partial')

    def test_published_grammar_production_is_separate_from_recognition(self):
        bundle = build(ROOT)
        phases = json.loads((ROOT / 'tools/content_factory/cefr_matrix/phases.json').read_text(encoding='utf-8'))['phases']
        for phase in phases:
            tasks = [t for t in bundle['tasks'] if t['phaseId'] == phase['id'] and ':production:' in t['id']]
            self.assertEqual({k for t in tasks for k in t['requirementKeys']}, {g['grammarKey'] for g in phase['koreanGrammar']})
            for task in tasks:
                self.assertEqual(task['mode'], 'P')
                self.assertEqual(task['skill'], 'writing')
                for mode in ('practice', 'assessment'):
                    question = task[mode]['questions'][0]
                    self.assertEqual(question['kind'], 'boundedSentence')
                    self.assertTrue(question['required'])
                    self.assertNotIn(question['acceptedAnswers'][0], task[mode]['sourceKo'])
                for answer in task['assessment']['questions'][0]['acceptedAnswers']:
                    self.assertNotIn(answer, '\n'.join(task['examplesKo']))

    def test_c2_recasts_read_the_source_but_answer_in_modern_korean(self):
        bundle = build(ROOT)
        tasks = {task['id']: task for task in bundle['tasks']}
        marked = r'자네|자넨|거들랑|구려|구먼|구만|리오|련마는|네그려|읽으오|받으오|않소|않았소'
        for phase, count in [('KP29', 9), ('KP30', 13)]:
            for index in range(1, count + 1):
                task = tasks[f'{phase}:production:{index:02}']
                for mode in ('practice', 'assessment'):
                    with self.subTest(task=task['id'], mode=mode):
                        material = task[mode]
                        original = material['sourceKo'].split('“', 1)[1].split('”', 1)[0]
                        answers = material['questions'][0]['acceptedAnswers']
                        self.assertGreaterEqual(len(answers), 2)
                        self.assertNotIn(original, answers)
                        for answer in answers + task['examplesKo']:
                            self.assertNotRegex(answer, marked)
        ask = tasks['KP30:production:04']['practice']['questions'][0]
        self.assertIn('어떻게 생각하세요?', ask['acceptedAnswers'])
        self.assertNotIn('자네는 어떻게 생각하나?', ask['acceptedAnswers'])
        paths = json.loads((ROOT / 'assets/data/onboarding_journey_paths.json').read_text('utf-8'))
        examples = {entry['id']: entry['example']['ko'] for entry in paths['C2']}
        for phase in ('KP29', 'KP30'):
            self.assertIn(examples[phase], tasks[f'{phase}:production:01']['examplesKo'])

    def test_marked_source_forms_are_not_required_in_everyday_rewrites(self):
        bundle = build(ROOT)
        by_id = {task['id']: task for task in bundle['tasks']}
        source_forms = {
            'KP17:production:04': ('가져가게?', '보여 주게?'),
            'KP23:production:05': ('조용하데요.', '또렷하데요.'),
            'KP24:production:01': ('들어가거라.', '앉거라.'),
            'KP27:production:04': ('바쁘기로서니', '들기로서니'),
            'KP28:production:04': ('걱정을랑', '일정을랑'),
            'KP28:production:09': ('뭐라고 하던?', '많던?'),
        }
        for task_id, forms in source_forms.items():
            task = by_id[task_id]
            for mode, form in zip(('practice', 'assessment'), forms):
                with self.subTest(task=task_id, mode=mode):
                    material = task[mode]
                    self.assertIn(form, material['sourceKo'])
                    answers = material['questions'][0]['acceptedAnswers']
                    self.assertGreaterEqual(len(answers), 2)
                    for answer in answers + task['examplesKo']:
                        self.assertNotIn(form, answer)
        for mode in ('practice', 'assessment'):
            material = by_id['KP28:listening:01'][mode]['sourceKo']
            self.assertIn('그 일 하나로 실력까지 판단하려던 건 아니었어요.', material)
            self.assertNotIn('당신의 모든 능력', material)

    def test_published_phases_keep_required_grammar_and_four_skill_paths(self):
        bundle = build(ROOT)
        phases = json.loads((ROOT / 'tools/content_factory/cefr_matrix/phases.json').read_text(encoding='utf-8'))['phases']
        for phase in phases:
            tasks = [t for t in bundle['tasks'] if t['phaseId'] == phase['id']]
            self.assertEqual({t['skill'] for t in tasks}, {'reading', 'writing', 'listening', 'speaking'})
            self.assertEqual({k for t in tasks for k in t['requirementKeys']}, {g['grammarKey'] for g in phase['koreanGrammar']})
            self.assertEqual(bundle['publications'][phase['id']], 'partial')
            for t in tasks:
                if t['skill'] == 'speaking':
                    self.assertEqual(t['assessment']['questions'], [])

    def test_a1_critical_time_quantity_and_polarity_criteria_are_required(self):
        tasks = {t['id']: t for t in build(ROOT)['tasks']}
        expected = {
            'KP30:listening:01': {'relationship', 'acts', 'proposition', 'honorific', 'modern', 'condition', 'unknown'},
            'KP30:listening:02': {'structure', 'attention', 'genre', 'agreement'},
            'KP30:reading:01': {'distance', 'acts', 'written', 'limit'},
            'KP30:reading:02': {'scope', 'exception', 'current', 'responsibility', 'hearsay', 'genre'},
            'KP29:listening:01': {'self', 'rhetoric', 'quotation', 'forecast', 'declarative', 'reproach'},
            'KP29:listening:02': {'response', 'method', 'withholding', 'structure'},
            'KP29:reading:01': {'dictionary', 'function', 'modern', 'position', 'distribution'},
            'KP29:reading:02': {'criteria', 'counter', 'source', 'audience', 'limits'},
            'KP28:listening:01': {'command', 'source', 'conditional', 'question', 'challenge', 'irony', 'scope'},
            'KP28:reading:01': {'naming', 'evaluation', 'chain', 'witness', 'correction'},
            'KP28:reading:02': {'open', 'memory', 'minimal', 'topic', 'portrait'},
            'KP27:listening:01': {'resolve', 'acceptance', 'reasons', 'intention', 'obstacle', 'decision'},
            'KP27:listening:02': {'sequence', 'force', 'repair', 'limit'},
            'KP27:reading:01': {'shared', 'counter', 'strength', 'authority', 'condition', 'sense'},
            'KP26:listening:01': {'chronology', 'unknown', 'evaluation', 'habit', 'regret', 'voice'},
            'KP26:reading:01': {'order', 'completion', 'counterreading', 'neutral', 'symbol'},
            'KP26:reading:02': {'witness', 'quote', 'reporter', 'headline'},
            'KP25:listening:01': {'scope', 'necessary', 'sufficient', 'proviso', 'claim', 'change', 'actor'},
            'KP25:reading:01': {'definition', 'exception', 'boundary', 'right', 'summary', 'revision'},
            'KP25:reading:02': {'boundary', 'count', 'causation', 'nominal', 'norm'},
            'KP17:listening:01': {'report', 'witness', 'command', 'question', 'turn', 'agreement'},
            'KP18:listening:01': {'metric', 'cause', 'objection', 'scope', 'regret', 'certainty', 'followup'},
            'KP18:reading:01': {'sources', 'measure', 'last', 'scale', 'claim', 'condition', 'purpose'},
            'KP19:listening:01': {'claim', 'before', 'simultaneous', 'additional', 'state', 'transition', 'actor'},
            'KP19:reading:02': {'count', 'agency', 'nominal', 'unsupported', 'proposal'},
            'KP24:listening:01': {'support', 'sarcasm', 'suspicion', 'agreement', 'surface', 'register'},
            'KP24:listening:02': {'structure', 'narrator', 'repair'},
            'KP24:reading:01': {'ambiguity', 'pretence', 'perspective', 'alternative', 'translation', 'honorific', 'ending'},
            'KP23:listening:01': {'chain', 'act', 'independent', 'unknown', 'definition', 'clarify'},
            'KP23:listening:02': {'structure', 'reaction', 'correction'},
            'KP23:reading:01': {'headline', 'witness', 'source', 'reaction', 'recollection', 'intention', 'unknown'},
            'KP22:listening:01': {'resolve', 'date', 'forecast', 'warning', 'exception', 'boundary'},
            'KP22:reading:01': {'deleted', 'period', 'indicators', 'premise', 'exception', 'uncertainty', 'limit'},
            'KP21:listening:01': {'premise', 'revision', 'concession', 'scope', 'authority', 'boundary'},
            'KP21:listening:02': {'turn', 'addition', 'conclusion'},
            'KP21:reading:01': {'exception', 'right', 'scope', 'scale', 'essays', 'concession', 'authority'},
            'KP20:listening:01': {'observation', 'certainty', 'remainder', 'value', 'tendency', 'intent', 'counterevidence'},
            'KP20:reading:01': {'sample', 'cause', 'measure', 'frequency', 'axes', 'preserve', 'source'},
            'KP16:listening:01': {'counterfactual', 'condition', 'concession', 'fallback', 'disclosure', 'contact', 'decision'},
            'KP16:reading:01': {'necessary', 'conclusion', 'exception', 'counterpoint', 'comparison', 'authority'},
            'KP15:listening:01': {'neutral', 'evaluation', 'unexpected', 'overlap', 'near', 'ongoing', 'hypothesis'},
            'KP15:reading:01': {'shared', 'attribution', 'system', 'record', 'responsibility', 'proposal'},
            'KP14:listening:01': {'definition', 'role', 'means', 'denominator', 'relation', 'causal', 'request'},
            'KP14:reading:02': {'scope', 'exception', 'authority', 'means', 'responsibility'},
            'KP10:listening:01': {'plan', 'interrupted', 'source', 'cause', 'prepared'},
            'KP10:reading:01': {'fact', 'quote', 'interpretation', 'limit'},
            'KP02:listening:01': {'start', 'end', 'place', 'transport', 'class_start', 'class_end'},
            'KP02:listening:02': {'purpose', 'time', 'room'},
            'KP03:reading:01': {'quantity', 'total', 'budget'},
            'KP04:listening:01': {'fact', 'time', 'sequence'},
        }
        for tid, criterion_ids in expected.items():
            for mode in ('practice', 'assessment'):
                self.assertEqual({q['id'] for q in tasks[tid][mode]['questions'] if q['required']}, criterion_ids)

    def test_invalid_answer_and_empty_translation_rejected(self):
        task = build(ROOT)['tasks'][0]
        for mutate in (
            lambda t: t['assessment']['questions'][0].update(acceptedAnswers=['missing']),
            lambda t: t['title'].update(de=''),
            lambda t: t.update(minimumScore=True),
            lambda t: t.update(mode='P'),
        ):
            bad = copy.deepcopy(task)
            mutate(bad)
            with self.assertRaises(ValueError):
                validate_task(bad)

    def test_practice_and_assessment_are_independent(self):
        for task in build(ROOT)['tasks']:
            self.assertNotEqual(task['practice']['sourceKo'], task['assessment']['sourceKo'])
            self.assertNotIn(task['assessment']['sourceKo'], '\n'.join(task['examplesKo']), task['id'])

    def test_free_writing_has_no_automatic_key_and_remains_required(self):
        task = copy.deepcopy(next(t for t in build(ROOT)['tasks'] if t['skill'] == 'writing'))
        q = task['assessment']['questions'][0]
        q.update(kind='freeText', acceptedAnswers=[], options=[], required=True)
        q.pop('rejectedAnswers', None)
        validate_task(task)
        for mutation in ({'acceptedAnswers': ['rubric keyword']}, {'required': False}, {'rejectedAnswers': ['free wording']}):
            bad = copy.deepcopy(task)
            bad['assessment']['questions'][0].update(mutation)
            with self.assertRaises(ValueError):
                validate_task(bad)

    def test_assessment_in_study_examples_is_rejected(self):
        task = copy.deepcopy(build(ROOT)['tasks'][0])
        task['examplesKo'] = [task['assessment']['sourceKo']]
        with self.assertRaisesRegex(ValueError, 'Study examples reveal'):
            validate_task(task)

    def test_generated_output_is_fresh(self):
        self.assertEqual(json.loads((ROOT / 'assets/data/phase_tasks.json').read_text(encoding='utf-8')), build(ROOT))

    def test_changed_review_bad_level_and_prerequisite_graph_fail_closed(self):
        for fault in ('stale', 'missing-review', 'bad-level', 'missing-ref', 'cycle'):
            with self.subTest(fault=fault), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                folder = root / 'tools/content_factory/cefr_matrix'
                folder.mkdir(parents=True)
                shutil.copyfile(ROOT / 'tools/content_factory/cefr_matrix/phases.json', folder / 'phases.json')
                shutil.copytree(ROOT / 'tools/content_factory/cefr_matrix/phase_content', folder / 'phase_content')
                path = folder / 'phase_content/kp01.json'
                review_path = path.with_name('kp01_review.json')
                data = json.loads(path.read_text(encoding='utf-8'))
                review = json.loads(review_path.read_text(encoding='utf-8'))
                task = data['tasks'][0]
                if fault == 'stale':
                    task['title']['de'] += '!'
                elif fault == 'missing-review':
                    review['reviews'].pop()
                else:
                    if fault == 'bad-level':
                        task['level'] = 'C2'
                    else:
                        task['prerequisiteTaskIds'] = ['KP01:missing' if fault == 'missing-ref' else task['id']]
                    # Synthetic re-review is only in an isolated negative test fixture.
                    next(r for r in review['reviews'] if r['taskId'] == task['id'])['sha256'] = fingerprint(task)
                path.write_text(json.dumps(data,ensure_ascii=False),encoding='utf-8')
                review_path.write_text(json.dumps(review),encoding='utf-8')
                with self.assertRaises(ValueError):
                    build(root)


class PhaseStepsContractTests(unittest.TestCase):
    def _published(self):
        return json.loads((ROOT / 'assets/data/learning_phases.json').read_text(encoding='utf-8'))

    def test_kp01_steps_partition_phase_tasks_in_order(self):
        phases = {p['id']: p for p in self._published()['phases']}
        kp01 = phases['KP01']
        self.assertEqual([s['id'] for s in kp01['steps']], ['KP01.1', 'KP01.2', 'KP01.3', 'KP01.4'])
        flat = [t for s in kp01['steps'] for t in s['taskIds']]
        self.assertEqual(len(flat), len(set(flat)))
        self.assertEqual(set(flat), set(kp01['taskIds']))
        self.assertTrue(all(set(s['title']) == {'ko', 'de', 'en'} for s in kp01['steps']))
        self.assertTrue(all('steps' not in p for pid, p in phases.items() if pid != 'KP01'))
        self.assertIn('stepsSourceSha256', self._published())

    def test_invalid_steps_fail_closed(self):
        output = [{'id': 'KP01', 'taskIds': ['KP01:a', 'KP01:b']}]
        title = {'ko': 'a', 'de': 'a', 'en': 'a'}

        def source(*groups):
            return {'phases': [{'phaseId': 'KP01', 'steps': [
                {'id': f'KP01.{i}', 'title': title, 'tasks': g} for i, g in enumerate(groups, 1)]}]}

        catalog.apply_steps(output, source(['a'], ['b']))
        self.assertEqual(output[0]['steps'][1]['taskIds'], ['KP01:b'])
        for bad in (source(['a']), source(['a', 'b'], ['b']), source(['a', 'x'], ['b']), source(['a', 'b'], [])):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                catalog.apply_steps([{'id': 'KP01', 'taskIds': ['KP01:a', 'KP01:b']}], bad)

    def test_published_catalog_is_fresh_and_leaves_task_asset_alone(self):
        self.assertEqual(self._published(), catalog.build(ROOT))
