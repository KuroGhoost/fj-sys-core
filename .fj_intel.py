import sys, os; sys.path.append(os.path.expanduser("~")); from _fj_timefmt import fmt_dt, now_wib
import urllib.request as u, xml.etree.ElementTree as et, json

C, P, G, R, Y, W, X = "\033[1;36m", "\033[1;35m", "\033[1;32m", "\033[1;31m", "\033[1;33m", "\033[1;97m", "\033[0m"

def fetch_rss(url, limit=4):
    req = u.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    xml = u.urlopen(req, timeout=8).read()
    root = et.fromstring(xml)
    items = root.findall(".//item")[:limit]
    return [(i.findtext("title", "").strip(), fmt_dt(i.findtext("pubDate", ""))) for i in items]

print(f"\n{C}╔══ [GLOBAL FAST-INTEL // LIVE WIRE] ════════════════════════════╗{X}")

# 1. Kawat Berita Dunia Real-Time (Al Jazeera & BBC World)
print(f"\n\033[1;31m[0] INDONESIA HOT & BREAKING\033[0m")
try:
 for t,d in fetch_rss("https://news.google.com/rss?hl=id&gl=ID&ceid=ID:id",5):print(f"  \033[1;31m🔥\033[0m \033[1;97m{t.rsplit(' - ',1)[0]}\033[0m \033[2m[{t.rsplit(' - ',1)[-1]} | {d}]\033[0m")
except Exception:pass
print(f"\n{P}[1] BREAKING WORLD WIRE (Lebih Cepat dari Media Lokal){X}")
for src, url in [("Al Jazeera", "https://www.aljazeera.com/xml/rss/all.xml"), ("BBC World", "http://feeds.bbci.co.uk/news/world/rss.xml")]:
    try:
        for title, dt in fetch_rss(url, 3):
            print(f"  {C}•{X} {W}{title}{X} \033[2m[{src} | {dt}]\033[0m")
    except Exception:
        print(f"  {R}! Gagal memuat feed {src}{X}")

# 2. Peringatan Keamanan Siber Aktif (CISA Known Exploited Vulnerabilities)
print(f"\n{Y}[2] CYBER & ZERO-DAY ALERTS (CISA KEV Feed){X}")
try:
    data = json.loads(u.urlopen("https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json", timeout=8).read())
    for v in sorted(data.get("vulnerabilities", []),key=lambda x:x.get("dateAdded",""))[-3:][::-1]:
        print(f"  {R}▲{X} {W}{v['cveID']}{X} ({v['vendorProject']} - {v['product']}) — {v['vulnerabilityName'][:65]} \033[2m[{fmt_dt(v['dateAdded'])}]\033[0m")
except Exception:
    print(f"  {R}! Feed CISA tidak terjangkau{X}")

# 3. Sensor Darurat & Bencana Global (GDACS PBB)
print(f"\n{G}[3] GLOBAL EMERGENCY & SENSOR ALERTS (GDACS / UN){X}")
try:
    for title, dt in [(f["properties"]["title"],"USGS M4.5+")for f in json.loads(u.urlopen("https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/4.5_day.geojson",timeout=8).read())["features"][:3]]:
        print(f"  {Y}◆{X} {W}{title}{X} \033[2m[{dt}]\033[0m")
except Exception:
    print(f"  {R}! Feed GDACS tidak terjangkau{X}")

print(f"\n{C}╚════════════════════════════════════════════════════════════════╝{X}\n")
