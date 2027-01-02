"""Build v2 world (96x64 tiles), campaign map image and WorldMapData.swift.

Usage:  python Tools/make_map.py
Inputs : Tools/source_tiles/Tileset*.png, ZhenDeKPI/Resources/Art/*.png
Outputs: ZhenDeKPI/Resources/Art/map_ground.png,
         ZhenDeKPI/Resources/Art/map_campaign.png,
         ZhenDeKPI/Game/WorldMapData.swift,
         Tools/map_preview.png
"""
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math
import os
import random

random.seed(20270102)
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(HERE, 'source_tiles')
PROJ = os.path.join(ROOT, 'ZhenDeKPI')
ART = os.path.join(PROJ, 'Resources', 'Art')

TS = 16
COLS, ROWS = 96, 64
W, H = COLS * TS, ROWS * TS


def tile(path, x, y):
    im = Image.open(path).convert('RGBA')
    return im.crop((x, y, x + 16, y + 16))


field = os.path.join(SRC, 'TilesetField.png')
floor = os.path.join(SRC, 'TilesetFloor.png')
GRASS = [tile(field, 48, 96), tile(field, 64, 96)]
DIRT = [tile(field, 48, 0), tile(field, 64, 0)]
WOOD = [tile(floor, 224, 288)]
WATER = [tile(os.path.join(ART, 'water_plain.png'), 0, 0), tile(os.path.join(ART, 'water_deep.png'), 0, 0)]
SAND = [tile(os.path.join(ART, 'sand.png'), 0, 0)]

WOOD_ZONE = (36, 12, 52, 17)        # 金銮殿前广场（木地板）
BRIDGE_ZONE = (45, 54, 49, 63)      # 官道桥
DIRT_ZONES = [
    (46, 12, 48, 53),   # 皇宫南北御道
    (33, 12, 35, 23),   # 西宫道（太医院/后宫）
    (28, 22, 40, 23),   # 后宫内道
    (58, 17, 59, 26),   # 御花园径
    (6, 31, 58, 32),    # 东西大街（街市—校场）
    (52, 30, 64, 38),   # 校场
]


def in_rect(c, r, x0, y0, x1, y1):
    return x0 <= c <= x1 and y0 <= r <= y1


def kind(c, r):
    if in_rect(c, r, *BRIDGE_ZONE):
        return 'dirt'
    if 54 <= r <= 56 and 2 <= c <= 93:
        return 'sand'
    if r >= 57 and 2 <= c <= 93:
        return 'water'
    if in_rect(c, r, *WOOD_ZONE):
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
        if k == 'grass':
            t = random.choice(GRASS)
        elif k == 'dirt':
            t = random.choice(DIRT)
        elif k == 'wood':
            t = random.choice(WOOD)
        elif k == 'sand':
            t = random.choice(SAND)
        else:
            t = random.choice(WATER)
        ground.alpha_composite(t, (c * TS, r * TS))
ground.save(os.path.join(ART, 'map_ground.png'))


def asize(name):
    return Image.open(os.path.join(ART, name + '.png')).size


# (texture, centerX, bottomPy) -- top-down pixel coords, py grows downward
OBJECTS = [
    # 皇宫
    ('struct_hall', 768, 170),
    ('struct_temple', 1240, 184),
    ('shop_white', 560, 210),          # 太医院
    ('cabinet', 622, 208),
    ('lantern_stone', 502, 206), ('lantern_stone', 618, 206),
    # 后宫西苑
    ('shop_orange2f', 500, 352), ('inn_pink', 572, 352), ('house_brown', 640, 356),
    ('lantern_stone', 452, 348), ('lantern_stone', 668, 348),
    ('flower_rose', 476, 396), ('flower_rose', 542, 400), ('flower_sand', 606, 398),
    ('flower_sand', 470, 300), ('flower_rose', 620, 300),
    # 御花园
    ('tree_dark', 920, 260), ('blossom_pink', 1010, 240), ('blossom_white', 1070, 300),
    ('blossom_green', 940, 330), ('blossom_orange', 1040, 384), ('bush', 986, 302),
    ('tree_dark', 1090, 244), ('bush', 902, 390), ('flower_rose', 1006, 412),
    ('flower_sand', 952, 402), ('lantern_stone', 906, 306),
    # 街市
    ('shop_red1', 150, 480), ('shop_blue', 214, 480), ('shop_herb', 278, 480), ('shop_green', 342, 480),
    ('stall_wood', 400, 486), ('stall_green', 448, 486),
    ('cart_a', 118, 486), ('cart_b', 492, 488), ('banner_rack', 398, 530),
    # 校场
    ('camp_hut', 880, 560), ('forge', 810, 560), ('cookset', 950, 560),
    ('banner_rack', 845, 516), ('prop_crate', 830, 568), ('prop_crate', 918, 568),
    # 南门 / 郊野
    ('prop_torii', 760, 600),
    ('camp_hut', 560, 800),            # 驿站
    ('hut_a', 460, 806), ('hut_b', 640, 812),
    ('boat', 830, 906),
    ('cart_a', 712, 764),
    ('bridge_rail', 760, 864), ('bridge_rail', 760, 1006),
    # 花木（北/东/西缘与郊野）
    ('tree_dark', 60, 96), ('tree_dark', 124, 80), ('blossom_green', 192, 96),
    ('tree_dark', 260, 78), ('blossom_pink', 316, 124), ('blossom_white', 44, 176),
    ('tree_dark', 100, 208), ('blossom_green', 292, 196), ('tree_dark', 236, 172),
    ('blossom_white', 336, 60), ('tree_dark', 400, 90), ('bush', 210, 60),
    ('blossom_white', 536, 112), ('tree_dark', 680, 140), ('blossom_pink', 692, 224),
    ('tree_dark', 528, 232), ('tree_dark', 712, 80), ('bush', 1140, 120),
    ('tree_dark', 1200, 60), ('blossom_green', 1300, 100), ('bush', 1420, 90),
    ('tree_dark', 1470, 170), ('blossom_pink', 1440, 250), ('bush', 1480, 330),
    ('tree_dark', 24, 380), ('blossom_white', 24, 472), ('bush', 30, 300),
    ('tree_dark', 1500, 420), ('blossom_green', 1490, 520), ('tree_dark', 1508, 620),
    ('blossom_pink', 700, 700), ('tree_dark', 380, 700), ('bush', 900, 690),
    ('tree_dark', 1000, 730), ('blossom_white', 1120, 700), ('bush', 1240, 710),
    ('tree_dark', 1350, 730), ('blossom_green', 300, 760), ('tree_dark', 180, 790),
    ('blossom_orange', 1180, 800), ('tree_dark', 1420, 800), ('bush', 90, 860),
    ('tree_dark', 980, 860), ('blossom_pink', 1300, 870),
    ('bush', 100, 600), ('bush', 660, 470), ('bush', 1090, 470), ('bush', 1130, 610),
]

