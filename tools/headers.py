"""Validate DS and GBA header hints. No table dereference or asset extraction."""
import struct


def crc16(data):
    result = 0xffff
    for b in data:
        result ^= b
        for _ in range(8):
            result = (result >> 1) ^ (0xa001 if result & 1 else 0)
    return result


def inspect_header(header, size, ds):
    if len(header) < 512 or size < 512:
        raise ValueError("short header")
    if ds:
        if crc16(header[:0x15e]) != struct.unpack_from("<H", header, 0x15e)[0]:
            raise ValueError("invalid DS header checksum")
        names, nbytes, offsets, obytes = struct.unpack_from("<4I", header, 0x40)
        for start, length in ((names,nbytes),(offsets,obytes)):
            if not length or start < 512 or start > size or length > size - start:
                raise ValueError("invalid DS table span")
        if obytes % 8 or not (names+nbytes <= offsets or offsets+obytes <= names):
            raise ValueError("invalid DS table layout")
        return {"format_hint":"DS with NitroFS tables", "allocation_records":obytes // 8}
    if header[0xb2] != 0x96 or (sum(header[0xa0:0xbe]) + 0x19) % 256:
        raise ValueError("invalid GBA fixed byte or checksum")
    return {"format_hint":"GBA cartridge, resource layout unknown"}
