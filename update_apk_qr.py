"""
Met a jour l URL du QR code APK dans le frontend React.
Usage : python update_apk_qr.py "https://files.catbox.moe/xxxxx.apk"
"""
import sys
import re
from pathlib import Path

if len(sys.argv) < 2:
    print("[ERREUR] Usage: python update_apk_qr.py <URL>")
    sys.exit(1)

new_url = sys.argv[1].strip()
print(f"Mise a jour QR code -> {new_url}")

files = {
    Path(r"C:\Users\DELL\rea\frontend\src\pages\LoginPage.js"): [
        (r"const WEB_URL\s*=\s*[`'\"].*?[`'\"];",
         f"const WEB_URL = '{new_url}';"),
    ],
    Path(r"C:\Users\DELL\rea\frontend\src\components\common\Sidebar.js"): [
        (r"const APP_APK_URL\s*=\s*[`'\"].*?[`'\"];",
         f"const APP_APK_URL = '{new_url}';"),
    ],
}

for path, replacements in files.items():
    if not path.exists():
        print(f"  [!] Fichier introuvable: {path.name}")
        continue
    content = path.read_text(encoding='utf-8')
    for pattern, replacement in replacements:
        new_content = re.sub(pattern, replacement, content)
        if new_content != content:
            path.write_text(new_content, encoding='utf-8')
            print(f"  [OK] {path.name} mis a jour")
            content = new_content
        else:
            print(f"  [~]  {path.name} — pattern non trouve, inchange")

print("Termine.")
