import sys, os, json, urllib.request as u, urllib.parse as p
sys.path.append(os.path.expanduser("~"))
from _fj_timefmt import fmt_dt, now_wib

C, P, G, R, Y, W, X = "\033[1;36m", "\033[1;35m", "\033[1;32m", "\033[1;31m", "\033[1;33m", "\033[1;97m", "\033[0m"

WMO = {
    0: "Cerah ☀️", 1: "Cerah Berawan 🌤️", 2: "Berawan Sebagian ⛅", 3: "Mendung ☁️",
    45: "Berkabut 🌫️", 48: "Kabut Tebal 🌫️", 51: "Gerimis Ringan 🌦️", 53: "Gerimis Sedang 🌦️",
    55: "Gerimis Lebat 🌧️", 61: "Hujan Ringan 🌧️", 63: "Hujan Sedang 🌧️", 65: "Hujan Lebat ⛈️",
    80: "Hujan Lokal 🌦️", 81: "Hujan Deras 🌧️", 82: "Hujan Sangat Deras ⛈️",
    95: "Badai Petir ⛈️", 96: "Badai Petir & Hujan Es ⛈️", 99: "Badai Petir Ekstrem ⛈️"
}

lokasi = " ".join(sys.argv[1:]).strip() if len(sys.argv) > 1 else "Bojonggede"

try:
    geo_url = f"https://geocoding-api.open-meteo.com/v1/search?name={p.quote(lokasi)}&count=1&language=id&format=json"
    geo = json.loads(u.urlopen(geo_url, timeout=8).read()).get("results")
    if not geo:
        print(f"{R}[!] Lokasi '{lokasi}' tidak ditemukan.{X}")
        sys.exit(0)
    loc = geo[0]
    lat, lon = loc["latitude"], loc["longitude"]
    nama_kota = f"{loc.get('name')}, {loc.get('admin1', '')} ({loc.get('country', '')})"

    w_url = (f"https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}"
             f"&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m"
             f"&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=Asia%2FJakarta&forecast_days=2")
    w = json.loads(u.urlopen(w_url, timeout=8).read())
    cur = w["current"]
    day = w["daily"]
    kondisi = WMO.get(cur["weather_code"], f"Kode Cuaca {cur['weather_code']}")

    print(f"\n{C}╔══ [WEATHER & ATMOSPHERE TELEMETRY // {now_wib()}] ══╗{X}")
    print(f"  {W}Lokasi       :{X} {G}{nama_kota}{X} ({lat}, {lon})")
    print(f"  {W}Update Data  :{X} \033[2m{fmt_dt(cur['time'])}\033[0m")
    print(f"\n{Y}[1] KONDISI SAAT INI{X}")
    print(f"  {C}•{X} Cuaca        : {W}{kondisi}{X}")
    print(f"  {C}•{X} Suhu Aktual  : {W}{cur['temperature_2m']}°C{X} (Terasa seperti {cur['apparent_temperature']}°C)")
    print(f"  {C}•{X} Kelembapan   : {W}{cur['relative_humidity_2m']}%{X}")
    print(f"  {C}•{X} Angin & Hujan: {W}{cur['wind_speed_10m']} km/j | Curah {cur['precipitation']} mm{X}")
    print(f"\n{P}[2] PRAKIRAAN HARIAN{X}")
    print(f"  {C}•{X} Hari Ini     : {W}{day['temperature_2m_min'][0]}°C - {day['temperature_2m_max'][0]}°C{X} (Peluang Hujan: {Y}{day['precipitation_probability_max'][0]}%{X})")
    print(f"  {C}•{X} Besok        : {W}{day['temperature_2m_min'][1]}°C - {day['temperature_2m_max'][1]}°C{X} (Peluang Hujan: {Y}{day['precipitation_probability_max'][1]}%{X})")
    print(f"\n{C}╚════════════════════════════════════════════════════════════════╝{X}\n")
except Exception as e:
    print(f"{R}[!] Gagal memuat data cuaca: {e}{X}")
