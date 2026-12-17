"""Draws the search circle (textures/ui/imt_circle.dds): a soft fill with a thin ring.

Grey only: the colour comes from modxml_imt.script. Uncompressed 32-bit DDS with mipmaps, because the same picture is
drawn from about 30 to 1500 pixels wide, and block compression would stain the soft fill.
Usage: python make_circle.py [preview.png]
"""
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image

SIZE = 1024
RING = 7            # ring width in pixels
RING_ALPHA = 1.0
FILL_ALPHA = 0.16
OUT = Path(__file__).resolve().parents[1] / "src/gamedata/textures/ui/imt_circle.dds"


def draw():
    c = (np.arange(SIZE) + 0.5) - SIZE / 2
    r = np.hypot(*np.meshgrid(c, c))
    outer = SIZE / 2 - 1.5
    inside = np.clip(outer - r + 0.5, 0, 1)           # 1 within the circle, smooth edge
    hole = np.clip(outer - RING - r + 0.5, 0, 1)      # 1 within the ring's inner edge
    alpha = (inside - hole) * RING_ALPHA + hole * FILL_ALPHA
    img = np.full((SIZE, SIZE, 4), 255, np.uint8)
    img[..., 3] = np.round(alpha * 255)
    return img


def write_dds(img, path):
    levels, pic = [], img.astype(np.float32)
    while True:
        levels.append(np.round(pic).astype(np.uint8)[..., [2, 1, 0, 3]].tobytes())
        if pic.shape[0] == 1:
            break
        n = pic.shape[0] // 2
        pic = pic.reshape(n, 2, n, 2, 4).mean(axis=(1, 3))
    flags = 0x1 | 0x2 | 0x4 | 0x8 | 0x1000 | 0x20000
    head = struct.pack("<4s7I44x", b"DDS ", 124, flags, SIZE, SIZE, SIZE * 4, 0, len(levels))
    head += struct.pack("<2I4s5I", 32, 0x41, b"\0" * 4, 32, 0xFF0000, 0xFF00, 0xFF, 0xFF000000)
    head += struct.pack("<5I", 0x1000 | 0x8 | 0x400000, 0, 0, 0, 0)
    assert len(head) == 128
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(head + b"".join(levels))


if __name__ == "__main__":
    picture = draw()
    write_dds(picture, OUT)
    if len(sys.argv) > 1:  # on a map-like background, at three sizes
        sheet = Image.new("RGBA", (1000, 560), (70, 78, 66, 255))
        tint = picture.copy()
        tint[..., :3] = (235, 190, 90)
        tint[..., 3] = (tint[..., 3] * (190 / 255)).astype(np.uint8)
        x = 10
        for size in (60, 200, 540):
            im = Image.fromarray(tint).resize((size, size), Image.LANCZOS)
            sheet.alpha_composite(im, (x, 10))
            x += size + 40
        sheet.save(sys.argv[1])
    Image.open(OUT).load()  # the file must be readable
    print(OUT, OUT.stat().st_size)
