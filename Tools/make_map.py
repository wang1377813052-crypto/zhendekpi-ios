"""Build v3 guofeng world (48x32 tiles of 32px), campaign map image and WorldMapData.swift.

Usage:  python Tools/make_map.py
Inputs : Tools/source_guofeng/tiles/*.png, Tools/source_guofeng/props/*.png,
         ZhenDeKPI/Resources/Fonts/*.ttf
Outputs: ZhenDeKPI/Resources/Art/map_ground.png,
         ZhenDeKPI/Resources/Art/map_campaign.png,
         ZhenDeKPI/Resources/Art/bld_*.png, prop_*.png, sign_*.png,
         ZhenDeKPI/Game/WorldMapData.swift,
         Tools/map_preview.png
"""
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import glob
import math
import os
import random

random.seed(20270301)
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(HERE, 'source_guofeng')
TILES_DIR = os.path.join(SRC, 'tiles')
PROPS_DIR = os.path.join(SRC, 'props')
PROJ = os.path.join(ROOT, 'ZhenDeKPI')
ART = os.path.join(PROJ, 'Resources', 'Art')
FONT_DIR = os.path.join(PROJ, 'Resources', 'Fonts')
os.makedirs(ART, exist_ok=True)

TS = 32
COLS, ROWS = 48, 32
W, H = COLS * TS, ROWS * TS

# ---------------------------------------------------------------- tiles
TILE_FILES = {
    'grass': 'tile_courtyard_grass.png',
    'wood': 'tile_inn_wood.png',
    'pond': 'tile_koi_pond.png',
    'lattice': 'tile_lattice_window.png',
    'carpet': 'tile_red_carpet.png',
    'pillar': 'tile_red_pillar_wall.png',
    'roof': 'tile_roof_eaves.png',
    'slate': 'tile_slate_brick.png',
    'bridge': 'tile_stone_bridge.png',
    'whitewall': 'tile_white_wall.png',
}
TILE = {k: Image.open(os.path.join(TILES_DIR, v)).convert('RGBA') for k, v in TILE_FILES.items()}


def flip_h(im):
    return im.transpose(Image.FLIP_LEFT_RIGHT)


def flip_v(im):
    return im.transpose(Image.FLIP_TOP_BOTTOM)


# ground variants (still tile seamlessly)
GV = {
    'grass': [TILE['grass'], flip_h(TILE['grass']), flip_v(TILE['grass']), flip_h(flip_v(TILE['grass']))],
    'slate': [TILE['slate'], flip_h(TILE['slate'])],
    'wood': [TILE['wood']],
    'carpet': [TILE['carpet']],
    'bridge': [flip_v(TILE['bridge'])],
    'water': [flip_h(TILE['pond'])],
}

# ---------------------------------------------------------------- props copied into Art
PROP_FILES = {
    'prop_bamboo': 'prop_bamboo_cluster.png',
    'prop_screen': 'prop_folding_screen.png',
    'prop_guqin': 'prop_guqin_table.png',
    'prop_incense': 'prop_incense_burner.png',
    'prop_lotus': 'prop_lotus_flower.png',
    'prop_peach': 'prop_peach_tree.png',
    'prop_vase': 'prop_porcelain_vase.png',
    'prop_lantern': 'prop_red_lantern.png',
    'prop_scrollrack': 'prop_scroll_rack.png',
    'prop_stonelantern': 'prop_stone_lantern.png',
    'prop_table': 'prop_teahouse_table.png',
    'prop_counter': 'prop_tea_counter.png',
    'prop_winejar': 'prop_wine_jar.png',
    'prop_railing': 'prop_wooden_railing.png',
    'prop_stool': 'prop_wooden_stool.png',
}
for name, src in PROP_FILES.items():
    Image.open(os.path.join(PROPS_DIR, src)).convert('RGBA').save(os.path.join(ART, name + '.png'))

# ---------------------------------------------------------------- signboards (gold text on lacquer)
SIGN_FONT = os.path.join(FONT_DIR, 'ZCOOLXiaoWei-Regular.ttf')


def make_sign(text):
    w, h = 72, 26
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=3, fill=(38, 24, 16, 255))
    d.rounded_rectangle([1, 1, w - 2, h - 2], radius=3, outline=(206, 166, 84, 255), width=2)
    d.rounded_rectangle([3, 3, w - 4, h - 4], radius=2, outline=(120, 86, 40, 255), width=1)
    size = 18
    font = ImageFont.truetype(SIGN_FONT, size)
    while True:
        bb = d.textbbox((0, 0), text, font=font)
        tw, th = bb[2] - bb[0], bb[3] - bb[1]
        if tw <= w - 12 or size <= 10:
            break
        size -= 1
        font = ImageFont.truetype(SIGN_FONT, size)
    tx = (w - tw) // 2 - bb[0]
    ty = (h - th) // 2 - bb[1]
    d.text((tx + 1, ty + 1), text, font=font, fill=(20, 12, 8, 255))
    d.text((tx, ty), text, font=font, fill=(246, 214, 138, 255))
    return im


