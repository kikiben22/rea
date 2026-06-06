"""
Logo REAMONITOR - Tracé ECG / Heartbeat
Fond sombre + cercle cyan + ligne ECG cyan lumineuse
Design clair à toutes les tailles
"""
from PIL import Image, ImageDraw
import os

def gen_icon(size):
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d   = ImageDraw.Draw(img)
    cx  = cy = size / 2

    # ── Fond cercle sombre
    d.ellipse([0, 0, size-1, size-1], fill=(8, 12, 24, 255))

    # ── Remplissage intérieur bleu nuit
    ir = size * 0.86
    mg = (size - ir) / 2
    d.ellipse([mg, mg, mg+ir, mg+ir], fill=(5, 18, 40, 255))

    # ── Bordure cyan épaisse
    bw = max(3, size // 22)
    br = size * 0.86
    mb = (size - br) / 2
    d.ellipse([mb, mb, mb+br, mb+br], outline=(0, 191, 255, 255), width=bw)

    # ── Anneau externe léger
    gr = size * 0.93
    mg2 = (size - gr) / 2
    d.ellipse([mg2, mg2, mg2+gr, mg2+gr], outline=(0, 191, 255, 40), width=max(1, size//80))

    # ── Tracé ECG centré
    # Zone de dessin : 60% du diamètre interne
    zone_w = size * 0.62
    zone_h = size * 0.30
    x0 = cx - zone_w / 2
    y0 = cy - zone_h / 2  # ligne de base

    lw = max(2, size // 30)
    cyan = (0, 220, 255, 255)
    white = (255, 255, 255, 230)

    # Proportions du tracé ECG (normalisées 0→1)
    # Format: liste de (x_ratio, y_ratio) dans la zone
    # y=0 → haut, y=0.5 → ligne de base, y=1 → bas
    pts_norm = [
        (0.00, 0.50),   # baseline gauche
        (0.15, 0.50),   # baseline
        (0.20, 0.38),   # montée P
        (0.25, 0.50),   # descente P
        (0.30, 0.50),   # baseline pré-QRS
        (0.34, 0.62),   # Q (descente légère)
        (0.38, 0.05),   # R pic (montée QRS)
        (0.42, 0.70),   # S (descente)
        (0.46, 0.50),   # baseline post-QRS
        (0.55, 0.40),   # T montée
        (0.62, 0.35),   # T pic
        (0.69, 0.50),   # T descente
        (0.80, 0.50),   # baseline
        (1.00, 0.50),   # fin
    ]

    # Convertir en coordonnées pixel
    points = []
    for (xr, yr) in pts_norm:
        px = x0 + xr * zone_w
        py = (cy - zone_h * 0.5) + yr * zone_h
        points.append((px, py))

    # Dessiner le tracé (ligne épaisse blanc + cyan par-dessus)
    for i in range(len(points) - 1):
        p1, p2 = points[i], points[i+1]
        d.line([p1, p2], fill=white, width=lw + 2)

    for i in range(len(points) - 1):
        p1, p2 = points[i], points[i+1]
        d.line([p1, p2], fill=cyan, width=lw)

    # Point lumineux au pic R (le plus haut)
    r_pt = points[6]
    dot_r = max(2, size // 26)
    d.ellipse([r_pt[0]-dot_r, r_pt[1]-dot_r, r_pt[0]+dot_r, r_pt[1]+dot_r],
              fill=(255, 255, 255, 255))

    return img


SIZES = {
    'mipmap-mdpi':    48,
    'mipmap-hdpi':    72,
    'mipmap-xhdpi':   96,
    'mipmap-xxhdpi':  144,
    'mipmap-xxxhdpi': 192,
}

base = r'C:\Users\DELL\rea\mobile_flutter\android\app\src\main\res'

for folder, size in SIZES.items():
    icon = gen_icon(size)
    icon.save(os.path.join(base, folder, 'ic_launcher.png'))
    icon.save(os.path.join(base, folder, 'ic_launcher_round.png'))
    print(f'OK {folder} ({size}x{size})')

# Apercu grande taille pour verification
gen_icon(512).save(r'C:\Users\DELL\rea\icon_preview.png')
print('Preview: C:\\Users\\DELL\\rea\\icon_preview.png')
print('Done - ECG heartbeat icon generated!')
