"""Build 13 guofeng characters (32x32, 4-dir x 4-frame walk) from the Guofeng Tea House
hanfu scholar / maiden base frames by palette-swapping their clothes.

Usage:  python Tools/make_characters.py
Inputs : Tools/source_chars/(scholar|maiden)_walk_{dir}_{1..4}.png  (32x32, CC0-free pack)
Outputs: ZhenDeKPI/Resources/Art/{key}_{dir}_{i}.png, face_{key}.png, shadow.png
         Tools/chars_preview.png
"""
from PIL import Image, ImageDraw, ImageFilter
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(HERE, 'source_chars')
ART = os.path.join(ROOT, 'ZhenDeKPI', 'Resources', 'Art')

DIRS = ['down', 'up', 'left', 'right']

# ---------------------------------------------------------------- base palettes
# scholar anchors (exact RGB -> meaning)
S_ROBE = (114, 166, 150)      # robe main
S_ROBE_SH = (70, 114, 104)    # robe shade
S_ROBE_HI = (216, 240, 228)   # collar / hat crown highlight
S_LOWER = (68, 84, 108)       # lower robe (sleeve/pants)
S_LOWER_SH = (42, 52, 68)     # lower robe shade
S_BELT = (218, 154, 54)       # gold belt / stripe
S_HAIR = (38, 34, 44)         # hair + hat
S_HAIR_SH = (70, 64, 82)      # hat highlight

# maiden anchors
M_SKIRT = (224, 116, 140)     # skirt main
M_SKIRT_SH = (176, 72, 98)    # skirt shade
M_SKIRT_AC = (200, 56, 52)    # center panel / ribbon
M_TOP = (244, 238, 224)       # top main
M_TOP_SH = (186, 174, 152)    # top shade
M_TOP_HI = (255, 252, 245)    # white highlight (also shoes)
M_WAIST = (248, 204, 96)      # waistband gold
M_HAIR = (38, 34, 44)
M_HAIR_SH = (70, 64, 82)


def scholar(robe, robe_sh, robe_hi, lower, lower_sh, belt=None, hair=None, hair_sh=None):
    m = {
        S_ROBE: robe,
        S_ROBE_SH: robe_sh,
        S_ROBE_HI: robe_hi,
        S_LOWER: lower,
        S_LOWER_SH: lower_sh,
    }
    if belt:
        m[S_BELT] = belt
    if hair:
        m[S_HAIR] = hair
    if hair_sh:
        m[S_HAIR_SH] = hair_sh
    return m


def maiden(skirt, skirt_sh, accent, top=None, top_sh=None, top_hi=None, waist=None,
           hair=None, hair_sh=None):
    m = {
        M_SKIRT: skirt,
        M_SKIRT_SH: skirt_sh,
        M_SKIRT_AC: accent,
    }
    if top:
        m[M_TOP] = top
    if top_sh:
        m[M_TOP_SH] = top_sh
    if top_hi:
        m[M_TOP_HI] = top_hi
    if waist:
        m[M_WAIST] = waist
    if hair:
        m[M_HAIR] = hair
    if hair_sh:
        m[M_HAIR_SH] = hair_sh
    return m


# key -> (base, mapping)
CHARS = {
    # 皇帝：玄色龙袍 + 金冠金领金带
    'player': ('scholar', scholar((40, 46, 88), (24, 28, 58), (242, 209, 124), (28, 32, 64), (16, 18, 38))),
    # 太傅：紫袍银发
    'taifu': ('scholar', scholar((91, 79, 138), (61, 52, 99), (205, 184, 232), (47, 42, 74), (31, 27, 51),
                                 hair=(207, 203, 196), hair_sh=(160, 156, 150))),
    # 户部尚书：青袍
    'hubu': ('scholar', scholar((63, 122, 82), (43, 87, 58), (159, 212, 168), (37, 66, 51), (26, 47, 36))),
    # 司农：赭袍
    'nong': ('scholar', scholar((154, 122, 60), (111, 87, 41), (216, 187, 122), (90, 68, 38), (61, 47, 27))),
    # 国师：月白道袍
    'guoshi': ('scholar', scholar((204, 214, 232), (152, 168, 200), (255, 255, 255), (74, 90, 126), (51, 64, 92))),
    # 大将军：赤甲金带
    'wujiang': ('scholar', scholar((160, 44, 40), (110, 28, 28), (232, 176, 106), (58, 58, 72), (38, 38, 47),
                                   belt=(240, 196, 92))),
    # 驿丞：褐袍
    'yicheng': ('scholar', scholar((163, 91, 58), (122, 64, 41), (224, 176, 136), (74, 58, 48), (50, 38, 31))),
    # 太医令：青白医袍
    'taiyi': ('scholar', scholar((127, 168, 176), (91, 130, 138), (226, 244, 244), (70, 96, 104), (48, 68, 75))),
    # 长公主：金裙
    'gongzhu': ('maiden', maiden((240, 194, 78), (194, 145, 44), (200, 56, 52), top=(255, 246, 220),
                                top_sh=(214, 196, 160))),
    # 贵妃：绯裙金缘
    'gufei': ('maiden', maiden((192, 47, 58), (138, 30, 42), (242, 201, 76), top=(253, 241, 220),
                              top_sh=(214, 190, 160))),
    # 淑妃：紫裙
    'shufei': ('maiden', maiden((143, 116, 196), (102, 80, 154), (232, 194, 90), top=(248, 240, 255),
                               top_sh=(198, 188, 214), waist=(236, 208, 132))),
    # 婉嫔：碧裙
    'wanpin': ('maiden', maiden((99, 179, 148), (67, 133, 108), (242, 210, 122), top=(244, 251, 243),
                               top_sh=(190, 204, 192))),
    # 掌事姑姑：黛青宫装 + 银发
    'gugu': ('maiden', maiden((79, 122, 130), (54, 88, 96), (201, 194, 176), top=(227, 223, 210),
                             top_sh=(172, 168, 154), waist=(196, 204, 210),
                             hair=(110, 106, 114), hair_sh=(140, 136, 144))),
}

