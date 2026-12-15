"""Repack the web resources of the official Windows x64 CC Switch 4.0.55."""
import hashlib
import json
from pathlib import Path
import struct
import sys

import brotli

STOCK = "025a6bc70f339b21add150ae9176e3d9690cc397cdbd9908bc8ae90818f4e7aa"
# Contiguous Tauri resource records and their filenames + Brotli payloads.
START, END = 41540904, 43156872
TABLE, COUNT = 44792728, 36
ADDRESS_BASE = 0x140001A00
ENTRY = struct.Struct("<4Q")


def once(source, old, new):
    if source.count(old) != 1:
        raise ValueError(f"Unexpected resource layout: {old}")
    return source.replace(old, new)


def build(stock, vi):
    if hashlib.sha256(stock).hexdigest() != STOCK:
        raise ValueError("Requires the original Windows x64 4.0.55 executable")
    translations = json.dumps(vi, ensure_ascii=False, separators=(",", ":"))
    assets = bytearray()
    index = bytearray()
    cursor = START
    changed = []
    for i in range(COUNT):
        key, n, data, size = ENTRY.unpack_from(stock, TABLE + i * ENTRY.size)
        if key != ADDRESS_BASE + cursor or data != key + n:
            raise ValueError("Non-contiguous asset")
        name = stock[cursor:cursor+n]
        cursor += n
        payload = stock[cursor:cursor+size]
        cursor += size
        if name.endswith(b".js"):
            original = brotli.decompress(payload).decode()
            text = original
            if name == b"/assets/disableContextMenu-CSpMCtrH.js":
                suffix = 'locale:"tr-TR"}]'
                text = once(text, suffix, suffix[:-1] +
                            ',{id:"vi",labelKey:"Tiếng Việt",locale:"vi-VN"}]')
            if name == b"/assets/index-rj9TctGp.js":
                text = once(text, 'f={de:()=>',
                            'f={vi:async()=>({default:' + translations + '}),de:()=>')
            if text != original:
                changed.append(name)
            packed = brotli.compress(text.encode(), quality=11)
            if text != original or len(packed) < size:
                payload = packed
            if brotli.decompress(payload).decode() != text:
                raise ValueError(name)
        addr = ADDRESS_BASE + START + len(assets)
        index.extend(ENTRY.pack(addr, n, addr + n, len(payload)))
        assets.extend(name)
        assets.extend(payload)
    if len(changed) != 2 or cursor != END or len(assets) > END - START:
        raise ValueError("Invalid resource block")
    return assets.ljust(END - START, b"\0") + index


if __name__ == "__main__":
    source = Path(sys.argv[1]).read_bytes()
    vi = json.loads(Path(__file__).with_name("vi.json").read_text("utf-8"))
    resource = build(source, vi)
    Path("vi.resources").write_bytes(resource)
    print("vi.resources", hashlib.sha256(resource).hexdigest())