# (id, cx, bottomPy, bubbleChar)
NPCS = [
    ('taifu', 700, 206, '奏'),
    ('hubu', 214, 504, '奏'),
    ('nong', 310, 516, '奏'),
    ('guoshi', 1240, 214, '奏'),
    ('gongzhu', 1000, 340, '奏'),
    ('wujiang', 884, 600, '奏'),
    ('taiyi', 560, 236, '医'),
    ('gugu', 456, 374, '宫'),
    ('gufei', 500, 384, '妃'),
    ('shufei', 572, 386, '妃'),
    ('wanpin', 640, 390, '妃'),
    ('yicheng', 560, 828, '驿'),
]
PLAYER = ('player', 760, 566, '')

# ---------------------------------------------------------------- blockers
blockers = []  # (x, pyTop, w, h) top-down


def add_block(x0, py_top, x1, py_bot, inset=0):
    x0 += inset
    x1 -= inset
    py_top += inset
    py_bot -= inset
    blockers.append((x0, py_top, x1 - x0, py_bot - py_top))


NO_BLOCK_PREFIX = ('flower_', 'bridge_rail', 'banner_rack', 'boat')
for name, cx, bpy in OBJECTS:
    if any(name.startswith(p) for p in NO_BLOCK_PREFIX):
        continue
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

# water rows blocked except bridge columns
add_block(2 * TS, 57 * TS, 45 * TS, ROWS * TS)
add_block(50 * TS, 57 * TS, 93 * TS, ROWS * TS)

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
for cid, cx, bpy, _ in NPCS + [PLAYER]:
    comp.alpha_composite(shadow, (int(round(cx - 6)), int(round(bpy - 4))))
    paste('', cx, bpy, Image.open(os.path.join(ART, cid + '_down_0.png')).convert('RGBA'))

dbg = comp.convert('RGB')
d = ImageDraw.Draw(dbg)
try:
    font = ImageFont.truetype('arial.ttf', 11)
except Exception:
    font = ImageFont.load_default()
for cid, cx, bpy, _ in NPCS + [PLAYER]:
    d.text((cx - 16, bpy - 30), cid, fill=(160, 0, 0), font=font)
for (x, y, w, h) in rects:
    d.rectangle([x, y, x + w, y + h], outline=(0, 90, 255))
dbg.save(os.path.join(HERE, 'map_preview.png'))

# ---------------------------------------------------------------- campaign map
CW, CH = 1024, 768
cm = Image.open(os.path.join(ART, 'ui_paper.png')).convert('RGBA').resize((CW, CH))
cm = cm.convert('RGBA')
cd = ImageDraw.Draw(cm, 'RGBA')
try:
    sfont = ImageFont.truetype(r'C:\Windows\Fonts\simhei.ttf', 16)
    tfont = ImageFont.truetype(r'C:\Windows\Fonts\simhei.ttf', 30)
except Exception:
    sfont = tfont = ImageFont.load_default()

INK = (60, 50, 44, 255)


