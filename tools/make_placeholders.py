"""Draws the placeholder characters and sounds. Needs: pip install pillow numpy

It only fills in files that are missing and never replaces one that exists.
To get a placeholder back, delete the file first. It is not part of the game.
"""
import math, os, sys, wave
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SIZE = 200


def missing(path):
    """Real art must never be overwritten, so files that exist are left alone."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return not os.path.exists(path)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(int(x + (y - x) * t) for x, y in zip(a, b))


def shift(m, dx, dy):
    out = np.zeros_like(m)
    h, w = m.shape
    out[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = \
        m[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return out


class Canvas:
    """Draws flat shapes and gives each one an outline, a highlight and a shadow."""

    def __init__(self, scale=1.0, ox=0, oy=0):
        self.px = np.zeros((SIZE, SIZE, 4), np.uint8)
        self.s, self.ox, self.oy = scale, ox, oy

    def t(self, p):
        return (p[0] * self.s + self.ox, p[1] * self.s + self.oy)

    def shape(self, draw_fn, color, shade=3, outline=True, glow=False):
        img = Image.new("1", (SIZE, SIZE))
        draw_fn(ImageDraw.Draw(img))
        m = np.array(img)
        if not m.any():
            return
        if outline:
            o = m.copy()
            for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                o |= shift(m, *d)
            self.px[o & ~m] = (*mix(color, (18, 10, 28), 0.82), 255)
        self.px[m] = (*color, 255)
        if glow:
            return
        n = max(1, round(shade * self.s))
        dark = m & ~shift(m, -n, -max(1, n // 2))
        self.px[dark] = (*mix(color, (36, 18, 60), 0.42), 255)
        k = max(1, round(self.s))
        light = m & ~shift(m, k, k) & ~dark
        self.px[light] = (*mix(color, (255, 244, 224), 0.42), 255)

    def poly(self, pts, color, **kw):
        q = [self.t(p) for p in pts]
        self.shape(lambda d: d.polygon(q, fill=1), color, **kw)

    def oval(self, c, rx, ry, color, **kw):
        x, y = self.t(c)
        rx, ry = rx * self.s, ry * self.s
        self.shape(lambda d: d.ellipse((x - rx, y - ry, x + rx, y + ry), fill=1), color, **kw)

    def limb(self, a, b, wa, wb, color, **kw):
        ang = math.atan2(b[1] - a[1], b[0] - a[0]) + math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        q = [self.t(p) for p in ((a[0] + c * wa, a[1] + s * wa), (b[0] + c * wb, b[1] + s * wb),
                                 (b[0] - c * wb, b[1] - s * wb), (a[0] - c * wa, a[1] - s * wa))]
        pa, pb = self.t(a), self.t(b)

        def fn(d):
            d.polygon(q, fill=1)
            for p, w in ((pa, wa), (pb, wb)):
                w *= self.s
                d.ellipse((p[0] - w, p[1] - w, p[0] + w, p[1] + w), fill=1)
        self.shape(fn, color, **kw)

    def image(self):
        return Image.fromarray(self.px, "RGBA")


def polar(p, deg, length):
    """0 = right, 90 = down."""
    r = math.radians(deg)
    return (p[0] + math.cos(r) * length, p[1] + math.sin(r) * length)


# Angles in degrees: 0 points forward, 90 points down.
POSES = {
    "idle":   dict(dy=0, lean=2, back=(118, 80), front=(70, 25), legs=((104, 96), (72, 92)), weapon=-58),
    "attack": dict(dy=8, lean=17, back=(150, 170), front=(5, -8), legs=((140, 125), (45, 95)), weapon=-4),
    "hurt":   dict(dy=5, lean=-15, back=(140, 60), front=(115, 40), legs=((100, 80), (65, 100)), weapon=60),
}


def humanoid(cv, look, pose, breath=0.0, portrait=False):
    p = POSES[pose]
    skin, hair, main, trim, leg = (rgb(look[k]) for k in ("skin", "hair", "main", "trim", "leg"))
    kind = look["kind"]
    hip = (88, 126 + p["dy"])
    neck = (88 + p["lean"], 87 + p["dy"] + breath)
    head = (neck[0] + 3 + p["lean"] * 0.3, neck[1] - 13)
    sway = breath * 1.5 + (8 if pose == "attack" else 0)

    # cape, coat or robe behind the body
    if look.get("cape"):
        c = rgb(look["cape"])
        cv.poly([(neck[0] - 9, neck[1] + 2), (neck[0] + 5, neck[1] + 1), (hip[0] + 4, hip[1] + 20),
                 (hip[0] - 14, hip[1] + 48), (hip[0] - 22 - sway, hip[1] + 44),
                 (hip[0] - 30 - sway, hip[1] + 34)], c, shade=6)
    if look.get("long_hair"):
        cv.poly([(head[0] - 8, head[1] - 6), (head[0] + 2, head[1] - 4), (neck[0] - 4, neck[1] + 20),
                 (neck[0] - 14 - sway, neck[1] + 36), (neck[0] - 17 - sway, neck[1] + 24)], hair, shade=4)

    # back arm
    sh_b = (neck[0] - 7, neck[1] + 7)
    el_b = polar(sh_b, p["back"][0], 18)
    ha_b = polar(el_b, p["back"][1], 16)
    cv.limb(sh_b, el_b, 5, 4, mix(main, (20, 10, 40), 0.3))
    cv.limb(el_b, ha_b, 4, 3, mix(trim, (20, 10, 40), 0.3))
    cv.oval(ha_b, 3.2, 3.2, skin)

    # legs reach the same floor line in every pose
    for (a1, a2), tone in zip(p["legs"], (0.35, 0.0)):
        knee = polar((hip[0], hip[1] + 2), a1, 30)
        foot = (knee[0] + math.cos(math.radians(a2)) * 28, 186)
        col = mix(leg, (20, 10, 40), tone)
        cv.limb((hip[0], hip[1] + 2), knee, 7.5, 5.5, col)
        cv.limb(knee, foot, 5.5, 4, mix(trim, (20, 10, 40), tone + 0.15))
        cv.poly([(foot[0] - 5, 182), (foot[0] + 4, 182), (foot[0] + 12, 187), (foot[0] + 12, 190),
                 (foot[0] - 5, 190)], mix(trim, (20, 10, 40), 0.45 + tone * 0.5), shade=2)

    # torso
    w = 14 if kind == "knight" else 11
    cv.poly([(neck[0] - w, neck[1] + 4), (neck[0] - 4, neck[1] - 1), (neck[0] + 6, neck[1] - 1),
             (neck[0] + w - 1, neck[1] + 5), (hip[0] + 9, hip[1] - 10), (hip[0] + 10, hip[1] + 5),
             (hip[0] - 10, hip[1] + 5), (hip[0] - 8, hip[1] - 10)], main, shade=5)
    if look.get("skirt"):
        cv.poly([(hip[0] - 9, hip[1] - 2), (hip[0] + 9, hip[1] - 2), (hip[0] + 17, hip[1] + 42),
                 (hip[0] + 4, hip[1] + 46), (hip[0] - 17 - sway / 2, hip[1] + 42)], main, shade=7)
        cv.poly([(hip[0] + 2, hip[1] + 2), (hip[0] + 7, hip[1] + 2), (hip[0] + 11, hip[1] + 43),
                 (hip[0] + 4, hip[1] + 45)], trim, shade=2)
    elif kind == "knight":
        cv.poly([(hip[0] - 9, hip[1]), (hip[0] + 9, hip[1]), (hip[0] + 12, hip[1] + 20), (hip[0], hip[1] + 25),
                 (hip[0] - 12, hip[1] + 19)], rgb(look["cape"]), shade=4)
    cv.poly([(hip[0] - 10, hip[1] - 5), (hip[0] + 10, hip[1] - 5), (hip[0] + 10, hip[1]),
             (hip[0] - 10, hip[1])], mix(trim, (40, 20, 20), 0.35), shade=1)
    cv.oval((hip[0] + 4, hip[1] - 2.5), 2, 2, rgb("e8c96a"), shade=1)

    # head
    cv.limb((neck[0] + 1, neck[1] + 2), (head[0] - 1, head[1] + 7), 4, 4, mix(skin, (60, 20, 50), 0.25))
    cv.oval(head, 9, 11, skin, shade=3)
    hx, hy = head
    if kind == "rogue":
        cv.poly([(hx - 13, hy + 10), (hx - 13, hy - 6), (hx - 5, hy - 15), (hx + 6, hy - 13), (hx + 10, hy - 5),
                 (hx + 3, hy - 6), (hx - 2, hy + 2), (hx - 1, hy + 12)], rgb(look["cape"]), shade=4)
        cv.poly([(hx - 2, hy + 4), (hx + 9, hy + 3), (hx + 7, hy + 11), (hx - 1, hy + 12)], trim, shade=2)
        cv.poly([(hx + 2, hy - 7), (hx + 9, hy - 7), (hx + 8, hy - 2), (hx + 4, hy - 4)], hair, shade=1, outline=False)
    else:
        cv.poly([(hx - 10, hy + 6), (hx - 12, hy - 4), (hx - 7, hy - 13), (hx + 2, hy - 15), (hx + 9, hy - 11),
                 (hx + 11, hy - 3), (hx + 6, hy - 5), (hx + 1, hy - 7), (hx - 3, hy + 1), (hx - 4, hy + 8)],
                hair, shade=3)
    if kind == "mage":
        cv.poly([(hx - 17, hy - 7), (hx + 16, hy - 10), (hx + 17, hy - 7), (hx - 16, hy - 4)], main, shade=1)
        cv.poly([(hx - 10, hy - 8), (hx + 9, hy - 10), (hx + 1, hy - 24), (hx - 12 - sway / 2, hy - 33)], main, shade=5)
        cv.poly([(hx - 10, hy - 9), (hx + 9, hy - 11), (hx + 8, hy - 13), (hx - 10, hy - 12)], trim, shade=1)
    if kind == "cleric":
        cv.poly([(hx - 11, hy - 4), (hx + 9, hy - 12), (hx + 10, hy - 10), (hx - 11, hy - 1)], trim, shade=1)
    eye = rgb(look["eye"])
    ex, ey = hx + 4.5, hy + 0.5
    if portrait:
        for dx, rx in ((0, 1.5), (-5.5, 1.7)):
            if kind == "mage" or kind == "cleric" or dx == 0 or kind == "rogue":
                cv.oval((ex + dx, ey), rx, 1.7, (246, 240, 236), outline=False, glow=True)
                cv.oval((ex + dx + 0.4, ey + 0.1), 0.95, 1.5, eye, outline=False, glow=True)
                cv.oval((ex + dx + 0.5, ey + 0.3), 0.45, 0.8, (24, 12, 32), outline=False, glow=True)
            else:
                cv.oval((ex + dx, ey), rx, 1.7, (246, 240, 236), outline=False, glow=True)
                cv.oval((ex + dx + 0.4, ey + 0.1), 0.95, 1.5, eye, outline=False, glow=True)
            cv.poly([(ex + dx - 2, ey - 2.4), (ex + dx + 2, ey - 2.2), (ex + dx + 2, ey - 1.7),
                     (ex + dx - 2, ey - 1.8)], mix(hair, (20, 10, 30), 0.6), outline=False, glow=True)
        if kind != "rogue":
            cv.poly([(hx + 1.5, hy + 6.2), (hx + 5, hy + 6), (hx + 5, hy + 6.6), (hx + 1.5, hy + 6.8)],
                    mix(skin, (120, 30, 50), 0.6), outline=False, glow=True)
    else:
        for dx in (0, -5):
            cv.poly([(ex + dx, ey - 1), (ex + dx + 1, ey - 1), (ex + dx + 1, ey + 1), (ex + dx, ey + 1)],
                    mix(eye, (20, 10, 30), 0.35), outline=False, glow=True)

    # front arm and weapon
    sh = (neck[0] + 5, neck[1] + 8)
    el = polar(sh, p["front"][0], 18)
    ha = polar(el, p["front"][1], 17)
    wa = p["weapon"]
    if not portrait:
        weapon(cv, kind, ha, wa, look, pose)
    cv.limb(sh, el, 5.5, 4.5, main)
    cv.limb(el, ha, 4.5, 3.5, trim)
    if kind == "knight":
        cv.oval((sh[0] - 1, sh[1] - 1), 8, 7, trim, shade=3)
        cv.oval((sh_b[0] - 3, sh_b[1] - 2), 6, 5, mix(trim, (20, 10, 40), 0.15), shade=2)
    cv.oval(ha, 3.4, 3.4, skin if kind != "knight" else trim, shade=1)
    if look.get("long_scarf"):
        cv.poly([(neck[0] - 8, neck[1] - 2), (neck[0] + 9, neck[1] - 3), (neck[0] + 9, neck[1] + 4),
                 (neck[0] - 7, neck[1] + 5)], rgb(look["long_scarf"]), shade=2)


def weapon(cv, kind, ha, ang, look, pose):
    glow = rgb(look["eye"])
    if kind == "knight":
        hilt, guard_ = polar(ha, ang + 180, 7), polar(ha, ang, 6)
        tip = polar(ha, ang, 62)
        cv.limb(hilt, guard_, 1.6, 1.6, rgb("6b4a35"), shade=1)
        cv.limb(guard_, polar(ha, ang, 54), 3.2, 2.8, rgb("c9d2dc"), shade=2)
        cv.limb(polar(ha, ang, 54), tip, 2.6, 0.4, rgb("c9d2dc"), shade=1)
        cv.limb(polar(guard_, ang + 90, 8), polar(guard_, ang - 90, 8), 1.8, 1.8, rgb("d8aa4c"), shade=1)
    elif kind == "mage":
        ang = ang if pose != "idle" else -80
        top = polar(ha, ang, 48)
        cv.limb(polar(ha, ang + 180, 44 if pose == "idle" else 30), top, 1.8, 2, rgb("7a5236"), shade=1)
        cv.oval(top, 7, 7, rgb("d8aa4c"), shade=2)
        cv.oval(top, 4.5, 4.5, glow, shade=1)
    elif kind == "rogue":
        a = ang if pose != "idle" else 20
        pts = [polar(ha, a + o, r) for o, r in ((-100, 34), (-70, 27), (-35, 14), (0, 8), (35, 14), (70, 27), (100, 34))]
        for u, v in zip(pts, pts[1:]):
            cv.limb(u, v, 1.8, 1.8, rgb("8a5a3a"), shade=1)
        q = [cv.t(pts[0]), cv.t(polar(ha, a + 180, 14 if pose == "attack" else 6)), cv.t(pts[-1])]
        cv.shape(lambda d: d.line(q, fill=1), rgb("e8e0d0"), outline=False, glow=True)
    elif kind == "cleric":
        a = 90
        c = polar(ha, a, 15)
        cv.limb(ha, polar(ha, a, 7), 1, 1, rgb("d8aa4c"), shade=1)
        cv.poly([(c[0] - 6, c[1] - 7), (c[0] + 6, c[1] - 7), (c[0] + 8, c[1] + 7), (c[0] - 8, c[1] + 7)], rgb("d8aa4c"), shade=2)
        cv.oval(c, 4, 5, rgb("fff6c0"), outline=False, glow=True)


PARTY = {
    "kael": dict(kind="knight", skin="e8b796", hair="5a3528", main="7d8796", trim="aeb7c4", leg="4b5160", cape="a63445", eye="5b8fd0"),
    "mira": dict(kind="mage", skin="f0cdb4", hair="8c2f58", main="23806a", trim="d9a27c", leg="6a4a58", skirt=True, long_hair=True, eye="c04be0"),
    "rook": dict(kind="rogue", skin="c98f6b", hair="d8d2c8", main="4a4468", trim="33304a", leg="3b3448", cape="5d4a9c", eye="e0b040"),
    "sera": dict(kind="cleric", skin="8a5a44", hair="e9e2d6", main="e6dcc8", trim="cf9a3c", leg="8a7a6c", cape="b7773a", skirt=True, long_hair=True, eye="e0a030"),
}


def hound(cv, pose, breath=0.0):
    """Enemies face left."""
    fur, dark, ember = rgb("6e3a30"), rgb("3f2430"), rgb("ff8a3c")
    lunge = {"idle": 0, "attack": -16, "hurt": 10}[pose]
    up = {"idle": 0, "attack": -12, "hurt": 6}[pose] + breath
    body = (108 + lunge / 2, 140 + up)
    head = (62 + lunge, 118 + up + (8 if pose == "attack" else 0))
    cv.poly([(148, 132 + up), (178, 108 + up), (186, 116 + up), (166, 128 + up), (152, 146 + up)], dark, shade=4)
    for x, tone in ((84, .5), (140, .5), (74, 0), (148, 0)):
        k = (x + (6 if x > 100 else -2) + lunge / 3, 164 + up / 2)
        f = (x + lunge * (1.2 if x < 100 else 0), 186)
        col = mix(fur, (20, 10, 30), tone)
        cv.limb((x + lunge / 3, 142 + up), k, 9, 6, col)
        cv.limb(k, f, 6, 4, col)
        cv.poly([(f[0] - 9, 185), (f[0] + 4, 183), (f[0] + 5, 190), (f[0] - 11, 190)], mix(dark, (0, 0, 0), tone / 2), shade=1)
    cv.oval(body, 46, 21, fur, shade=7)
    cv.oval((82 + lunge * .6, 134 + up), 25, 24, fur, shade=6)
    for i in range(7):
        x = 74 + i * 12 + lunge * .5
        cv.poly([(x, 122 + up + abs(i - 2)), (x + 12, 122 + up + abs(i - 2)), (x + 12, 104 + up + i * 2 - breath * (i % 2) * 3)],
                ember if i % 2 else rgb("d05a2c"), shade=2)
    hx, hy = head
    cv.poly([(hx + 6, hy - 10), (hx + 18, hy - 34), (hx + 22, hy - 6)], dark, shade=3)
    cv.oval((hx + 6, hy), 18, 16, fur, shade=4)
    jaw = 12 if pose == "attack" else 4
    cv.poly([(hx - 6, hy + 4), (hx - 30, hy + 5 + jaw), (hx - 26, hy + 10 + jaw), (hx + 6, hy + 15)], dark, shade=2)
    cv.poly([(hx, hy - 10), (hx - 30, hy - 2), (hx - 33, hy + 4), (hx - 4, hy + 8)], fur, shade=3)
    for i in range(3):
        cv.poly([(hx - 28 + i * 8, hy + 4), (hx - 23 + i * 8, hy + 4), (hx - 26 + i * 8, hy + 10)], (240, 230, 214), shade=1, outline=False)
    cv.oval((hx - 5, hy - 3), 2.6, 2, ember, outline=False, glow=True)
    cv.oval((hx - 32, hy), 2.6, 2.4, (24, 14, 24), outline=False, glow=True)


def bone_knight(cv, pose, breath=0.0):
    bone, steel, rust, cloth = rgb("d6cfb8"), rgb("6d7684"), rgb("8a5a44"), rgb("3f4a5e")
    lean = {"idle": -3, "attack": -20, "hurt": 14}[pose]
    dy = {"idle": 0, "attack": 8, "hurt": 5}[pose]
    hip, neck = (106, 122 + dy), (106 + lean, 72 + dy + breath)
    cv.poly([(neck[0] + 16, neck[1] + 2), (hip[0] + 34 + breath * 2, hip[1] + 46), (hip[0] + 20, hip[1] + 40),
             (hip[0] + 12, hip[1] + 52), (hip[0], hip[1])], cloth, shade=7)
    for kx, fx, tone in ((118, 126, .4), (92, 86 + (lean if lean < -10 else 0), 0)):
        cv.limb(hip, (kx, 154 + dy / 2), 8, 6, mix(steel, (20, 10, 40), tone))
        cv.limb((kx, 154 + dy / 2), (fx, 185), 6, 5, mix(bone, (20, 10, 40), tone))
        cv.poly([(fx - 14, 187), (fx + 6, 180), (fx + 7, 190), (fx - 14, 190)], mix(steel, (20, 10, 40), tone), shade=2)
    # sword arm (far side)
    sh = (neck[0] + 14, neck[1] + 10)
    ea, ha_a, wa = {"idle": (70, 120, -115), "attack": (175, 185, 172), "hurt": (60, 40, 60)}[pose]
    el = polar(sh, ea, 24)
    ha = polar(el, ha_a, 22)
    cv.limb(polar(ha, wa, 6), polar(ha, wa, 66), 5, 4, rgb("8f949c"), shade=3)
    cv.limb(polar(ha, wa, 66), polar(ha, wa, 78), 4, 0.5, rgb("8f949c"), shade=1)
    g = polar(ha, wa, 6)
    cv.limb(polar(g, wa + 90, 10), polar(g, wa - 90, 10), 2.2, 2.2, rust, shade=1)
    cv.poly([(neck[0] - 20, neck[1] + 6), (neck[0], neck[1]), (neck[0] + 20, neck[1] + 6), (hip[0] + 13, hip[1] - 8),
             (hip[0] + 12, hip[1] + 6), (hip[0] - 12, hip[1] + 6), (hip[0] - 12, hip[1] - 8)], steel, shade=7)
    for i in range(3):
        y = neck[1] + 18 + i * 8
        cv.poly([(neck[0] - 12 + i, y), (neck[0] + 9 - i, y), (neck[0] + 8 - i, y + 3), (neck[0] - 11 + i, y + 3)], bone, shade=1)
    cv.limb(sh, el, 7, 5, steel)
    cv.limb(el, ha, 4, 4, bone)
    cv.oval((sh[0], sh[1] - 3), 11, 9, steel, shade=4)
    hx, hy = neck[0] - 4, neck[1] - 14
    cv.oval((hx, hy), 12, 13, bone, shade=4)
    cv.poly([(hx - 10, hy + 6), (hx + 4, hy + 8), (hx + 3, hy + 16), (hx - 8, hy + 15)], bone, shade=2)
    cv.poly([(hx - 14, hy - 3), (hx - 11, hy - 15), (hx + 2, hy - 20), (hx + 14, hy - 12), (hx + 15, hy + 9), (hx + 6, hy + 9),
             (hx + 4, hy - 3)], steel, shade=4)
    cv.poly([(hx, hy - 18), (hx + 12, hy - 34), (hx + 26 + breath * 2, hy - 26), (hx + 14, hy - 12)], rgb("7a2f3c"), shade=4)
    cv.oval((hx - 7, hy + 1), 3.4, 3.2, (24, 14, 34), outline=False, glow=True)
    cv.oval((hx - 7, hy + 1), 1.4, 1.4, rgb("7fe0ff"), outline=False, glow=True)
    # shield (near side)
    sx, sy = (neck[0] - 24, neck[1] + 34) if pose != "hurt" else (neck[0] - 14, neck[1] + 48)
    cv.poly([(sx - 15, sy - 24), (sx + 15, sy - 24), (sx + 15, sy + 8), (sx, sy + 30), (sx - 15, sy + 8)], rust, shade=6)
    cv.poly([(sx - 2, sy - 20), (sx + 2, sy - 20), (sx + 2, sy + 22), (sx - 2, sy + 22)], steel, shade=1)
    cv.oval((sx, sy - 4), 6, 6, steel, shade=2)


def wisp(cv, pose, breath=0.0):
    veil, core, eye = rgb("5a44a8"), rgb("8f78ea"), rgb("e9d8ff")
    off = {"idle": 0, "attack": -14, "hurt": 12}[pose]
    y = breath * 3
    c = (102 + off, 92 + y)
    for i, (dx, l) in enumerate(((-20, 58), (-8, 78), (6, 88), (18, 70), (28, 50))):
        w = math.sin(i * 1.7 + breath * 2) * 7
        cv.poly([(c[0] + dx - 9, c[1] + 14), (c[0] + dx + 9, c[1] + 14), (c[0] + dx * 1.3 + w - off * .6 + 4, c[1] + l),
                 (c[0] + dx * 1.3 + w - off * .6, c[1] + l)], mix(veil, (20, 10, 40), .15 * (i % 2)), shade=4)
    cv.oval(c, 31, 33, veil, shade=8)
    cv.poly([(c[0] - 22, c[1] - 20), (c[0] - 34, c[1] - 48 - breath * 3), (c[0] - 4, c[1] - 30)], veil, shade=4)
    cv.poly([(c[0] + 22, c[1] - 20), (c[0] + 30, c[1] - 46 + breath * 3), (c[0] + 4, c[1] - 30)], veil, shade=4)
    cv.oval((c[0] - 6, c[1] + 2), 21, 22, rgb("241640"), shade=2)
    for dx in (-15, 3):
        h = 3 if pose == "hurt" else 6
        cv.oval((c[0] + dx, c[1] - 2), 3.6, h, eye, outline=False, glow=True)
    cv.oval((c[0] - 6, c[1] + 14), 5, 6 if pose == "attack" else 1.6, core, outline=False, glow=True)
    for a in (-1, 1):
        h = (c[0] - 30 + a * 14 - (20 if pose == "attack" else 0), c[1] + 26 + a * 4 - breath * 3)
        cv.oval(h, 6, 5, core, shade=2)
        for f in range(3):
            cv.limb(h, (h[0] - 9, h[1] + f * 5 - 2), 1.8, .7, core, shade=1)


ENEMIES = {"ash_hound": hound, "bone_knight": bone_knight, "gloom_wisp": wisp}


def sheet(frames, path):
    out = Image.new("RGBA", (SIZE * len(frames), SIZE))
    for i, f in enumerate(frames):
        out.paste(f, (i * SIZE, 0))
    if missing(path):
        out.save(path)


def draw_all():
    breaths = [0, 0.8, 1.6, 0.8]
    for name, look in PARTY.items():
        base = os.path.join(ROOT, "art", "characters", name)
        for pose in POSES:
            frames = []
            for b in (breaths if pose == "idle" else [0]):
                cv = Canvas()
                humanoid(cv, look, pose, b)
                frames.append(cv.image())
            sheet(frames, os.path.join(base, pose + ".png"))
        cv = Canvas(3.1, -188, -128)
        humanoid(cv, look, "idle", 0, portrait=True)
        sheet([cv.image()], os.path.join(base, "portrait.png"))
        if name == "kael":
            icon = Image.new("RGBA", (128, 128), (58, 40, 80, 255))
            face = cv.image().crop((40, 50, 168, 178))
            icon.paste(face, (0, 0), face)
            path = os.path.join(ROOT, "art", "icon.png")
            if missing(path):
                icon.save(path)
    for name, fn in ENEMIES.items():
        for pose in POSES:
            frames = []
            for b in (breaths if pose == "idle" else [0]):
                cv = Canvas()
                fn(cv, pose, b)
                frames.append(cv.image())
            sheet(frames, os.path.join(ROOT, "art", "enemies", name, pose + ".png"))


def background():
    w, h, floor = 960, 540, 268
    px = np.zeros((h, w, 3), float)
    y, x = np.mgrid[0:h, 0:w]
    # wall of big stones
    row = y // 34
    bx = (x + (row % 2) * 38) % 76
    seed = np.sin(row * 12.9 + ((x + (row % 2) * 38) // 76) * 78.2) * 43758.5
    tone = (seed - np.floor(seed)) * 7
    wall = np.stack([40 + tone, 32 + tone, 58 + tone], -1)
    wall[(bx < 2) | (y % 34 < 2)] = (24, 18, 38)
    wall[(bx == 2) | (y % 34 == 2)] += 10
    px[:] = wall
    # floor tiles in perspective
    depth = np.maximum(1, y - floor + 24)
    fx = (x - w / 2) / depth * 60
    fz = 5200 / depth
    f = np.stack([58 + depth * .09, 46 + depth * .07, 68 + depth * .06], -1)
    check = ((np.floor(fx / 46) + np.floor(fz / 13)) % 2)[..., None] * 5
    f = f + check
    f[(np.abs(fx % 46) < 60 * 1.4 / depth) | (np.abs(fz % 13) < 5200 * 1.2 / depth ** 2)] = (34, 26, 48)
    px[floor:] = f[floor:]
    px[floor - 10:floor] = (54, 44, 72)
    px[floor - 10] = (84, 70, 100)
    px[floor - 1] = (20, 14, 32)
    lights = [(190, 120), (480, 104), (770, 120)]
    # pillars
    for cx in (70, 335, 625, 890):
        for dx in range(-27, 28):
            c = 1 - ((dx + 9) / 40) ** 2
            px[0:floor + 6, cx + dx] = np.array((70, 58, 92)) * (0.42 + 0.62 * c)
        px[floor - 14:floor + 10, cx - 34:cx + 35] = (62, 50, 82)
        px[floor - 14:floor - 12, cx - 34:cx + 35] = (100, 84, 118)
        px[floor + 8:floor + 10, cx - 34:cx + 35] = (28, 20, 40)
        px[30:33, cx - 27:cx + 28] = (34, 26, 48)
    # stepped torchlight keeps the pixel art look
    glow = np.zeros((h, w))
    for lx, ly in lights:
        glow += np.exp(-(((x - lx) / 150) ** 2 + ((y - ly) / 130) ** 2))
    glow = np.floor(np.clip(glow, 0, 1) * 7) / 7
    px += glow[..., None] * np.array((92, 48, 14))
    img = Image.fromarray(np.clip(px, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(img)
    for lx, ly in lights:
        d.polygon([(lx - 9, ly + 12), (lx + 9, ly + 12), (lx + 4, ly + 36), (lx - 4, ly + 36)], fill=(44, 32, 44))
        d.polygon([(lx - 9, ly + 12), (lx + 1, ly - 22), (lx + 9, ly + 12)], fill=(232, 98, 40))
        d.polygon([(lx - 5, ly + 12), (lx + 1, ly - 8), (lx + 6, ly + 12)], fill=(255, 206, 96))
    path = os.path.join(ROOT, "art", "backgrounds", "dungeon.png")
    if missing(path):
        img.save(path)


def icons():
    """Rough 16x16 symbols and the 48x48 frame behind menus and cards."""
    def save(name, color, draw_fn, size=16):
        img = Image.new("RGBA", (size, size))
        draw_fn(ImageDraw.Draw(img), rgb(color), mix(rgb(color), (255, 255, 255), .5), mix(rgb(color), (18, 10, 28), .75))
        path = os.path.join(ROOT, "art", "ui", name + ".png")
        if missing(path):
            img.save(path)

    def poly(*shapes):
        def fn(d, c, l, k):
            tone = {"c": c, "l": l, "k": k}
            for t, pts in shapes:
                d.polygon(pts, fill=tone[t], outline=k)
        return fn

    save("elements/blade", "d8dee9", poly(("c", [(14, 1), (14, 4), (6, 11), (4, 9), (11, 1)]), ("l", [(2, 8), (7, 13), (5, 14), (1, 10)]), ("c", [(1, 14), (4, 11), (4, 14)])))
    save("elements/pierce", "e6c07b", poly(("c", [(1, 13), (11, 3), (12, 5), (3, 14)]), ("l", [(8, 1), (14, 1), (14, 7)])))
    save("elements/fire", "ff8a4c", poly(("c", [(8, 0), (12, 6), (13, 11), (10, 15), (5, 15), (2, 11), (3, 6), (5, 8)]), ("l", [(8, 8), (10, 12), (8, 14), (6, 12)])))
    save("elements/frost", "7fd4ff", poly(("c", [(8, 0), (12, 8), (8, 15), (4, 8)]), ("l", [(8, 4), (9, 8), (8, 11), (7, 8)])))
    save("elements/light", "fff2a8", poly(("c", [(8, 0), (10, 6), (15, 8), (10, 10), (8, 15), (6, 10), (1, 8), (6, 6)]), ("l", [(8, 6), (10, 8), (8, 10), (6, 8)])))
    save("elements/shadow", "b48cff", poly(("c", [(10, 1), (6, 2), (3, 5), (2, 9), (5, 13), (9, 15), (13, 13), (8, 10), (7, 6)])))
    save("crown", "ffd166", poly(("c", [(2, 13), (1, 4), (5, 8), (8, 2), (11, 8), (15, 4), (14, 13)])))
    save("shield", "5aa9e6", poly(("c", [(2, 2), (8, 1), (14, 2), (13, 10), (8, 15), (3, 10)]), ("l", [(5, 4), (8, 4), (8, 11), (5, 8)])))
    save("heal", "5fd38d", poly(("c", [(6, 2), (10, 2), (10, 6), (14, 6), (14, 10), (10, 10), (10, 14), (6, 14), (6, 10), (2, 10), (2, 6), (6, 6)])))
    save("stun", "ffd166", poly(("c", [(8, 1), (10, 6), (15, 6), (11, 9), (13, 14), (8, 11), (3, 14), (5, 9), (1, 6), (6, 6)])))
    save("finisher", "ff5a5f", poly(("c", [(1, 1), (4, 1), (15, 12), (12, 15)]), ("l", [(15, 1), (12, 1), (1, 12), (4, 15)])))
    save("stop", "a99fb8", poly(("c", [(3, 1), (8, 6), (13, 1), (15, 3), (10, 8), (15, 13), (13, 15), (8, 10), (3, 15), (1, 13), (6, 8), (1, 3)])))
    save("cursor", "ffd166", poly(("c", [(2, 3), (14, 3), (8, 14)])))

    def panel(d, c, l, k):
        d.rounded_rectangle((0, 0, 47, 47), 5, fill=(23, 16, 34, 232), outline=(12, 8, 18, 255))
        d.rounded_rectangle((1, 1, 46, 46), 4, outline=(92, 74, 104, 255))
    save("panel", "5c4a68", panel, 48)


def sound(name, seconds, fn, volume=0.5):
    rate = 22050
    t = np.arange(int(rate * seconds)) / rate
    data = np.clip(fn(t) * volume, -1, 1) * np.minimum(1, (seconds - t) / 0.02)
    path = os.path.join(ROOT, "audio", name + ".wav")
    if not missing(path):
        return
    with wave.open(path, "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(rate)
        w.writeframes((data * 32767).astype("<i2").tobytes())


def sweep(t, a, b, length):
    return np.sin(2 * np.pi * (a * t + (b - a) * t * t / (2 * length)))


def make_sounds():
    noise = np.random.default_rng(1).uniform(-1, 1, 44100)
    n = lambda t: noise[:len(t)]
    low = lambda t: np.convolve(n(t), np.ones(12) / 12, "same") * 2
    sound("select", .05, lambda t: np.sign(np.sin(2 * np.pi * 660 * t)) * np.exp(-t * 60), .18)
    sound("confirm", .11, lambda t: np.sign(np.sin(2 * np.pi * np.where(t < .04, 520, 780) * t)) * np.exp(-t * 25), .2)
    sound("hit", .2, lambda t: low(t) * np.exp(-t * 28) + sweep(t, 190, 50, .2) * np.exp(-t * 18), .55)
    sound("weak", .45, lambda t: low(t) * np.exp(-t * 16) + sweep(t, 260, 40, .45) * np.exp(-t * 9)
          + .4 * np.sin(2 * np.pi * 1320 * t) * np.exp(-t * 12), .6)
    sound("pass", .28, lambda t: sweep(t, 420, 1250, .28) * np.exp(-t * 7) + .3 * n(t) * np.exp(-t * 20), .35)
    sound("dodge", .22, lambda t: n(t) * np.sin(np.pi * t / .22) ** 2 * .5 + .5 * sweep(t, 700, 1500, .22) * np.exp(-t * 9), .4)
    sound("block", .3, lambda t: sum(np.sin(2 * np.pi * f * t) for f in (610, 987, 1530)) / 3 * np.exp(-t * 15) + low(t) * np.exp(-t * 45), .6)
    sound("warn", .16, lambda t: np.sin(2 * np.pi * 880 * t) * np.exp(-t * 18), .3)
    sound("heal", .5, lambda t: sum(np.sin(2 * np.pi * f * t) * (t > d) * np.exp(-np.maximum(t - d, 0) * 8)
                                      for f, d in ((523, 0), (659, .08), (784, .16))) / 2, .4)
    sound("death", 1.5, lambda t: (np.sin(2 * np.pi * 98 * t) + .6 * np.sin(2 * np.pi * 116.5 * t)
                                    + .4 * np.sin(2 * np.pi * 196 * t)) / 1.6 * np.exp(-t * 2.4), .7)


if __name__ == "__main__":
    # Name parts to redraw only those: python tools/make_placeholders.py icons sounds
    parts = {"fighters": draw_all, "background": background, "icons": icons, "sounds": make_sounds}
    for part in sys.argv[1:] or parts:
        parts[part]()
