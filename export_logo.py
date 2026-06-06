"""
Génère logo_reamonitor.png (et variantes) depuis le SVG.
Requiert : pip install cairosvg  OU  pip install Pillow selenium
Méthode de secours : ouvrir logo_reamonitor.svg dans un navigateur > Clic droit > Enregistrer l'image
"""
import os, sys

SVG_PATH = os.path.join(os.path.dirname(__file__), 'logo_reamonitor.svg')

# ── Tentative avec cairosvg ──────────────────────────────────────────────────
try:
    import cairosvg
    for scale, suffix in [(1, ''), (2, '@2x'), (4, '@4x')]:
        out = SVG_PATH.replace('.svg', f'{suffix}.png')
        cairosvg.svg2png(url=SVG_PATH, write_to=out,
                         output_width=320*scale, output_height=100*scale)
        print(f"  PNG {320*scale}x{100*scale} → {os.path.basename(out)}")
    print("\nExport PNG OK (cairosvg)")
    sys.exit(0)
except ImportError:
    pass

# ── Tentative avec Pillow + wand ────────────────────────────────────────────
try:
    from wand.image import Image
    with Image(filename=SVG_PATH, resolution=144) as img:
        img.format = 'png'
        img.save(filename=SVG_PATH.replace('.svg', '.png'))
    print("Export PNG OK (wand/ImageMagick)")
    sys.exit(0)
except Exception:
    pass

# ── Fallback : générer directement un PNG via Pillow (rendu basique) ─────────
try:
    from PIL import Image, ImageDraw, ImageFont
    import math

    W, H = 640, 200   # @2x
    bg   = (8, 12, 24)
    cyan = (0, 191, 255)
    white = (255, 255, 255)
    muted = (74, 106, 138)

    img = Image.new('RGBA', (W, H), bg)
    d   = ImageDraw.Draw(img)

    # ── Cadre arrondi fond ────────────────────────────────────────────────
    def rounded_rect(d, xy, r, fill=None, outline=None, width=1):
        x0,y0,x1,y1 = xy
        d.rectangle([x0+r,y0,x1-r,y1], fill=fill)
        d.rectangle([x0,y0+r,x1,y1-r], fill=fill)
        for cx_,cy_ in [(x0+r,y0+r),(x1-r,y0+r),(x0+r,y1-r),(x1-r,y1-r)]:
            d.ellipse([cx_-r,cy_-r,cx_+r,cy_+r], fill=fill)
        if outline:
            d.rectangle([x0+r,y0,x1-r,y0+width], fill=outline)
            d.rectangle([x0+r,y1-width,x1-r,y1], fill=outline)
            d.rectangle([x0,y0+r,x0+width,y1-r], fill=outline)
            d.rectangle([x1-width,y0+r,x1,y1-r], fill=outline)

    rounded_rect(d, [0,0,W-1,H-1], 32, fill=bg, outline=(*cyan,30), width=2)

    # ── Cercle halo ───────────────────────────────────────────────────────
    for r_off, alpha in [(76,18),(64,22)]:
        halo = Image.new('RGBA', (W,H), (0,0,0,0))
        dh = ImageDraw.Draw(halo)
        cx,cy = 100,100
        dh.ellipse([cx-r_off,cy-r_off,cx+r_off,cy+r_off],
                   outline=(*cyan, alpha), width=2)
        img = Image.alpha_composite(img, halo)
        d = ImageDraw.Draw(img)

    # ── Icône phone simple (rectangle arrondi) ────────────────────────────
    # Phone body
    rounded_rect(d, [56,22,102,92], 9, fill=None, outline=cyan, width=3)
    # Notch
    d.rounded_rectangle([69,28,90,33], radius=2, fill=(*cyan,160))
    # Home bar
    d.rounded_rectangle([73,86,86,89], radius=2, fill=(*cyan,120))

    # Heart (simplified polygon)
    import math
    def heart_point(t, cx, cy, scale):
        x = scale * 16 * (math.sin(t)**3)
        y = -scale * (13*math.cos(t) - 5*math.cos(2*t) - 2*math.cos(3*t) - math.cos(4*t))
        return (cx+x, cy+y)
    heart_pts = [heart_point(t*math.pi/60, 79, 55, 1.55) for t in range(120)]
    d.line(heart_pts + [heart_pts[0]], fill=cyan, width=3)

    # ECG line
    ecg = [(58,58),(66,58),(70,42),(75,76),(79,43),(83,58),(102,58)]
    d.line(ecg, fill=cyan, width=3)

    # ── Séparateur ────────────────────────────────────────────────────────
    d.line([(184,40),(184,160)], fill=(*cyan,40), width=2)

    # ── Texte ─────────────────────────────────────────────────────────────
    try:
        font_rea  = ImageFont.truetype("arialbd.ttf", 72)
        font_mon  = ImageFont.truetype("arial.ttf",   26)
        font_sub  = ImageFont.truetype("arial.ttf",   15)
    except Exception:
        font_rea  = ImageFont.load_default()
        font_mon  = ImageFont.load_default()
        font_sub  = ImageFont.load_default()

    d.text((216, 45),  "REA",     font=font_rea, fill=white)
    d.text((220, 128), "MONITOR", font=font_mon, fill=(*cyan,210), spacing=8)
    d.text((220, 158), "Système Intelligent de Réanimation",
           font=font_sub, fill=muted)

    out = SVG_PATH.replace('.svg', '.png')
    img.save(out, 'PNG')
    print(f"Export PNG OK (Pillow) → {os.path.basename(out)}")

except Exception as e:
    print(f"Pillow aussi indisponible : {e}")
    print("\nInstaller avec :  pip install cairosvg")
    print("Ou ouvrir logo_reamonitor.svg dans Chrome > Clic droit > Enregistrer l'image")
