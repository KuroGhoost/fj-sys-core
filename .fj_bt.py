import sys, json, time, re, subprocess, urllib.request as u

def get_vendor(mac):
    try:
        req = u.Request(f"https://api.macvendors.com/{mac}", headers={"User-Agent": "Mozilla/5.0"})
        res = u.urlopen(req, timeout=3).read().decode().strip()
        if "Locally Administered" in res or "Not Found" in res:
            return "Random/Private BLE MAC"
        return res
    except Exception:
        return "Unknown / Offline"

def scan_once():
    devs = []
    # Jalur 1: Cek termux-bluetooth-devices jika tersedia
    try:
        out = subprocess.check_output(["termux-bluetooth-devices"], stderr=subprocess.DEVNULL, timeout=8).decode()
        data = json.loads(out)
        if isinstance(data, list):
            for d in data:
                devs.append({
                    "address": d.get("address") or d.get("mac"),
                    "name": d.get("name") or "<Paired / Cached Device>",
                    "rssi": d.get("rssi", -60),
                    "status": "Paired/Active"
                })
    except Exception:
        pass

    # Jalur 2: Ekstrak dari service sistem Bluetooth Android (tanpa root)
    try:
        dump = subprocess.check_output(["dumpsys", "bluetooth_manager"], stderr=subprocess.DEVNULL, timeout=8).decode(errors="ignore")
        seen_mac = {d["address"].upper() for d in devs if d.get("address")}
        for line in dump.splitlines():
            m = re.search(r"([0-9A-Fa-f]{2}(?::[0-9A-Fa-f]{2}){5})", line)
            if m:
                mac = m.group(1).upper()
                if mac in ("00:00:00:00:00:00", "FF:FF:FF:FF:FF:FF") or mac in seen_mac:
                    continue
                seen_mac.add(mac)
                name_m = re.search(r"(?:name|alias)[=:\s]+([^\],\(\r\n]+)", line, re.I)
                rssi_m = re.search(r"rssi[=:\s]+(-\d+)", line, re.I)
                devs.append({
                    "address": mac,
                    "name": name_m.group(1).strip() if name_m else "<BLE / System Cached>",
                    "rssi": int(rssi_m.group(1)) if rssi_m else -70,
                    "status": "System Cache/Active"
                })
    except Exception:
        pass

    return devs

def rssi_bar(rssi):
    try:
        r = int(rssi)
    except Exception:
        return "[?]", "Unknown"
    pct = max(0, min(100, (r + 100) * 2))
    filled = pct // 10
    bar = "\033[1;36m" + "█" * filled + "\033[1;30m" + "░" * (10 - filled) + "\033[0m"
    if r >= -55:
        dist = "\033[1;32mSANGAT DEKAT (<1m)\033[0m"
    elif r >= -75:
        dist = "\033[1;33mDEKAT (1-5m)\033[0m"
    else:
        dist = "\033[1;31mJAUH (>5m)\033[0m"
    return f"[{bar}]", dist

mode = sys.argv[1] if len(sys.argv) > 1 else "scan"

if mode == "scan":
    print("\n\033[1;36m[BT RECON] Memeriksa perangkat Bluetooth & BLE terdaftar/terdeteksi...\033[0m")
    devs = scan_once()
    if not devs:
        print("  \033[1;33m[INFO]\033[0m Android membatasi akses scan BLE mentah ke Termux tanpa root.")
        print("  \033[1;33m[TIPS]\033[0m Buka Pengaturan Bluetooth Android untuk memicu pemindaian, lalu jalankan ulang 'btscan'.")
    else:
        for d in devs:
            mac = d["address"].upper()
            name = d["name"]
            rssi = d["rssi"]
            bar, dist = rssi_bar(rssi)
            vendor = get_vendor(mac)
            print(f"  \033[1;35m●\033[0m \033[1;97m{name}\033[0m ({mac})")
            print(f"    Vendor: {vendor}")
            print(f"    Sinyal: {rssi} dBm {bar} {dist}")
            print(f"    WiGLE : https://wigle.net/search?netid={mac}\n")

elif mode == "radar":
    if len(sys.argv) < 3:
        print("Pakai: btradar <MAC_ADDRESS>")
        sys.exit(1)
    target = sys.argv[2].upper()
    print(f"\033[1;36m[BT RADAR] Melacak target {target} (Tekan CTRL+C untuk berhenti)...\033[0m\n")
    try:
        while True:
            devs = scan_once()
            found = next((d for d in devs if d["address"].upper() == target), None)
            if found:
                rssi = found["rssi"]
                name = found["name"]
                bar, dist = rssi_bar(rssi)
                print(f"[{time.strftime('%H:%M:%S')}] {name} | RSSI: {rssi} dBm {bar} {dist}")
            else:
                print(f"[{time.strftime('%H:%M:%S')}] {target} | Tidak terdeteksi di cache/koneksi aktif...")
            time.sleep(2)
    except KeyboardInterrupt:
        print("\n[BT RADAR] Dihentikan.")

elif mode == "watch":
    print("\033[1;36m[BT WATCH] Memantau perangkat Bluetooth baru (Tekan CTRL+C untuk berhenti)...\033[0m\n")
    known = {}
    try:
        while True:
            for d in scan_once():
                mac = d["address"].upper()
                if mac not in known:
                    known[mac] = d["name"]
                    print(f"\033[1;32m[NEW {time.strftime('%H:%M:%S')}]\033[0m {d['name']} | {mac} | {get_vendor(mac)}")
            time.sleep(4)
    except KeyboardInterrupt:
        print(f"\n[BT WATCH] Selesai. Total {len(known)} perangkat tercatat.")
