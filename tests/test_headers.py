import struct
import unittest
from tools.headers import crc16, inspect_header


class HeaderTests(unittest.TestCase):
    def test_standard_crc_vector(self):
        self.assertEqual(crc16(b"123456789"), 0x4b37)

    def test_ds_synthetic_bounds(self):
        header = bytearray(512)
        for names, count, fat, length, ok in [
            (512, 16, 528, 8, True), (512, 16, 527, 8, False),
            (512, 16, 528, 7, False), (512, 16, 528, 16, False),
            (512, 16, 0xfffffff0, 32, False), (8, 16, 528, 8, False),
        ]:
            struct.pack_into("<4I", header, 0x40, names, count, fat, length)
            struct.pack_into("<H", header, 0x15e, crc16(header[:0x15e]))
            if ok:
                self.assertEqual(inspect_header(header, 536, True)["allocation_records"], 1)
            else:
                with self.assertRaises(ValueError):
                    inspect_header(header, 536, True)
        with self.assertRaisesRegex(ValueError,"checksum"):
            inspect_header(bytes(512), 1024, True)

    def test_gba_synthetic_complement(self):
        header = bytearray(512)
        header[0xb2] = 0x96
        header[0xbd] = (-sum(header[0xa0:0xbd])-0x19) & 255
        self.assertIn("GBA", inspect_header(header, 512, False)["format_hint"])
        header[0xbc] ^= 1
        with self.assertRaises(ValueError):
            inspect_header(header, 512, False)
        with self.assertRaises(ValueError):
            inspect_header(header[:48], 512, False)
