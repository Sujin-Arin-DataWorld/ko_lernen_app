"""Release safety contracts for exact-build symbol publication in internal CI."""

from pathlib import Path
import unittest

import yaml


ROOT = Path(__file__).resolve().parent.parent
GATE = "vars.ANDROID_SYMBOL_EVIDENCE_GATE == 'true'"


class InternalSymbolWorkflowTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        workflow = yaml.safe_load((ROOT / '.github/workflows/ci.yml').read_text())
        cls.job = workflow['jobs']['release-internal']
        cls.steps = cls.job['steps']
        cls.by_name = {step['name']: step for step in cls.steps}

    def index(self, name):
        return self.steps.index(self.by_name[name])

    def test_manual_internal_release_requires_exact_main_ci(self):
        guard = self.job['if']
        self.assertIn("github.ref == 'refs/heads/main'", guard)
        self.assertIn("github.event_name == 'workflow_dispatch'", guard)
        self.assertIn("inputs.expected_sha == github.sha", guard)
        self.assertIn("needs.build.result == 'skipped'", guard)
        steps = self.job['steps']
        step = next(s for s in steps if s.get('name') == 'Verify the one-time internal release target')
        self.assertIn('event=push&status=success', step['run'])
        self.assertIn('head_sha=', step['run'])
        self.assertEqual(self.job['permissions']['actions'], 'read')

    def test_publication_keeps_internal_track_and_existing_release_gate(self):
        self.assertIn("vars.PLAY_INTERNAL_RELEASE_ENABLED == 'true'", self.job['if'])
        self.assertIn("needs.build.result == 'success'", self.job['if'])
        self.assertEqual(self.job['environment']['name'], 'google-play-internal')
        self.assertFalse(self.job['concurrency']['cancel-in-progress'])
        publish = self.by_name['Upload to Google Play Internal Testing']
        self.assertEqual(publish['with']['tracks'], 'internal')
        self.assertEqual(publish['with']['status'], 'completed')
        self.assertEqual(publish['with']['packageName'], 'com.sujinarin.ko_lernen_app')
        self.assertNotIn('if', publish)  # Default success(), never always().
        self.assertNotIn('continue-on-error', publish)

    def test_enabled_gate_cannot_skip_a_stage_or_ignore_failure(self):
        names = [
            'Read pinned release-toolchain versions',
            'Pin release-toolchain Java',
            'Download and verify bundletool',
            'Download and verify firebase-tools',
            'Download and verify Crashlytics buildtools',
            'Write release-evidence tools manifest',
            'Upload and verify Crashlytics symbol evidence',
            'Archive symbol evidence',
            'Preserve symbol evidence artifact',
        ]
        for name in names:
            with self.subTest(step=name):
                step = self.by_name[name]
                self.assertEqual(step['if'], GATE)
                self.assertNotIn('continue-on-error', step)
                self.assertLess(self.index(name), self.index('Upload to Google Play Internal Testing'))
                if 'run' in step:
                    self.assertIn('set -euo pipefail', step['run'])
        positions = [self.index(name) for name in names]
        self.assertEqual(positions, sorted(positions))

    def test_evidence_commands_match_the_reviewed_public_testing_lane(self):
        public = yaml.safe_load((ROOT / '.github/workflows/play_closed.yml').read_text())
        public_steps = [step for job in public['jobs'].values() for step in job.get('steps', [])]
        for name in ('Read pinned release-toolchain versions', 'Pin release-toolchain Java',
                     'Download and verify bundletool', 'Download and verify firebase-tools',
                     'Write release-evidence tools manifest', 'Download and verify Crashlytics buildtools',
                     'Upload and verify Crashlytics symbol evidence', 'Archive symbol evidence'):
            with self.subTest(step=name):
                reference = next(step for step in public_steps if step.get('name') == name)
                internal = dict(self.by_name[name])
                reference = dict(reference)
                if name in ('Read pinned release-toolchain versions', 'Download and verify bundletool'):
                    # Public size checks now require these pinned tools even
                    # when the separate Crashlytics publication gate is off.
                    self.assertEqual(internal.pop('if'), GATE)
                    self.assertNotIn('if', reference)
                self.assertEqual(internal, reference)

    def test_public_artwork_size_gate_runs_before_upload_and_cannot_be_ignored(self):
        public = yaml.safe_load((ROOT / '.github/workflows/play_closed.yml').read_text())
        steps = next(iter(public['jobs'].values()))['steps']
        names = [step.get('name') for step in steps]
        gate = steps[names.index('Verify artwork split and base download size before publishing')]
        self.assertLess(names.index(gate['name']), names.index('Upload to Google Play Public Testing'))
        self.assertNotIn('if', gate)
        self.assertNotIn('continue-on-error', gate)
        self.assertIn('set -euo pipefail', gate['run'])
        self.assertIn('verify_android_artwork_delivery.py', gate['run'])
        self.assertIn('--dimensions=ABI', gate['run'])
        self.assertIn('--apks "$measurement/size.apks"', gate['run'])
        self.assertIn('javac --release 17', gate['run'])
        self.assertLess(gate['run'].index('AndroidArtworkMarkerTest'),
                        gate['run'].index('verify_android_artwork_delivery.py'))
        self.assertIn('artwork_manifest=android/c_artwork/artwork_manifest.tsv', gate['run'])
        self.assertIn('"$aab" "$measurement/size.apks" "$artwork_manifest"', gate['run'])
        self.assertIn('--artwork-manifest "$artwork_manifest"', gate['run'])
        source = steps[names.index('Verify exact artwork manifest before building')]
        self.assertLess(names.index(source['name']), names.index('Build signed public-testing bundle'))
        self.assertNotIn('if', source)
        self.assertNotIn('continue-on-error', source)
        self.assertIn('set -euo pipefail', source['run'])
        self.assertIn('python3 tool/android_artwork_manifest.py --check', source['run'])

    def test_public_failed_marker_retains_exact_diagnostics_without_enabling_upload(self):
        public = yaml.safe_load((ROOT / '.github/workflows/play_closed.yml').read_text())
        steps = next(iter(public['jobs'].values()))['steps']
        by_name = {step.get('name'): step for step in steps}
        gate = by_name['Verify artwork split and base download size before publishing']['run']
        self.assertLess(gate.index('capture_android_artwork_diagnostics.py'),
                        gate.index('AndroidArtworkDownloadSize.java'))
        archive = by_name['Preserve AAB and Dart symbols']
        self.assertEqual(archive['if'], "always() && steps.release-meta.outcome == 'success'")
        paths = archive['with']['path'].splitlines()
        self.assertIn('build/app/outputs/bundle/release/artwork-diagnostics/**', paths)
        self.assertFalse(any(value in archive['with']['path'] for value in ('measurement', '.jks', '.apks', 'key.properties')))
        upload = by_name['Upload to Google Play Public Testing']
        self.assertNotIn('if', upload)
        self.assertNotIn('continue-on-error', upload)

    def test_diagnostic_inputs_survive_symbol_failure_without_credentials(self):
        inputs = self.by_name['Preserve AAB and Dart symbols']
        self.assertLess(self.index(inputs['name']), self.index('Upload and verify Crashlytics symbol evidence'))
        self.assertEqual(inputs['with']['if-no-files-found'], 'error')
        self.assertEqual(inputs['with']['path'].splitlines(), [
            'build/app/outputs/bundle/release/app-release.aab',
            'build/app/outputs/bundle/release/app-release.aab.sha256',
            'build/app/outputs/symbols/**',
        ])
        evidence = self.by_name['Preserve symbol evidence artifact']
        self.assertEqual(evidence['with']['retention-days'], 90)
        self.assertEqual(evidence['with']['if-no-files-found'], 'error')
        self.assertEqual(evidence['with']['path'], '${{ steps.archive-evidence.outputs.archive-dir }}')
        self.assertNotIn('Materialise Firebase credentials', self.by_name)
        for name in ('Upload and verify Crashlytics symbol evidence', 'Archive symbol evidence'):
            self.assertNotIn('GOOGLE_APPLICATION_CREDENTIALS', self.by_name[name]['env'])



if __name__ == '__main__':
    unittest.main()