# Only pixels with full-ish alpha get remapped; soft shadow / AA fringes keep their alpha.
ALPHA_MIN = 150
MAX_DIST2 = 480


def recolor(im, mapping):
    src = list(mapping.keys())
    dst = [mapping[k] for k in src]
    out = Image.new('RGBA', im.size)
    sp = im.load()
    op = out.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = sp[x, y]
            if a == 0:
                op[x, y] = (0, 0, 0, 0)
                continue
            if a < ALPHA_MIN:
                op[x, y] = (r, g, b, a)
                continue
            best = -1
            bd = 1e9
            for i, (sr, sg, sb) in enumerate(src):
                d = (r - sr) ** 2 + (g - sg) ** 2 + (b - sb) ** 2
                if d < bd:
                    bd = d
                    best = i
            if bd <= MAX_DIST2 and best >= 0:
                nr, ng, nb = dst[best]
                op[x, y] = (nr, ng, nb, a)
            else:
                op[x, y] = (r, g, b, a)
    return out


def make_face(frame):
    """Crop the head from the down-facing idle frame and upscale 5x -> 100x100 face."""
    crop = frame.crop((6, 0, 26, 20))
    return crop.resize((100, 100), Image.NEAREST)


def make_shadow():
    w, h = 26, 12
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            dx = (x - (w - 1) / 2) / (w / 2)
            dy = (y - (h - 1) / 2) / (h / 2)
            d = dx * dx + dy * dy
            if d <= 1.0:
                a = int(120 * (1.0 - d * 0.55))
                px[x, y] = (24, 18, 16, a)
    return im


def main():
    os.makedirs(ART, exist_ok=True)
    # remove previous generated character frames + faces (old 16px ninja set)
    for fn in os.listdir(ART):
        if fn.startswith('face_') or fn == 'shadow.png':
            os.remove(os.path.join(ART, fn))
            continue
        base = fn[:-4] if fn.endswith('.png') else ''
        parts = base.split('_')
        if len(parts) == 3 and parts[0] in CHARS and parts[1] in DIRS and parts[2].isdigit():
            os.remove(os.path.join(ART, fn))

    cache = {}
    for key, (base, mapping) in CHARS.items():
        for d in DIRS:
            for i in range(4):
                src_path = os.path.join(SRC, '%s_walk_%s_%d.png' % (base, d, i + 1))
                if src_path not in cache:
                    cache[src_path] = Image.open(src_path).convert('RGBA')
                out = recolor(cache[src_path], mapping)
                out.save(os.path.join(ART, '%s_%s_%d.png' % (key, d, i)))
        down0 = Image.open(os.path.join(ART, '%s_down_0.png' % key)).convert('RGBA')
        make_face(down0).save(os.path.join(ART, 'face_%s.png' % key))

    make_shadow().save(os.path.join(ART, 'shadow.png'))

    # preview sheet: all 13 down-facing figures at 4x on a slate-green backdrop
    order = list(CHARS.keys())
    S = 4
    cell = 32 * S + 18
    cols = 7
    rows = (len(order) + cols - 1) // cols
    sheet = Image.new('RGBA', (cols * cell, rows * (cell + 16)), (58, 74, 62, 255))
    d = ImageDraw.Draw(sheet)
    for i, key in enumerate(order):
        im = Image.open(os.path.join(ART, '%s_down_0.png' % key)).convert('RGBA').resize((32 * S, 32 * S), Image.NEAREST)
        x = (i % cols) * cell + 9
        y = (i // cols) * (cell + 16) + 4
        sheet.alpha_composite(im, (x, y))
        d.text((x, y + 32 * S + 2), key, fill=(255, 255, 255, 255))
    sheet.save(os.path.join(HERE, 'chars_preview.png'))
    print('characters=%d' % len(CHARS))


if __name__ == '__main__':
    main()
