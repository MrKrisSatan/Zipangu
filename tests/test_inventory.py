import tempfile
import unittest
from pathlib import Path
from tools.inventory import identify

class InventoryTest(unittest.TestCase):
    def test_header_does_not_authorise_import(self):
        with tempfile.TemporaryDirectory() as folder:
            for ext, code, rev in [('nds', 12, 30), ('gba', 172, 188)]:
                path = Path(folder) / ('fixture.' + ext)
                mock = bytearray(512)
                mock[code:code + 4] = b'TSTE'
                mock[rev] = 9
                path.write_bytes(mock)
                info = identify(path)
                self.assertEqual(info['revision'], 9)
                self.assertFalse(info['import_verified'])
                self.assertIsNone(info['candidate'])
                self.assertEqual(path.read_bytes(), mock)
                path.write_bytes(b'short')
                self.assertEqual(identify(path)['evidence'], 'short header')

    def test_heartgold_registry_matches_native_reader(self):
        import json
        root = Path(__file__).resolve().parents[1]
        source = json.loads((root / "data/rom_sources.json").read_bytes())["sources"][0]
        reader = (root / "client/platform/heartgold.gd").read_text(encoding="utf-8")
        self.assertIn(source['sha256'],reader)
        self.assertIn(source['adapters'][0]['sha256'],reader)
        self.assertEqual(source['adapters'][0]['count'],101)
        self.assertEqual(source['adapters'][0]['id'],'hg-field-v1')
