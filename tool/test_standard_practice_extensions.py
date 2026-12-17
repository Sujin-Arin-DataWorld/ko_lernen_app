import csv
import unittest
from collections import Counter

from tool import build_course_practice_units as practice


def read_ledger(name):
    path = practice.LESSONS.parent / 'validation' / name
    with path.open(encoding='utf-8-sig', newline='') as stream:
        return {row['standard_id']: row for row in csv.DictReader(stream, delimiter='\t')}


class StandardPracticeExtensionsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.coverage = read_ledger('national_standard_coverage.tsv')
        cls.repair = read_ledger('national_standard_repair.tsv')
        cls.extensions = read_ledger('national_standard_extensions.tsv')
        cls.followup = read_ledger('national_standard_partial_followup.tsv')
        cls.source = practice.read_json(practice.LESSONS / 'goal_practice_standard_extensions.json')
        catalog = practice.read_json(practice.OUTPUT)
        cls.units = {unit['id']: unit for level in catalog['levels'] for unit in level['units']}
        cls.activities = {
            item['id']: item
            for level in catalog['levels']
            for owner in [*level['units'], level['gate']]
            for item in owner['items'] + owner.get('objectivePractice', [])
        }

    def test_formerly_partial_standards_link_to_the_published_activity(self):
        self.assertEqual(len(self.extensions), 21)
        expected = {item['id'] for tasks in self.source.values() for item in tasks}
        self.assertEqual(expected, {row['activity_id'] for row in self.extensions.values()})
        for sid, row in self.extensions.items():
            with self.subTest(standard=sid):
                uid, aid = row['unit_id'], row['activity_id']
                item = self.activities[aid]
                self.assertIn(item, self.units[uid]['objectivePractice'])
                self.assertIn(item, self.source[uid])
                self.assertEqual(item['skill'], {'L': 'listening', 'R': 'reading', 'S': 'speaking'}[sid[0]])
                original = self.repair[sid]
                self.assertIn(aid, original['activity_id'].split())
                self.assertEqual(original['current_practice_ko'], row['current_practice_ko'])
                self.assertEqual(original['remaining_condition_ko'], row['remaining_condition_ko'])

                current = self.coverage[sid]
                followup = self.followup.get(sid, {})
                self.assertEqual(current['model_editorial_ko'],
                                 followup.get('final_coverage_ko', row['current_practice_ko']))
                self.assertEqual(current['remaining_condition_ko'],
                                 followup.get('remaining_condition_ko', row['remaining_condition_ko']))
                current_ids = current['activity_ids'].split()
                for activity_id in [aid, *followup.get('new_activity_ids', '').split()]:
                    self.assertIn(activity_id, current_ids)
                    self.assertIn(activity_id, self.activities)
                self.assertIn('일부', row['prior_13ac1acd_practice_ko'])
                self.assertTrue(row['additional_practice_ko'].strip())
                self.assertTrue(row['remaining_condition_ko'].strip())
                for field in ('prompt', 'feedback'):
                    self.assertTrue(all(item[field][lang].strip() for lang in ('ko', 'de', 'en')))
                if sid[0] in ('R', 'S'):
                    self.assertEqual(item['responseMode'], 'recorded')

    def test_listening_and_dialogue_reuse_complete_authoritative_turns(self):
        for row in self.extensions.values():
            item = self.activities[row['activity_id']]
            refs = row['reused_audio_activity_fields']
            if not refs:
                self.assertFalse(item.get('audio') or item.get('partnerAudio'))
                continue
            with self.subTest(item=item['id']):
                expected = []
                for ref in refs.split('+'):
                    source_id, _, field = ref.partition(':')
                    self.assertNotIn('.extension.', source_id)
                    expected.extend(self.activities[source_id][field or 'audio'])
                self.assertTrue(expected)
                self.assertEqual(item.get('audio', item.get('partnerAudio')), expected)
                if item.get('partnerAudio'):
                    self.assertEqual(len(expected), len(item['modelKo'].splitlines()))

    def test_evening_walk_balances_weather_item_and_onset(self):
        activity_id = self.extensions['L2-5']['activity_id']
        walk = next(item for item in self.source['L03.U06'] if item['id'] == activity_id)
        self.assertEqual(walk['answerIndex'], 0)
        answer = walk['choices'][walk['answerIndex']].split('. ')
        self.assertEqual(len(answer), 3)
        notes = [choice.split('. ') for choice in walk['choices']]
        self.assertEqual([len(note) for note in notes], [3, 3, 3, 3])
        for field in zip(*notes):
            self.assertEqual(sorted(Counter(field).values()), [2, 2])
        changed_details = {
            tuple(i for i, detail in enumerate(note) if detail != answer[i])
            for note in notes
        }
        self.assertEqual(changed_details, {(), (1, 2), (0, 2), (0, 1)})

    def test_support_handoff_options_share_the_same_status_structure(self):
        support = self.activities[self.extensions['L4-5']['activity_id']]
        for choice in support['choices']:
            attempt, unknown, follow_up = choice.split('. ')
            self.assertTrue(attempt.endswith('후에도 멈춘다'))
            self.assertTrue(unknown.endswith('여부는 모른다'))
            self.assertTrue(follow_up.endswith('확인한다.'))

    def test_shot_card_is_available_in_the_app_and_on_the_workbook_page(self):
        film = self.activities[self.extensions['L5-4']['activity_id']]
        path = practice.ROOT / film['sourceImage']
        self.assertEqual(path.read_bytes()[:8], b'\x89PNG\r\n\x1a\n')
        self.assertTrue(all(label in film['sourceKo'] for label in ('ㄱ', 'ㄴ', 'ㄷ')))
        self.assertEqual(len(film['audio']), 2)
        book = practice.LESSONS / 'workbooks' / 'L09.md'
        text = book.read_text(encoding='utf-8')
        image_line = next(line for line in text.splitlines() if 'glass_door_shots.png' in line)
        self.assertEqual((book.parent / image_line.split('](')[1][:-1]).resolve(), path.resolve())
        self.assertIn(film['prompt']['ko'], text)


if __name__ == '__main__':
    unittest.main()
