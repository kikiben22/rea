# -*- coding: utf-8 -*-
"""Génère logo_reamonitor.png en utilisant Pillow uniquement."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math, os

DIR   = os.path.dirname(os.path.abspath(__file__))
SCALE = 4          # rendu 4x puis réduction = anti-aliasing
W0, H0 = 320, 100  # taille finale en px
W,  H  = W0*SCALE, H0*SCALE

CYAN  = (0, 191, 255)
WHITE = (255, 255, 255)
BG    = (8,  12,  24)
MUTED = (74, 106, 138)

# ─── Canvas principal ────────────────────────────────────────────────────────
canvas = Image.new("RGBA", (W, H), (0,0,0,0))
d = ImageDraw.Draw(canvas)

# Fond arrondi
def rr(draw, xy, r, fill, alpha=255):
    x0,y0,x1,y1 = xy
    c = (*fill, alpha)
    draw.rectangle([x0+r,y0, x1-r,y1], fill=c)
    draw.rectangle([x0,y0+r, x1,y1-r], fill=c)
    for cx_,cy_ in [(x0+r,y0+r),(x1-r,y0+r),(x0+r,y1-r),(x1-r,y1-r)]:
        draw.ellipse([cx_-r,cy_-r, cx_+r,cy_+r], fill=c)

rr(d, [0,0,W-1,H-1], 32*SCALE, BG)

# Bordure
def rr_outline(draw, xy, r, color, width, alpha=255):
    from PIL import ImageDraw as _ID
    x0,y0,x1,y1 = xy
    c = (*color, alpha)
    for ofs in range(width):
        o = ofs
        draw.arc([x0+r,     y0+o,     x0+2*r,   y0+2*r], 180, 270, fill=c)
        draw.arc([x1-2*r,   y0+o,     x1,       y0+2*r], 270, 360, fill=c)
        draw.arc([x0+r,     y1-2*r+o, x0+2*r,   y1+o],   90,  180, fill=c)
        draw.arc([x1-2*r,   y1-2*r+o, x1,       y1+o],   0,   90,  fill=c)
        draw.line([x0+r, y0+o, x1-r, y0+o], fill=c)
        draw.line([x0+r, y1+o, x1-r, y1+o], fill=c)
        draw.line([x0+o, y0+r, x0+o, y1-r], fill=c)
        draw.line([x1+o, y0+r, x1+o, y1-r], fill=c)

rr_outline(d, [2,2,W-3,H-3], 30*SCALE, CYAN, 2*SCALE, alpha=38)

# ─── Halo circulaire ─────────────────────────────────────────────────────────
halo = Image.new("RGBA", (W,H), (0,0,0,0))
dh   = ImageDraw.Draw(halo)
CX, CY = int(50*SCALE), int(50*SCALE)
for rad, alpha in [(76*SCALE, 26), (64*SCALE, 35), (54*SCALE, 18)]:
    dh.ellipse([CX-rad,CY-rad,CX+rad,CY+rad],
               outline=(*CYAN, alpha), width=2*SCALE)
halo = halo.filter(ImageFilter.GaussianBlur(SCALE*1.5))
canvas = Image.alpha_composite(canvas, halo)
d = ImageDraw.Draw(canvas)

# ─── ICÔNE : Cadre téléphone ─────────────────────────────────────────────────
def px(v): return int(v*SCALE)

SW = max(3, px(1.8))    # stroke width icône

def stroke_rr(draw, xy, r, color, width, alpha=255):
    x0,y0,x1,y1 = [int(v) for v in xy]
    c = (*color, alpha)
    for i in range(width):
        draw.rounded_rectangle([x0+i,y0+i,x1-i,y1-i], radius=r, outline=c)

# Téléphone (position et taille dans le carré gauche 100x100 @ scale)
ph_x0, ph_y0 = px(28), px(11)
ph_x1, ph_y1 = px(52), px(89)
ph_rx = px(4.5)

glow_layer = Image.new("RGBA", (W,H), (0,0,0,0))
gd = ImageDraw.Draw(glow_layer)

# Cadre téléphone
gd.rounded_rectangle([ph_x0, ph_y0, ph_x1, ph_y1], radius=ph_rx,
                      outline=(*CYAN,255), width=SW)

# Encoche haut
gd.rounded_rectangle([px(35), px(14.5), px(46), px(16.5)],
                      radius=px(1), fill=(*CYAN,165))

# Barre home bas
gd.rounded_rectangle([px(37), px(84), px(44), px(86)],
                      radius=px(0.8), fill=(*CYAN,130))

# ─── Cœur (cx=40, cy=50 en coords SVG originales 80x80 → scalé) ─────────────
def heart_path(cx, cy, r):
    """Génère les points du cœur."""
    pts = []
    for deg in range(361):
        t = math.radians(deg)
        x = cx + r * 16 * (math.sin(t)**3)
        y = cy - r * (13*math.cos(t) - 5*math.cos(2*t)
                       - 2*math.cos(3*t) - math.cos(4*t))
        pts.append((x,y))
    return pts

hcx, hcy, hr = px(40), px(50), px(1.55)
heart_pts = heart_path(hcx, hcy, hr)
gd.line(heart_pts, fill=(*CYAN,255), width=SW)

# ─── Ligne ECG ────────────────────────────────────────────────────────────────
ecg = [
    (px(29), px(50)),
    (px(33), px(50)),
    (px(35.5), px(42)),   # remontée
    (px(37.5), px(63)),   # descente
    (px(39.5), px(40)),   # pic
    (px(41.5), px(50)),   # retour
    (px(51),   px(50)),
]
gd.line(ecg, fill=(*CYAN,255), width=SW)

# Appliquer glow
glow_blur = glow_layer.filter(ImageFilter.GaussianBlur(SCALE*1.8))
canvas = Image.alpha_composite(canvas, glow_blur)
canvas = Image.alpha_composite(canvas, glow_layer)
d = ImageDraw.Draw(canvas)

# ─── Séparateur vertical ─────────────────────────────────────────────────────
sep_x = px(92)
sep_layer = Image.new("RGBA",(W,H),(0,0,0,0))
ImageDraw.Draw(sep_layer).line([(sep_x,px(20)),(sep_x,px(80))],
                                fill=(*CYAN,50), width=SCALE)
canvas = Image.alpha_composite(canvas, sep_layer)
d = ImageDraw.Draw(canvas)

# ─── TEXTE ────────────────────────────────────────────────────────────────────
def load_font(names, size):
    for name in names:
        try:
            return ImageFont.truetype(name, size)
        except Exception:
            pass
    return ImageFont.load_default()

font_rea = load_font(
    ["arialbd.ttf","Arial Bold.ttf","Arial.ttf",
     "C:/Windows/Fonts/arialbd.ttf","C:/Windows/Fonts/arial.ttf"], px(36))
font_mon = load_font(
    ["arial.ttf","C:/Windows/Fonts/arial.ttf"], px(13))
font_sub = load_font(
    ["arial.ttf","C:/Windows/Fonts/arial.ttf"], px(8))

tx = px(108)

# Glow REA
glow_txt = Image.new("RGBA",(W,H),(0,0,0,0))
ImageDraw.Draw(glow_txt).text((tx, px(18)), "REA", font=font_rea,
                               fill=(*WHITE,200), spacing=px(5))
glow_txt = glow_txt.filter(ImageFilter.GaussianBlur(SCALE*2))
canvas = Image.alpha_composite(canvas, glow_txt)
d = ImageDraw.Draw(canvas)

# Texte REA
d.text((tx, px(18)), "REA", font=font_rea, fill=WHITE)

# MONITOR
d.text((px(111), px(57)), "M O N I T O R", font=font_mon,
       fill=(*CYAN, 210))

# Sous-titre
d.text((px(111), px(73)),
       "Système Intelligent de Réanimation",
       font=font_sub, fill=MUTED)

# ─── Réduction 4x → taille finale (anti-aliasing) ────────────────────────────
final = canvas.resize((W0, H0), Image.LANCZOS)

out = os.path.join(DIR, "logo_reamonitor.png")
final.save(out, "PNG")
print("OK  logo_reamonitor.png  ({W0}x{H0})")

# Variante @2x
final2x = canvas.resize((W0*2, H0*2), Image.LANCZOS)
out2 = os.path.join(DIR, "logo_reamonitor@2x.png")
final2x.save(out2, "PNG")
print("OK  logo_reamonitor@2x.png  ({W0*2}x{H0*2})")

print("Fichiers dans :", DIR)
