import sys, os, urllib.request as u, xml.etree.ElementTree as et, json, datetime
sys.path.append(os.path.expanduser("~"))
from _fj_timefmt import fmt_dt, now_wib

C, P, G, R, Y, W, X = "\033[1;36m", "\033[1;35m", "\033[1;32m", "\033[1;31m", "\033[1;33m", "\033[1;97m", "\033[0m"

def fetch_rss(url, limit=4):
    req = u.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    xml = u.urlopen(req, timeout=8).read()
    root = et.fromstring(xml)
    return [(i.findtext("title", "").strip(), fmt_dt(i.findtext("pubDate", ""))) for i in root.findall(".//item")[:limit]]

print(f"\n{C}╔══ [GLOBAL & ID FAST-INTEL // {now_wib()}] ═══════════════════╗{X}")

print(f"\n{R}[0] INDONESIA HOT & BREAKING{X}")
try:
    for t, d in fetch_rss("https://news.google.com/rss?hl=id&gl=ID&ceid=ID:id", 5):
        print(f"  {R}🔥{X} {W}{t.rsplit(' - ', 1)[0]}{X} \033[2m[{t.rsplit(' - ', 1)[-1]} | {d}]\033[0m")
except Exception:
    print(f"  {R}! Feed Indonesia tidak terjangkau{X}")

print(f"\n{P}[1] BREAKING WORLD WIRE{X}")
for src, url in [("Al Jazeera", "https://www.aljazeera.com/xml/rss/all.xml"), ("BBC World", "http://feeds.bbci.co.uk/news/world/rss.xml")]:
    try:
        for title, dt in fetch_rss(url, 3):
            print(f"  {C}•{X} {W}{title}{X} \033[2m[{src} | {dt}]\033[0m")
    except Exception:
        print(f"  {R}! Gagal memuat {src}{X}")

print(f"\n{Y}[2] CYBER & ZERO-DAY ALERTS (CISA KEV){X}")
try:
    data = json.loads(u.urlopen("https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json", timeout=8).read())
    for v in sorted(data.get("vulnerabilities", []), key=lambda x: x.get("dateAdded", ""))[-3:][::-1]:
        print(f"  {R}▲{X} {W}{v['cveID']}{X} ({v['vendorProject']} - {v['product']}) — {v['vulnerabilityName'][:55]} \033[2m[{fmt_dt(v['dateAdded'])}]\033[0m")
except Exception:
    print(f"  {R}! Feed CISA tidak terjangkau{X}")

print(f"\n{G}[3] GEMPA & BENCANA ALAM (BMKG / USGS / ID){X}")
try:
    bmkg = json.loads(u.urlopen(u.Request("https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json", headers={"User-Agent": "Mozilla/5.0"}), timeout=8).read())["Infogempa"]["gempa"]
    print(f"  {R}🌋{X} {W}[BMKG] M {bmkg['Magnitude']} - {bmkg['Wilayah']} (Kedalaman {bmkg['Kedalaman']} | {bmkg['Potensi']}){X} \033[2m[{fmt_dt(bmkg['DateTime'])}]\033[0m")
except Exception:
    pass
try:
    usgs = json.loads(u.urlopen("https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/4.5_day.geojson", timeout=8).read())["features"][:2]
    for f in usgs:
        pr = f["properties"]
        ts = datetime.datetime.fromtimestamp(pr["time"] / 1000, datetime.timezone.utc).isoformat()
        print(f"  {Y}◆{X} {W}[USGS] {pr['title']}{X} \033[2m[{fmt_dt(ts)}]\033[0m")
except Exception:
    pass
try:
    for t, d in fetch_rss("https://news.google.com/rss/search?q=gempa+OR+banjir+OR+erupsi+OR+bencana+alam+indonesia&hl=id&gl=ID&ceid=ID:id", 3):
        print(f"  {C}⚠{X} {W}{t.rsplit(' - ', 1)[0]}{X} \033[2m[{t.rsplit(' - ', 1)[-1]} | {d}]\033[0m")
except Exception:
    pass

print(f"\n{C}╚════════════════════════════════════════════════════════════════╝{X}\n")
