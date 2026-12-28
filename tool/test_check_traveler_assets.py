from pathlib import Path
import json
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_traveler_assets as gate
from prepare_public_hanok_bundle import is_private


class TravelerAssetsTest(unittest.TestCase):
    def test_folder_matches_the_reviewed_manifest(self):
        manifest, errors = gate.scan(gate.ROOT)
        self.assertEqual(errors, [])
        saved = json.loads((gate.ROOT / gate.MANIFEST).read_text(encoding='utf-8'))
        self.assertEqual(saved, manifest)

    def test_travelers_stay_out_of_the_public_bundle(self):
        self.assertTrue(is_private(f'{gate.FOLDER}/figure-pine.webp'))


if __name__ == '__main__':
    unittest.main()
