#!/usr/bin/env python3
"""Generate the player character sprite sheet (Mega Man X-style blue robot).

One-off pixel-art asset generator kept in-repo so the art is reproducible
(matches CLAUDE.md "data-driven / no hidden assets"). Run:

    python3 tools/gen_player_sprite.py

Outputs:
  actors/player/player_x_sheet.png  - 8 frames, 16x22 each, laid out horizontally
The SpriteFrames resource (player_x_frames.tres) maps frames -> animations.

Frame layout (index): 0 idle_a  1 idle_b(bob)  2 run_neutral  3 run_a
                      4 run_neutral  5 run_b  6 jump  7 fall
"""
from pathlib import Path
from PIL import Image

PALETTE = {
    ".": (0, 0, 0, 0),
    "K": (18, 24, 56, 255),    # outline / navy
    "B": (60, 140, 235, 255),  # armor blue
    "D": (34, 88, 178, 255),   # shadow blue
    "C": (120, 220, 255, 255), # cyan accent / visor
    "S": (224, 233, 244, 255), # face plate
    "W": (255, 255, 255, 255), # highlight
    "Y": (255, 206, 92, 255),  # buster muzzle
}

W, H = 16, 22

# Rows 0-16: head + torso + buster. Shared by every frame. Facing RIGHT.
TOP = [
    "....KKKKKK......",
    "..KKBBBBBBKK....",
    ".KBBBBBBBBBBK...",
    ".KBCCCCCCCBBK...",
    "KBBCWWWCCCBBBK..",
    "KBSSSSSSSSSBK...",
    "KBSCCSSSCCSBK...",
    "KBSSSSSSSSSBK...",
    ".KBSSSSSSSBK....",
    "..KKBBBBBKK.....",
    ".KBBBBBBBBBK....",
    "KBBBBBBBBBBBK...",
    "KBDBBBBBBBYYK...",
    "KBDBBBBBBYYYYK..",
    "KBBBBBBBBYCCYK..",
    ".KBBBBBBBKYYK...",
    ".KBBBBBBBBK.....",
]

# Rows 17-21: leg poses (5 rows each).
LEG_STAND = [
    ".KBBKKKBBBK.....",
    ".KBBK.KBBK......",
    ".KBK..KBBK......",
    ".KKK..KKKK......",
    "KKKK..KKKK......",
]
LEG_RUN_A = [
    ".KBBKKKBBBK.....",
    ".KBBKKBBBK......",
    ".KBKK..KBBK.....",
    "KKK....KBK......",
    "........KKKK....",
]
LEG_RUN_B = [
    ".KBBKKKBBBK.....",
    ".KBBBKKBBK......",
    ".KBBK..KKBK.....",
    ".KBK....KKK.....",
    "KKKK............",
]
LEG_JUMP = [
    ".KBBKKKBBBK.....",
    "..KBBKBBBK......",
    "..KBBKBBK.......",
    "...KKKKKK.......",
    "................",
]
LEG_FALL = [
    ".KBBKKKBBBK.....",
    ".KBBK.KBBK......",
    "KBBK..KBBBK.....",
    "KBK....KBBK.....",
    "KKK....KKKK.....",
]

# (legs, vertical bob offset in px)
FRAMES = [
    (LEG_STAND, 0),  # 0 idle_a
    (LEG_STAND, 1),  # 1 idle_b - shifted down 1px = breathing bob
    (LEG_STAND, 0),  # 2 run_neutral
    (LEG_RUN_A, 0),  # 3 run_a
    (LEG_STAND, 0),  # 4 run_neutral
    (LEG_RUN_B, 0),  # 5 run_b
    (LEG_JUMP, 0),   # 6 jump
    (LEG_FALL, 0),   # 7 fall
]


def render_frame(legs, bob):
    rows = TOP + legs
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    for y, row in enumerate(rows):
        ty = y + bob
        if ty >= H:
            continue
        row = (row + "." * W)[:W]
        for x, ch in enumerate(row):
            px[x, ty] = PALETTE.get(ch, (0, 0, 0, 0))
    return img


sheet = Image.new("RGBA", (W * len(FRAMES), H), (0, 0, 0, 0))
for i, (legs, bob) in enumerate(FRAMES):
    sheet.paste(render_frame(legs, bob), (i * W, 0))

out = Path(__file__).resolve().parent.parent / "actors" / "player" / "player_x_sheet.png"
sheet.save(out)
print(f"wrote {out} ({sheet.width}x{sheet.height}, {len(FRAMES)} frames)")

# self-check: correct size + every frame has visible pixels
assert sheet.size == (W * len(FRAMES), H), sheet.size
spx = sheet.load()
for i in range(len(FRAMES)):
    assert any(spx[i * W + x, y][3] for x in range(W) for y in range(H)), f"frame {i} empty"
