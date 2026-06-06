"""
SERIAL BRIDGE — ESP32 → Backend REAMonitor
Lit le port série USB du bracelet et envoie les données au backend.
Usage : python SERIAL_BRIDGE.py
"""

import serial
import serial.tools.list_ports
import json
import urllib.request
import time
import sys

# ══════════════════════════════════════════════
#   MODIFIER SI NÉCESSAIRE
# ══════════════════════════════════════════════
BACKEND_URL  = "http://localhost:5001/api/bracelet/data"
BAUD_RATE    = 115200
AUTO_DETECT  = True   # détection automatique du port COM
COM_PORT     = "COM5" # utilisé seulement si AUTO_DETECT = False
# ══════════════════════════════════════════════

last_sent = {}   # anti-spam par MAC : timestamp dernier envoi
MIN_INTERVAL = 0.5  # secondes entre deux envois pour le même bracelet


def find_esp32_port():
    ports = serial.tools.list_ports.comports()
    for p in ports:
        desc = (p.description or "").lower()
        if any(k in desc for k in ["cp210", "ch340", "ch341", "usb serial", "uart", "esp"]):
            return p.device
    if ports:
        print(f"[AUTO] Aucun ESP32 reconnu, on essaie le premier port : {ports[0].device}")
        return ports[0].device
    return None


def send_to_backend(data: dict):
    mac = data.get("mac", "unknown")
    now = time.time()
    if now - last_sent.get(mac, 0) < MIN_INTERVAL:
        return
    last_sent[mac] = now

    try:
        body = json.dumps(data).encode("utf-8")
        req  = urllib.request.Request(
            BACKEND_URL,
            data=body,
            headers={"Content-Type": "application/json"},
            method="POST"
        )
        with urllib.request.urlopen(req, timeout=2) as resp:
            etat = data.get("etat", "?")
            lit  = data.get("lit", "?")
            print(f"  ✅ Envoyé → etat={etat}  lit={lit}  HTTP {resp.status}")
    except Exception as e:
        print(f"  ❌ Erreur backend : {e}")


def run():
    port = COM_PORT if not AUTO_DETECT else find_esp32_port()
    if not port:
        print("❌ Aucun port série trouvé. Branche l'ESP32 et relance.")
        sys.exit(1)

    print("════════════════════════════════════════")
    print("  SERIAL BRIDGE — REAMonitor")
    print(f"  Port    : {port}")
    print(f"  Backend : {BACKEND_URL}")
    print("  Bouge le bracelet pour tester !")
    print("════════════════════════════════════════")

    try:
        ser = serial.Serial(port, BAUD_RATE, timeout=1)
    except Exception as e:
        print(f"❌ Impossible d'ouvrir {port} : {e}")
        sys.exit(1)

    time.sleep(2)  # attendre que l'ESP32 démarre

    while True:
        try:
            raw = ser.readline().decode("utf-8", errors="ignore").strip()
            if not raw:
                continue

            # Ligne de données : DATA:{...json...}
            if raw.startswith("DATA:"):
                json_str = raw[5:]
                try:
                    data = json.loads(json_str)
                    etat = data.get("etat", "REPOS")
                    lit  = data.get("lit", "?")
                    acc  = data.get("acc", 0)

                    if etat == "MOUVEMENT":
                        print(f"🟢 MOUVEMENT léger — Lit {lit}  acc={acc}")
                        send_to_backend(data)
                    elif etat == "URGENCE":
                        print(f"🔴 AGITATION FORTE — Lit {lit}  acc={acc}")
                        send_to_backend(data)
                    # REPOS : on n'envoie pas (pas d'alerte)
                except json.JSONDecodeError:
                    print(f"[PARSE ERR] {json_str}")
            else:
                # Afficher les autres messages debug de l'ESP32
                print(f"[ESP32] {raw}")

        except KeyboardInterrupt:
            print("\n[STOP] Bridge arrêté.")
            ser.close()
            break
        except Exception as e:
            print(f"[ERR] {e}")
            time.sleep(1)


if __name__ == "__main__":
    run()