def blob(cx, cy, rx, ry, color, seed, blur=18):
    rnd = random.Random(seed)
    layer = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    pts = []
    n = 22
    for i in range(n):
        ang = i * 2 * math.pi / n
        rr = 1.0 + rnd.uniform(-0.22, 0.22)
        pts.append((cx + math.cos(ang) * rx * rr, cy + math.sin(ang) * ry * rr))
    ld.polygon(pts, fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    return layer


for args in [
    (512, 300, 430, 220, (108, 126, 140, 60), 7, 22),
    (380, 660, 240, 130, (74, 130, 96, 55), 8, 22),
    (860, 620, 150, 130, (58, 84, 130, 55), 9, 22),
    (512, 480, 330, 190, (168, 60, 44, 42), 10, 24),
]:
    b = blob(*args)
    cm.paste(b, (0, 0), b)
# continent outline
cont = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
cdraw = ImageDraw.Draw(cont)
pts = []
rnd = random.Random(31)
for i in range(48):
    ang = i * 2 * math.pi / 48
    rr = 1.0 + rnd.uniform(-0.08, 0.08)
    cxx, cyy = 540 + math.cos(ang) * 430 * rr, 400 + math.sin(ang) * 330 * rr
    if cyy > 620 and cxx < 700:
        cyy = 620 + (cyy - 620) * 0.4
    pts.append((cxx, cyy))
cdraw.polygon(pts, outline=(90, 76, 62, 210), width=3)
cont = cont.filter(ImageFilter.GaussianBlur(1))
cm.paste(cont, (0, 0), cont)
# rivers
for (x0, y0, x1, y1) in [(430, 240, 500, 480), (620, 250, 560, 500), (480, 520, 560, 620)]:
    cd.line([(x0, y0), (x1, y1)], fill=(96, 138, 168, 180), width=5)
# mountains marks (north)
rnd = random.Random(5)
for i in range(16):
    x = 260 + rnd.randint(0, 480)
    y = 120 + rnd.randint(0, 130)
    s = rnd.randint(8, 16)
    cd.polygon([(x - s, y + s * 0.7), (x, y - s * 0.7), (x + s, y + s * 0.7)], outline=(110, 100, 88, 160), width=2)
# waves near islands
for i in range(14):
    x = 760 + rnd.randint(0, 220)
    y = 520 + rnd.randint(0, 220)
    cd.arc([x, y, x + 26, y + 12], 200, 340, fill=(96, 138, 168, 160), width=2)
# dots (neutral ink; ownership drawn by app overlay)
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
for name, x, y, power, order in DOTS:
    cd.ellipse([x - 7, y - 7, x + 7, y + 7], fill=(90, 76, 62, 235), outline=(246, 238, 218, 255), width=2)
    cd.text((x + 12, y - 9), name, font=sfont, fill=INK)
# compass & title
cd.ellipse([CW - 130, CH - 130, CW - 50, CH - 50], outline=INK, width=2)
cd.text((CW - 90, CH - 122), '北', font=sfont, fill=INK, anchor='mm')
cd.line([(CW - 90, CH - 96), (CW - 90, CH - 62)], fill=INK, width=2)
cd.polygon([(CW - 90, CH - 112), (CW - 98, CH - 96), (CW - 82, CH - 96)], fill=(168, 48, 36, 255))
cd.rounded_rectangle([CW - 300, 28, CW - 60, 84], radius=10, fill=(168, 48, 36, 200))
cd.text((CW - 180, 56), '天下舆图', font=tfont, fill=(250, 240, 220, 255), anchor='mm')
cm.convert('RGB').save(os.path.join(ART, 'map_campaign.png'))
print('campaign map ok')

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
out.append('    static let walkableMin = CGPoint(x: 10, y: 12)')
out.append('    static let walkableMax = CGPoint(x: %d, y: %d)' % (W - 10, H - 12))
out.append('    /// 郊野巡游区域（SpriteKit 坐标系）')
out.append('    static let wilderness = CGRect(x: 64, y: %d, width: %d, height: %d)' % (H - 912, 1472 - 64, 912 - 672))
out.append('')
out.append('    static let zones: [MapZoneSpec] = [')
for name, x0, py0, x1, py1 in [
    ('后宫西苑', 448, 288, 656, 448),
    ('御花园', 896, 192, 1088, 448),
    ('太医院', 448, 128, 640, 288),
    ('观星台', 1120, 64, 1344, 288),
    ('金銮殿', 576, 64, 960, 272),
    ('街市', 96, 448, 720, 608),
    ('校场', 784, 448, 1008, 608),
    ('南门', 688, 560, 832, 672),
    ('郊野', 64, 672, 1472, 912),
]:
    out.append('        MapZoneSpec(name: "%s", rect: CGRect(x: %d, y: %d, width: %d, height: %d)),'
               % (name, x0, H - py1, x1 - x0, py1 - py0))
out.append('        MapZoneSpec(name: "皇城", rect: CGRect(x: 0, y: 0, width: %d, height: %d)),' % (W, H))
out.append('    ]')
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
print('objects=%d blockers=%d npcs=%d dots=%d' % (len(OBJECTS), len(rects), len(NPCS), len(DOTS)))
