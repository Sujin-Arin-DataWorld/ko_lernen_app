import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_hanok_ruin_assets as gate
from prepare_public_hanok_bundle import is_private


class HanokRuinAssetsTest(unittest.TestCase):
    def test_folder_matches_the_reviewed_manifest(self):
        manifest, errors = gate.scan(gate.ROOT)
        self.assertEqual(errors, [])
        saved = json.loads((gate.ROOT / gate.MANIFEST).read_text(encoding='utf-8'))
        self.assertEqual(saved, manifest)

    def test_ruin_scenes_stay_out_of_the_public_bundle(self):
        self.assertTrue(is_private(f'{gate.FOLDER}/s16.webp'))
        self.assertTrue(is_private(f'base/assets/flutter_assets/{gate.FOLDER}/m0.webp'))


if __name__ == '__main__':
    unittest.main()