SIGNS = {
    'sign_hall': '金銮殿',
    'sign_ward': '太医院',
    'sign_obs': '观星台',
    'sign_w1': '栖凤宫',
    'sign_w2': '漱玉轩',
    'sign_tea': '茶',
    'sign_wine': '酒',
    'sign_herb': '药',
    'sign_book': '书',
    'sign_cloth': '布',
    'sign_pawn': '当',
    'sign_camp': '校场',
    'sign_post': '驿站',
}
SIGN_IMG = {}
for name, text in SIGNS.items():
    img = make_sign(text)
    SIGN_IMG[name] = img
    img.save(os.path.join(ART, name + '.png'))


# ---------------------------------------------------------------- composite buildings from tiles
LETTER_TILE = {'R': 'roof', 'L': 'lattice', 'V': 'pillar', 'B': 'bridge', 'C': 'carpet', 'W': 'whitewall'}


def build_sprite(rows, plaque=None, plaque_y=28, mirror=False):
    width = max(len(r) for r in rows)
    img = Image.new('RGBA', (width * TS, len(rows) * TS), (0, 0, 0, 0))
    for ry, row in enumerate(rows):
        for cx, key in enumerate(row):
            img.alpha_composite(TILE[LETTER_TILE[key]], (cx * TS, ry * TS))
    if mirror:
        img = flip_h(img)
    if plaque:
        sign = SIGN_IMG[plaque]
        img.alpha_composite(sign, ((width * TS - sign.size[0]) // 2, plaque_y))
    return img


# key, centerX, bottomPy, rows, sign, sign_y
BUILDING_SPECS = [
    ('bld_hall', 768, 192, [
        'RRRRRRRRRRRR',
        'VLLVLLLLVLLV',
        'RRRRRRRRRRRR',
        'VLVVLVVLVVLV',
        'BBBBBCCBBBBB',
    ], 'sign_hall', 36),
    ('bld_ward', 448, 192, [
        'RRRRR',
        'VLLLV',
        'BBCBB',
    ], 'sign_ward', 34),
    ('bld_obs', 1240, 224, [
        'RRRRRR',
        'VLLLLV',
        'RRRRRR',
        'VWLLWV',
        'BBBBBB',
    ], 'sign_obs', 36),
    ('bld_w1', 464, 384, [
        'RRRRRR',
        'VLLLLV',
    ], 'sign_w1', 28),
    ('bld_w2', 656, 384, [
        'RRRR',
        'LVVL',
    ], 'sign_w2', 28),
    ('bld_shop_tea', 112, 512, ['RRR', 'LVL'], 'sign_tea', 28),
    ('bld_shop_wine', 208, 512, ['RRR', 'VLL'], 'sign_wine', 28),
    ('bld_shop_herb', 304, 512, ['RRR', 'LLV'], 'sign_herb', 28),
    ('bld_shop_book', 400, 512, ['RRR', 'VLL'], 'sign_book', 28),
    ('bld_shop_cloth', 496, 512, ['RRR', 'LVL'], 'sign_cloth', 28),
    ('bld_shop_pawn', 592, 512, ['RRR', 'LLV'], 'sign_pawn', 28),
    ('bld_barracks', 968, 544, [
        'RRRRR',
        'VLLLV',
    ], 'sign_camp', 28),
    ('bld_gate_l', 704, 608, ['RR', 'VL', 'RR', 'VL'], None, 0),
    ('bld_gate_r', 832, 608, ['RR', 'RL', 'RR', 'RL'], None, 0),
    ('bld_post', 560, 800, ['RRRR', 'VLLV'], 'sign_post', 28),
    ('bld_pavilion', 1104, 832, ['RRRR', 'VWWV'], None, 0),
]

BUILDINGS = []
for key, cx, bpy, rows, sign, sy in BUILDING_SPECS:
    img = build_sprite(rows, sign, sy)
    img.save(os.path.join(ART, key + '.png'))
    BUILDINGS.append((key, cx, bpy))

# ---------------------------------------------------------------- ground layout
CARPET_LANE = (23, 24)


def kind(c, r):
    # ponds
    if 19 <= c <= 21 and 14 <= r <= 15:
        return 'water'
    if 29 <= c <= 31 and 11 <= r <= 12:
        return 'water'
    # south river + bridge
    if r >= 29:
        return 'bridge' if 22 <= c <= 24 else 'water'
    # royal carpet lane
    if c in CARPET_LANE and 6 <= r <= 20:
        return 'carpet'
    # road south of gate
    if 22 <= c <= 25 and 19 <= r <= 28:
        return 'slate'
    # palace
    if 17 <= c <= 31 and 6 <= r <= 9:
        return 'slate'
    if 18 <= c <= 29 and 1 <= r <= 5:
        return 'slate'
    # imperial hospital
    if 11 <= c <= 16 and 3 <= r <= 8:
        return 'slate'
    # observatory
    if 35 <= c <= 42 and 2 <= r <= 7:
        return 'slate'
    # west harem courtyards & lanes
    if 11 <= c <= 22 and 10 <= r <= 11:
        return 'slate'
    if 12 <= c <= 21 and 13 <= r <= 14:
        return 'slate'
    if 15 <= c <= 16 and 10 <= r <= 15:
        return 'slate'
    # imperial garden paths
    if 25 <= c <= 39 and 10 <= r <= 10:
        return 'slate'
    if 33 <= c <= 34 and 10 <= r <= 14:
        return 'slate'
    if 25 <= c <= 39 and 14 <= r <= 14:
        return 'slate'
    # market street
    if 2 <= c <= 20 and 14 <= r <= 15:
        return 'slate'
    if 2 <= c <= 25 and 16 <= r <= 19:
        return 'slate'
    # drill ground
    if 25 <= c <= 37 and 15 <= r <= 19:
        return 'slate'
    # post station & pavilion
    if 14 <= c <= 20 and 23 <= r <= 26:
        return 'slate'
    if 32 <= c <= 37 and 23 <= r <= 26:
        return 'slate'
    # lakeside dock
    if 18 <= c <= 21 and r == 28:
        return 'wood'
    return 'grass'


ground = Image.new('RGBA', (W, H))
for r in range(ROWS):
    for c in range(COLS):
        k = kind(c, r)
        t = random.choice(GV[k])
        ground.alpha_composite(t, (c * TS, r * TS))
ground.save(os.path.join(ART, 'map_ground.png'))

# ---------------------------------------------------------------- props, trees
TREES = [
    # north belt
    ('prop_peach', 60, 62), ('prop_bamboo', 136, 62), ('prop_peach', 220, 62), ('prop_bamboo', 300, 62),
    ('prop_peach', 384, 62), ('prop_bamboo', 464, 62), ('prop_peach', 538, 60),
    ('prop_bamboo', 1014, 62), ('prop_peach', 1088, 62), ('prop_bamboo', 1404, 62), ('prop_peach', 1452, 62),
    ('prop_bamboo', 1508, 62),
    # west edge
    ('prop_bamboo', 28, 150), ('prop_peach', 28, 236), ('prop_bamboo', 28, 330), ('prop_peach', 28, 420),
    ('prop_bamboo', 28, 520), ('prop_peach', 28, 610), ('prop_bamboo', 28, 700), ('prop_peach', 28, 790),
    ('prop_bamboo', 28, 880),
    # west lawn
    ('prop_bamboo', 96, 180), ('prop_peach', 190, 168), ('prop_bamboo', 276, 256), ('prop_peach', 140, 330),
    ('prop_bamboo', 250, 392), ('prop_peach', 120, 436),
    # east edge
    ('prop_peach', 1508, 330), ('prop_bamboo', 1508, 420), ('prop_peach', 1508, 510), ('prop_bamboo', 1508, 600),
    ('prop_peach', 1508, 690), ('prop_bamboo', 1496, 780), ('prop_peach', 1468, 870),
    # east lawn
    ('prop_bamboo', 1338, 402), ('prop_peach', 1432, 360), ('prop_bamboo', 1428, 456),
    # harem west garden
    ('prop_peach', 348, 444), ('prop_peach', 708, 420), ('prop_bamboo', 340, 356), ('prop_bamboo', 752, 360),
    # imperial garden
    ('prop_peach', 832, 360), ('prop_bamboo', 852, 452), ('prop_peach', 892, 340), ('prop_peach', 1096, 352),
    ('prop_bamboo', 1140, 346), ('prop_peach', 1212, 356), ('prop_peach', 1252, 428),
    # market corners
    ('prop_peach', 56, 560), ('prop_bamboo', 56, 636),
    # drill ground edges
    ('prop_bamboo', 1228, 520), ('prop_peach', 1228, 596), ('prop_bamboo', 1228, 668),
    # wilderness
    ('prop_peach', 156, 760), ('prop_bamboo', 248, 716), ('prop_peach', 336, 800), ('prop_bamboo', 424, 736),
    ('prop_peach', 664, 712), ('prop_bamboo', 672, 820), ('prop_peach', 872, 700), ('prop_bamboo', 860, 820),
    ('prop_peach', 948, 762), ('prop_bamboo', 1010, 706), ('prop_peach', 1272, 722), ('prop_bamboo', 1352, 792),
    ('prop_peach', 1424, 736), ('prop_bamboo', 1330, 878), ('prop_peach', 912, 880), ('prop_bamboo', 428, 892),
    ('prop_peach', 204, 882), ('prop_peach', 1180, 706),
    # far east orchard (south-east of drill ground)
    ('prop_peach', 1300, 560), ('prop_bamboo', 1372, 620), ('prop_peach', 1440, 560), ('prop_bamboo', 1460, 660),
    ('prop_peach', 1290, 660),
]

PROPS = [
    # palace plaza
    ('prop_lantern', 720, 200), ('prop_lantern', 816, 200),
    ('prop_incense', 640, 246), ('prop_incense', 896, 246),
    ('prop_stonelantern', 556, 312), ('prop_stonelantern', 1004, 312),
    ('prop_stonelantern', 560, 208), ('prop_stonelantern', 988, 208),
    ('prop_railing', 604, 206), ('prop_railing', 636, 206), ('prop_railing', 900, 206), ('prop_railing', 932, 206),
    # hospital
    ('prop_lantern', 372, 198), ('prop_lantern', 524, 198),
    ('prop_bamboo', 344, 262), ('prop_bamboo', 552, 260),
    ('prop_vase', 364, 250), ('prop_stonelantern', 528, 254),
    # observatory
    ('prop_stonelantern', 1124, 250), ('prop_stonelantern', 1356, 250),
    ('prop_incense', 1240, 250),
    # harem west
    ('prop_lantern', 436, 390), ('prop_lantern', 492, 390),
    ('prop_lantern', 632, 390), ('prop_lantern', 680, 390),
    ('prop_screen', 384, 450), ('prop_guqin', 452, 460), ('prop_table', 548, 466),
    ('prop_winejar', 602, 454), ('prop_stool', 590, 472),
    ('prop_lotus', 624, 490), ('prop_lotus', 668, 504), ('prop_lotus', 688, 474),
    # imperial garden
    ('prop_lotus', 946, 392), ('prop_lotus', 988, 374), ('prop_lotus', 1006, 406),
    ('prop_stonelantern', 902, 412), ('prop_stonelantern', 1052, 464),
    ('prop_guqin', 1082, 458), ('prop_screen', 1164, 446),
    ('prop_table', 884, 464), ('prop_vase', 926, 464), ('prop_stool', 848, 468),
    ('prop_stonelantern', 1256, 352),
    # market street
    ('prop_winejar', 100, 632), ('prop_stool', 128, 630), ('prop_table', 180, 634),
    ('prop_table', 300, 634), ('prop_winejar', 352, 632), ('prop_vase', 420, 630),
    ('prop_counter', 480, 634), ('prop_scrollrack', 540, 630), ('prop_stool', 596, 632),
    ('prop_winejar', 644, 634),
    ('prop_lantern', 112, 518), ('prop_lantern', 208, 518), ('prop_lantern', 304, 518),
    ('prop_lantern', 400, 518), ('prop_lantern', 496, 518), ('prop_lantern', 592, 518),
    # drill ground
    ('prop_lantern', 944, 550), ('prop_lantern', 992, 550),
    ('prop_incense', 1108, 530),
    ('prop_table', 1112, 600), ('prop_winejar', 1080, 616), ('prop_winejar', 1148, 610),
    ('prop_railing', 1194, 560), ('prop_railing', 1194, 592), ('prop_railing', 1194, 624),
    ('prop_stonelantern', 880, 600),
    # south gate
    ('prop_lantern', 688, 614), ('prop_lantern', 848, 614),
    ('prop_stonelantern', 690, 668), ('prop_stonelantern', 846, 668),
    # post station
    ('prop_lantern', 508, 804), ('prop_lantern', 612, 804),
    ('prop_winejar', 646, 800), ('prop_winejar', 474, 806), ('prop_table', 622, 838),
    ('prop_stool', 590, 852),
    # pavilion area
    ('prop_guqin', 1104, 864), ('prop_stonelantern', 1016, 852), ('prop_stonelantern', 1192, 852),
    ('prop_bamboo', 1014, 790), ('prop_bamboo', 1194, 796),
    # wilderness props
    ('prop_table', 182, 822), ('prop_screen', 328, 866), ('prop_guqin', 936, 826),
    ('prop_vase', 1392, 816), ('prop_stonelantern', 692, 738), ('prop_stonelantern', 836, 792),
    ('prop_stonelantern', 692, 862), ('prop_stonelantern', 836, 712),
    ('prop_railing', 590, 902), ('prop_railing', 690, 902),
    # lotus on the south river
    ('prop_lotus', 540, 962), ('prop_lotus', 620, 990), ('prop_lotus', 980, 956), ('prop_lotus', 1120, 982),
    ('prop_lotus', 300, 962), ('prop_lotus', 1320, 964), ('prop_lotus', 1236, 944), ('prop_lotus', 884, 970),
    ('prop_lotus', 420, 988), ('prop_lotus', 1420, 990),
]

NPCS = [
    ('taifu', 684, 216, '奏'),
    ('hubu', 214, 566, '奏'),
    ('nong', 310, 574, '奏'),
    ('guoshi', 1240, 274, '奏'),
    ('gongzhu', 1056, 392, '奏'),
    ('wujiang', 980, 610, '奏'),
    ('taiyi', 448, 238, '医'),
    ('gugu', 456, 420, '宫'),
    ('gufei', 500, 432, '妃'),
    ('shufei', 572, 434, '妃'),
    ('wanpin', 640, 436, '妃'),
    ('yicheng', 560, 846, '驿'),
]
PLAYER = ('player', 768, 628, '')

# ---------------------------------------------------------------- blockers
blockers = []  # (x, pyTop, w, h)


def add_block(x0, py_top, x1, py_bot):
    if x1 - x0 >= 2 and py_bot - py_top >= 2:
        blockers.append((x0, py_top, x1 - x0, py_bot - py_top))


def size_of(name):
    return Image.open(os.path.join(ART, name + '.png')).size


for name, cx, bpy in BUILDINGS:
    w, h = size_of(name)
    left = cx - w / 2
    add_block(left + 2, bpy - h + 10, left + w - 2, bpy - 2)

for name, cx, bpy in TREES:
    w, h = size_of(name)
    add_block(cx - 8, bpy - 12, cx + 8, bpy)

for name, cx, bpy in PROPS:
    w, h = size_of(name)
    left = cx - w / 2
    if name == 'prop_lotus':
        continue
    elif name in ('prop_screen', 'prop_guqin', 'prop_table', 'prop_counter'):
        add_block(left + 4, bpy - 13, left + w - 4, bpy)
    elif name == 'prop_railing':
        add_block(cx - 11, bpy - 12, cx + 11, bpy)
    elif name in ('prop_lantern', 'prop_vase', 'prop_stool'):
        add_block(cx - 6, bpy - 8, cx + 6, bpy)
    else:
        add_block(cx - 8, bpy - 10, cx + 8, bpy)

# water blockers
add_block(0, 29 * TS, 22 * TS, H)            # south river west of bridge
add_block(25 * TS, 29 * TS, W, H)            # south river east of bridge
add_block(19 * TS, 14 * TS, 22 * TS, 16 * TS)  # harem koi pond
add_block(29 * TS, 11 * TS, 32 * TS, 13 * TS)  # garden koi pond

rects = []
for (x, pyt, w, h) in blockers:
    rects.append((int(round(x)), int(round(H - (pyt + h))), int(round(w)), int(round(h))))


def blocked_at(px_, py_):
    """foot box check for validation (top-down py)."""
    x0, x1, y0, y1 = px_ - 9, px_ + 9, py_ - 6, py_ + 6
    for (bx, bt, bw, bh) in blockers:
        if x0 < bx + bw and x1 > bx and y0 < bt + bh and y1 > bt:
            return True
    return False


issues = 0
for cid, cx, bpy, _ in NPCS + [PLAYER]:
    if blocked_at(cx, bpy):
        print('WARNING: %s at (%d,%d) is blocked!' % (cid, cx, bpy))
        issues += 1

# ---------------------------------------------------------------- preview
comp = ground.copy()


def paste(name, cx, bpy):
    im = Image.open(os.path.join(ART, name + '.png')).convert('RGBA')
    w, h = im.size
    comp.alpha_composite(im, (int(round(cx - w / 2)), int(round(bpy - h))))


draw_list = [(name, cx, bpy) for name, cx, bpy in BUILDINGS + TREES + PROPS]
for name, cx, bpy in sorted(draw_list, key=lambda o: o[2]):
    paste(name, cx, bpy)
shadow = Image.open(os.path.join(ART, 'shadow.png')).convert('RGBA')
for cid, cx, bpy, _ in NPCS + [PLAYER]:
    comp.alpha_composite(shadow, (int(round(cx - 13)), int(round(bpy - 7))))
    paste(cid + '_down_0', cx, bpy)

dbg = comp.convert('RGB')
d = ImageDraw.Draw(dbg)
try:
    font = ImageFont.truetype('arial.ttf', 11)
except Exception:
    font = ImageFont.load_default()
for cid, cx, bpy, _ in NPCS + [PLAYER]:
    d.text((cx - 14, bpy + 2), cid, fill=(255, 240, 120), font=font)
for (x, y, w, h) in rects:
    d.rectangle([x, y, x + w, y + h], outline=(0, 110, 255))
dbg.save(os.path.join(HERE, 'map_preview.png'))

# ---------------------------------------------------------------- campaign map (ink-wash)
CW, CH = 1024, 768
cm = Image.new('RGBA', (CW, CH), (232, 217, 186, 255))
# parchment mottling
rnd = random.Random(77)
mott = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
md = ImageDraw.Draw(mott)
for _ in range(260):
    x = rnd.randint(0, CW)
    y = rnd.randint(0, CH)
    r = rnd.randint(18, 90)
    shade = rnd.choice([(206, 184, 146, 26), (244, 232, 206, 30), (188, 162, 124, 18)])
    md.ellipse([x - r, y - r, x + r, y + r], fill=shade)
mott = mott.filter(ImageFilter.GaussianBlur(20))
cm.alpha_composite(mott)
cd = ImageDraw.Draw(cm, 'RGBA')

try:
    sfont = ImageFont.truetype(SIGN_FONT, 15)
    tfont = ImageFont.truetype(os.path.join(FONT_DIR, 'MaShanZheng-Regular.ttf'), 40)
    mfont = ImageFont.truetype(os.path.join(FONT_DIR, 'LongCang-Regular.ttf'), 22)
except Exception:
    sfont = tfont = mfont = ImageFont.load_default()

INK = (52, 42, 36, 255)
INK_SOFT = (104, 88, 72, 255)


def blob(cx, cy, rx, ry, color, seed, blur=20):
    r_ = random.Random(seed)
    layer = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    pts = []
    n = 24
    for i in range(n):
        ang = i * 2 * math.pi / n
        rr = 1.0 + r_.uniform(-0.24, 0.24)
        pts.append((cx + math.cos(ang) * rx * rr, cy + math.sin(ang) * ry * rr))
    ld.polygon(pts, fill=color)
    return layer.filter(ImageFilter.GaussianBlur(blur))


for args in [
    (512, 310, 420, 210, (118, 132, 142, 46), 7, 26),
    (360, 640, 230, 120, (96, 138, 104, 44), 8, 24),
    (880, 560, 170, 190, (96, 128, 158, 44), 9, 26),
    (512, 486, 320, 170, (176, 86, 64, 34), 10, 28),
]:
    cm.alpha_composite(blob(*args))

# sea in the east
sea = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
sd = ImageDraw.Draw(sea)
sea_pts = [(760, 380), (1024, 340), (1024, 768), (700, 768), (742, 600), (790, 520), (770, 450)]
sd.polygon(sea_pts, fill=(126, 160, 178, 70))
cp = [(300, 620), (360, 560), (470, 590), (560, 640), (640, 700), (560, 768), (120, 768), (160, 680)]
sd.polygon(cp, fill=(128, 162, 176, 64))
sea = sea.filter(ImageFilter.GaussianBlur(4))
cm.alpha_composite(sea)
cd = ImageDraw.Draw(cm, 'RGBA')

# main continent ink outline
cont = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
cdraw = ImageDraw.Draw(cont)
pts = []
r_ = random.Random(31)
for i in range(60):
    ang = i * 2 * math.pi / 60
    rr = 1.0 + r_.uniform(-0.06, 0.06)
    xx = 505 + math.cos(ang) * 420 * rr
    yy = 392 + math.sin(ang) * 305 * rr
    if yy > 610 and xx < 690:
        yy = 610 + (yy - 610) * 0.35
    pts.append((xx, yy))
cdraw.line(pts + [pts[0]], fill=(78, 64, 52, 200), width=3, joint='curve')
cont = cont.filter(ImageFilter.GaussianBlur(0.8))
cm.alpha_composite(cont)
cd = ImageDraw.Draw(cm, 'RGBA')

# rivers
for river in [
    [(418, 250), (452, 320), (470, 400), (520, 470), (560, 560), (590, 640)],
    [(642, 252), (610, 330), (576, 410), (540, 470)],
    [(430, 540), (480, 590), (540, 650)],
]:
    cd.line(river, fill=(96, 138, 168, 170), width=5, joint='curve')


# ink mountains (north & west)
def mountain(x, y, s, tone=(92, 82, 74)):
    cd.polygon([(x - s, y + s * 0.62), (x - s * 0.28, y - s * 0.85), (x + s * 0.06, y - s * 0.2), (x + s * 0.34, y - s * 0.7), (x + s, y + s * 0.62)],
               fill=(tone[0], tone[1], tone[2], 60), outline=(tone[0], tone[1], tone[2], 190))
    cd.line([(x - s * 0.28, y - s * 0.85), (x - s * 0.12, y + s * 0.4)], fill=(tone[0], tone[1], tone[2], 110), width=2)
    cd.line([(x + s * 0.34, y - s * 0.7), (x + s * 0.42, y + s * 0.4)], fill=(tone[0], tone[1], tone[2], 110), width=2)


r_ = random.Random(5)
for i in range(22):
    x = 250 + r_.randint(0, 500)
    y = 110 + r_.randint(0, 120)
    mountain(x, y, r_.randint(12, 26))
for (x, y, s) in [(150, 330, 20), (190, 470, 16), (120, 560, 14), (250, 610, 14), (660, 660, 14)]:
    mountain(x, y, s, (86, 92, 88))

# waves
for i in range(22):
    x = 800 + r_.randint(0, 190)
    y = 430 + r_.randint(0, 300)
    cd.arc([x, y, x + 28, y + 12], 200, 340, fill=(84, 120, 148, 150), width=2)
for i in range(10):
    x = 380 + r_.randint(0, 130)
    y = 660 + r_.randint(0, 80)
    cd.arc([x, y, x + 26, y + 11], 200, 340, fill=(84, 120, 148, 140), width=2)

# dashed travel routes between capitals & frontier
DOTS = [
    ('京城', 512, 470, 'mine', 0), ('京畿', 470, 430, 'mine', 0), ('河东', 400, 420, 'mine', 0),
    ('河北', 580, 400, 'mine', 0), ('中原', 520, 500, 'mine', 0), ('江东', 620, 520, 'mine', 0),
    ('巴蜀', 360, 520, 'mine', 0), ('岭南', 560, 600, 'mine', 0), ('陇西', 320, 440, 'mine', 0),
    ('雁门', 430, 230, 'beidi', 0), ('云中', 600, 220, 'beidi', 1), ('朔方', 350, 170, 'beidi', 2),
    ('漠北', 512, 150, 'beidi', 3), ('狼山', 680, 160, 'beidi', 4), ('单庭', 520, 90, 'beidi', 5),
    ('建宁', 430, 650, 'nanzhao', 0), ('苍山', 300, 640, 'nanzhao', 1), ('洱海', 360, 690, 'nanzhao', 2),
    ('永昌', 380, 730, 'nanzhao', 3),
    ('澎湖', 880, 640, 'haikou', 0), ('东澳', 820, 560, 'haikou', 1), ('夷洲', 840, 700, 'haikou', 2),
]
POS = {n: (x, y) for n, x, y, _, _ in DOTS}


def dashed(p0, p1, fill=(120, 96, 72, 140), width=2, dash=9, gap=7):
    x0, y0 = p0
    x1, y1 = p1
    length = math.hypot(x1 - x0, y1 - y0)
    if length < 1:
        return
    ux, uy = (x1 - x0) / length, (y1 - y0) / length
    pos = 0.0
    while pos < length:
        e = min(pos + dash, length)
        cd.line([(x0 + ux * pos, y0 + uy * pos), (x0 + ux * e, y0 + uy * e)], fill=fill, width=width)
        pos = e + gap


for a, b in [('京城', '京畿'), ('京城', '中原'), ('京城', '河北'), ('京城', '江东'), ('京城', '河东'),
             ('京畿', '陇西'), ('京畿', '雁门'), ('河东', '朔方'), ('河北', '云中'), ('云中', '狼山'), ('云中', '漠北'),
             ('朔方', '漠北'), ('漠北', '单庭'), ('狼山', '单庭'), ('河东', '巴蜀'), ('巴蜀', '苍山'),
             ('中原', '岭南'), ('岭南', '建宁'), ('建宁', '洱海'), ('苍山', '洱海'), ('洱海', '永昌'),
             ('江东', '东澳'), ('东澳', '澎湖'), ('澎湖', '夷洲'), ('岭南', '夷洲')]:
    dashed(POS[a], POS[b])

# region captions in brush script
cd.text((752, 128), '北 狄', font=tfont, fill=(80, 66, 58, 150))
cd.text((246, 668), '南 诏', font=tfont, fill=(80, 66, 58, 150))
cd.text((862, 520), '海 寇', font=tfont, fill=(70, 96, 120, 150))
cd.text((452, 372), '中原', font=mfont, fill=(150, 48, 36, 160))

# dots + names
DOT_COL = {'mine': (156, 42, 34), 'beidi': (66, 82, 122), 'nanzhao': (60, 118, 86), 'haikou': (52, 86, 128)}
for name, x, y, power, order in DOTS:
    col = DOT_COL[power]
    cd.ellipse([x - 9, y - 9, x + 9, y + 9], fill=(246, 238, 218, 255))
    cd.ellipse([x - 6, y - 6, x + 6, y + 6], fill=col + (255,), outline=(40, 30, 24, 255))
    cd.text((x + 13, y - 10), name, font=sfont, fill=INK)

# compass (top right)
cx0, cy0, cr = CW - 86, 96, 40
cd.ellipse([cx0 - cr, cy0 - cr, cx0 + cr, cy0 + cr], outline=INK, width=2)
cd.ellipse([cx0 - cr + 7, cy0 - cr + 7, cx0 + cr - 7, cy0 + cr - 7], outline=(120, 100, 84, 180), width=1)
cd.text((cx0, cy0 - 24), '北', font=sfont, fill=INK, anchor='mm')
cd.line([(cx0, cy0 - 16), (cx0, cy0 + 26)], fill=INK, width=2)
cd.line([(cx0 - 24, cy0), (cx0 + 24, cy0)], fill=INK, width=2)
cd.polygon([(cx0, cy0 - 28), (cx0 - 7, cy0 - 12), (cx0 + 7, cy0 - 12)], fill=(160, 44, 34, 255))

# title plaque (navy + gold, echoing the UI plaque)
cd.rounded_rectangle([40, 34, 268, 106], radius=8, fill=(32, 46, 86, 240), outline=(206, 166, 84, 255), width=3)
cd.rounded_rectangle([47, 41, 261, 99], radius=5, outline=(150, 116, 56, 255), width=1)
cd.text((154, 69), '天下舆图', font=tfont, fill=(246, 220, 150, 255), anchor='mm')
# small red seal
cd.rounded_rectangle([276, 42, 304, 70], radius=4, fill=(160, 44, 34, 235))
cd.text((290, 56), '御', font=sfont, fill=(250, 240, 220, 255), anchor='mm')

# inner border frame
cd.rectangle([10, 10, CW - 11, CH - 11], outline=(120, 96, 66, 170), width=2)
cd.rectangle([16, 16, CW - 17, CH - 17], outline=(120, 96, 66, 90), width=1)

cm.convert('RGB').save(os.path.join(ART, 'map_campaign.png'))

# ---------------------------------------------------------------- swift
ZONES = [
    ('金銮殿', 544, 24, 1024, 330),
    ('太医院', 336, 84, 560, 300),
    ('观星台', 1096, 40, 1392, 306),
    ('后宫西苑', 340, 300, 764, 528),
    ('御花园', 800, 318, 1280, 478),
    ('街市', 60, 446, 672, 652),
    ('南门', 668, 560, 870, 690),
    ('校场', 800, 472, 1224, 648),
    ('驿站', 448, 722, 672, 880),
    ('郊野', 64, 672, 1472, 990),
]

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
out.append('    let bubble: String')
out.append('}')
out.append('')
out.append('struct MapZoneSpec {')
out.append('    let name: String')
out.append('    let rect: CGRect')
out.append('}')
out.append('')
out.append('struct CampaignDotSpec: Identifiable {')
out.append('    let name: String')
out.append('    let x: CGFloat')
out.append('    let y: CGFloat')
out.append('    let power: String')
out.append('    let order: Int')
out.append('    var id: String { name }')
out.append('}')
out.append('')
out.append('enum WorldMapData {')
out.append('    static let width: CGFloat = %d' % W)
out.append('    static let height: CGFloat = %d' % H)
out.append('    static let groundTexture = "map_ground"')
out.append('    static let campaignMapTexture = "map_campaign"')
out.append('    static let playerStart = CGPoint(x: %d, y: %d)' % (PLAYER[1], H - PLAYER[2]))
out.append('    /// 可行走边界（SpriteKit 坐标系，y 向上）')
out.append('    static let walkableMin = CGPoint(x: 22, y: 22)')
out.append('    static let walkableMax = CGPoint(x: %d, y: %d)' % (W - 22, H - 22))
out.append('    /// 郊野巡游区域（SpriteKit 坐标系）')
out.append('    static let wilderness = CGRect(x: 64, y: %d, width: %d, height: %d)' % (H - 912, 1472 - 64, 912 - 672))
out.append('')
out.append('    static let zones: [MapZoneSpec] = [')
for name, x0, py0, x1, py1 in ZONES:
    out.append('        MapZoneSpec(name: "%s", rect: CGRect(x: %d, y: %d, width: %d, height: %d)),'
               % (name, x0, H - py1, x1 - x0, py1 - py0))
out.append('        MapZoneSpec(name: "皇城", rect: CGRect(x: 0, y: 0, width: %d, height: %d)),' % (W, H))
out.append('    ]')
out.append('')
out.append('    static let objects: [MapObjectSpec] = [')
for name, cx, bpy in sorted(BUILDINGS + TREES + PROPS, key=lambda o: o[2]):
    out.append('        MapObjectSpec(texture: "%s", centerX: %d, bottomY: %d),' % (name, cx, H - bpy))
out.append('    ]')
out.append('')
out.append('    static let blockers: [CGRect] = [')
for (x, y, w, h) in rects:
    out.append('        CGRect(x: %d, y: %d, width: %d, height: %d),' % (x, y, w, h))
out.append('    ]')
out.append('')
out.append('    static let npcSpawns: [NPCSpawnSpec] = [')
for cid, cx, bpy, bub in NPCS:
    out.append('        NPCSpawnSpec(id: "%s", x: %d, y: %d, bubble: "%s"),' % (cid, cx, H - bpy, bub))
out.append('    ]')
out.append('')
out.append('    /// 舆图上的州点（x/y 为 0~1 归一化坐标）')
out.append('    static let campaignDots: [CampaignDotSpec] = [')
for name, x, y, power, order in DOTS:
    out.append('        CampaignDotSpec(name: "%s", x: %.4f, y: %.4f, power: "%s", order: %d),'
               % (name, x / CW, y / CH, power, order))
out.append('    ]')
out.append('}')
swift = '\n'.join(out) + '\n'
with open(os.path.join(PROJ, 'Game', 'WorldMapData.swift'), 'w', encoding='utf-8', newline='\n') as f:
    f.write(swift)
print('buildings=%d props=%d blockers=%d npcs=%d dots=%d issues=%d'
      % (len(BUILDINGS), len(TREES) + len(PROPS), len(rects), len(NPCS), len(DOTS), issues))
