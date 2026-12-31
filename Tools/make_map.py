"""Build the pre-rendered ground texture and WorldMapData.swift for 《朕的KPI》.

Usage:  python Tools/make_map.py
Inputs : Tools/source_tiles/Tileset*.png, ZhenDeKPI/Resources/Art/*.png
Outputs: ZhenDeKPI/Resources/Art/map_ground.png,
         ZhenDeKPI/Game/WorldMapData.swift,
         Tools/map_preview.png (dev preview with blockers drawn)
"""
from PIL import Image, ImageDraw, ImageFont
import os
import random

random.seed(20261230)
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(HERE, 'source_tiles')
PROJ = os.path.join(ROOT, 'ZhenDeKPI')
ART = os.path.join(PROJ, 'Resources', 'Art')

TS = 16
COLS, ROWS = 48, 40
W, H = COLS * TS, ROWS * TS


def tile(name, x, y):
    im = Image.open(os.path.join(SRC, name + '.png')).convert('RGBA')
    return im.crop((x, y, x + 16, y + 16))


GRASS = [tile('TilesetField', 48, 96), tile('TilesetField', 64, 96)]
DIRT = [tile('TilesetField', 48, 0), tile('TilesetField', 64, 0)]
WOOD = [tile('TilesetFloor', 224, 288)]


def in_rect(c, r, x0, y0, x1, y1):
    return x0 <= c <= x1 and y0 <= r <= y1


DIRT_ZONES = [
    (23, 15, 25, 37),   # main road
    (3, 19, 29, 20),    # market street
    (31, 12, 41, 14),   # temple yard
    (38, 20, 39, 26),   # garden path
    (4, 21, 16, 26),    # hut lane
    (22, 34, 26, 38),   # south gate yard
]


PLAZA_ZONE = (18, 11, 30, 15)  # 金銮殿前广场，夯土地面


def kind(c, r):
    if in_rect(c, r, *PLAZA_ZONE):
        return 'dirt'
    for z in DIRT_ZONES:
        if in_rect(c, r, *z):
            return 'dirt'
    return 'grass'


# ---------------------------------------------------------------- ground
ground = Image.new('RGBA', (W, H))
for r in range(ROWS):
    for c in range(COLS):
        k = kind(c, r)
        t = random.choice(GRASS if k == 'grass' else DIRT if k == 'dirt' else WOOD)
        ground.alpha_composite(t, (c * TS, r * TS))
ground.save(os.path.join(ART, 'map_ground.png'))


def asize(name):
    return Image.open(os.path.join(ART, name + '.png')).size


# (texture, centerX, bottomPy) -- top-down pixel coords, py grows downward
OBJECTS = [
    ('struct_hall', 392, 176),
    ('struct_temple', 600, 184),
    ('shop_red1', 74, 300),
    ('shop_blue', 134, 300),
    ('shop_herb', 190, 300),
    ('shop_green', 246, 300),
    ('inn_pink', 322, 300),
    ('shop_orange2f', 444, 300),
    ('hut_a', 96, 432),
    ('hut_b', 160, 432),
    ('house_brown', 236, 440),
    ('prop_torii', 392, 600),
    ('prop_crate', 362, 304),
    ('prop_crate', 466, 302),
    ('prop_crate', 64, 306),
    # NW woods
    ('tree_dark', 56, 96), ('tree_dark', 124, 80), ('blossom_green', 192, 96),
    ('tree_dark', 260, 78), ('blossom_pink', 316, 124), ('blossom_white', 44, 176),
    ('tree_dark', 100, 208), ('blossom_green', 292, 196), ('tree_dark', 236, 172),
    # NE temple
    ('blossom_white', 536, 112), ('tree_dark', 680, 140), ('blossom_pink', 692, 224),
    ('tree_dark', 528, 232), ('tree_dark', 712, 80),
    # SE garden
    ('blossom_pink', 576, 372), ('blossom_white', 664, 360), ('blossom_green', 720, 400),
    ('blossom_orange', 552, 430), ('blossom_pink', 712, 456), ('blossom_white', 584, 488),
    ('blossom_green', 664, 496), ('blossom_orange', 736, 336),
    # edges
    ('tree_dark', 64, 624), ('blossom_green', 140, 616), ('tree_dark', 220, 628),
    ('blossom_pink', 540, 624), ('tree_dark', 620, 620), ('blossom_white', 700, 626),
    ('tree_dark', 744, 560), ('blossom_green', 740, 288), ('tree_dark', 24, 380),
    ('blossom_white', 24, 472), ('tree_dark', 744, 500),
    ('bush', 48, 344), ('bush', 168, 456), ('bush', 288, 470), ('bush', 600, 344),
    ('bush', 696, 320), ('bush', 520, 596), ('bush', 748, 180),
]

NPCS = [
    ('taifu', 350, 206),
    ('hubu', 134, 323),
    ('nong', 246, 326),
    ('guoshi', 600, 208),
    ('gongzhu', 634, 440),
    ('wujiang', 424, 588),
]
PLAYER = ('player', 392, 556)

# ---------------------------------------------------------------- blockers
blockers = []  # (x, pyTop, w, h) top-down


def add_block(x0, py_top, x1, py_bot, inset=0):
    x0 += inset
    x1 -= inset
    py_top += inset
    py_bot -= inset
    blockers.append((x0, py_top, x1 - x0, py_bot - py_top))


for name, cx, bpy in OBJECTS:
    w, h = asize(name)
    left = cx - w / 2
    top = bpy - h
    if name == 'bush':
        add_block(cx - 6, bpy - 8, cx + 6, bpy)
    elif name.startswith('prop_crate'):
        add_block(left + 1, top + 1, left + w - 1, bpy - 1)
    elif name.startswith('tree_') or name.startswith('blossom_'):
        add_block(cx - 5, bpy - 9, cx + 5, bpy)
    elif name == 'prop_torii':
        add_block(cx - 16, bpy - 12, cx - 10, bpy)
        add_block(cx + 10, bpy - 12, cx + 16, bpy)
    else:
        inset = 3 if name in ('struct_hall', 'struct_temple') else 2
        add_block(left, top + 2, left + w, bpy, inset)

# to SpriteKit y-up rects (x, y, w, h)
rects = []
for (x, pyt, w, h) in blockers:
    rects.append((int(round(x)), int(round(H - (pyt + h))), int(round(w)), int(round(h))))

# ---------------------------------------------------------------- preview
comp = ground.copy()


def paste(name, cx, bpy, img=None):
    im = img if img is not None else Image.open(os.path.join(ART, name + '.png')).convert('RGBA')
    w, h = im.size
    comp.alpha_composite(im, (int(round(cx - w / 2)), int(round(bpy - h))))


for name, cx, bpy in sorted(OBJECTS, key=lambda o: o[2]):
    paste(name, cx, bpy)
shadow = Image.open(os.path.join(ART, 'shadow.png')).convert('RGBA')
for cid, cx, bpy in NPCS + [PLAYER]:
    comp.alpha_composite(shadow, (int(round(cx - 6)), int(round(bpy - 4))))
    paste('', cx, bpy, Image.open(os.path.join(ART, cid + '_down_0.png')).convert('RGBA'))

dbg = comp.convert('RGB')
d = ImageDraw.Draw(dbg)
try:
    font = ImageFont.truetype('arial.ttf', 11)
except Exception:
    font = ImageFont.load_default()
for cid, cx, bpy in NPCS + [PLAYER]:
    d.text((cx - 16, bpy - 30), cid, fill=(160, 0, 0), font=font)
    d.rectangle([cx - 2, bpy - 2, cx + 2, bpy + 2], outline=(0, 0, 255))
for (x, y, w, h) in rects:
    d.rectangle([x, y, x + w, y + h], outline=(0, 90, 255))
dbg.save(os.path.join(HERE, 'map_preview.png'))

# ---------------------------------------------------------------- swift
out = []
out.append('import CoreGraphics')
out.append('')
out.append('// 本文件由 Tools/make_map.py 自动生成；要改地图请修改脚本后重新运行。')
out.append('struct MapObjectSpec {')
out.append('    let texture: String')
out.append('    let centerX: CGFloat')
out.append('    let bottomY: CGFloat')
out.append('}')
out.append('')
out.append('struct NPCSpawnSpec {')
out.append('    let id: String')
out.append('    let x: CGFloat')
out.append('    let y: CGFloat')
out.append('}')
out.append('')
out.append('enum WorldMapData {')
out.append('    static let width: CGFloat = %d' % W)
out.append('    static let height: CGFloat = %d' % H)
out.append('    static let groundTexture = "map_ground"')
out.append('    static let playerStart = CGPoint(x: %d, y: %d)' % (PLAYER[1], H - PLAYER[2]))
out.append('    /// 可行走边界（SpriteKit 坐标系，y 向上）')
out.append('    static let walkableMin = CGPoint(x: 10, y: 12)')
out.append('    static let walkableMax = CGPoint(x: %d, y: %d)' % (W - 10, H - 12))
out.append('')
out.append('    static let objects: [MapObjectSpec] = [')
for name, cx, bpy in OBJECTS:
    out.append('        MapObjectSpec(texture: "%s", centerX: %d, bottomY: %d),' % (name, cx, H - bpy))
out.append('    ]')
out.append('')
out.append('    static let blockers: [CGRect] = [')
for (x, y, w, h) in rects:
    out.append('        CGRect(x: %d, y: %d, width: %d, height: %d),' % (x, y, w, h))
out.append('    ]')
out.append('')
out.append('    static let npcSpawns: [NPCSpawnSpec] = [')
for cid, cx, bpy in NPCS:
    out.append('        NPCSpawnSpec(id: "%s", x: %d, y: %d),' % (cid, cx, H - bpy))
out.append('    ]')
out.append('}')
swift = '\n'.join(out) + '\n'
with open(os.path.join(PROJ, 'Game', 'WorldMapData.swift'), 'w', encoding='utf-8', newline='\n') as f:
    f.write(swift)
print('objects=%d blockers=%d npcs=%d' % (len(OBJECTS), len(rects), len(NPCS)))
