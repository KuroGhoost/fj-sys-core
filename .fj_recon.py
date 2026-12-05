import sys, os, socket, ssl, json, urllib.request as u, datetime
sys.path.append(os.path.expanduser("~"))
from _fj_timefmt import fmt_dt, now_wib

C, P, G, R, Y, W, X = "\033[1;36m", "\033[1;35m", "\033[1;32m", "\033[1;31m", "\033[1;33m", "\033[1;97m", "\033[0m"

if len(sys.argv) < 2:
    print(f"{Y}Penggunaan: recon <domain.com>{X}")
    sys.exit(0)

target = sys.argv[1].replace("https://", "").replace("http://", "").split("/")[0].strip()
print(f"\n{C}╔══ [CYBER OSINT & INFRASTRUCTURE RECON // {now_wib()}] ══╗{X}")
print(f"  {W}Target :{X} {G}{target}{X}")

# 1. DNS & Geo-IP / ASN
try:
    ip = socket.gethostbyname(target)
    geo = json.loads(u.urlopen(f"http://ip-api.com/json/{ip}?fields=status,country,city,isp,org,as", timeout=6).read())
    print(f"\n{P}[1] NETWORK & HOSTING INFRASTRUCTURE{X}")
    print(f"  {C}•{X} IPv4 Address : {W}{ip}{X}")
    if geo.get("status") == "success":
        print(f"  {C}•{X} ASN / ISP    : {W}{geo.get('as')} ({geo.get('isp')}){X}")
        print(f"  {C}•{X} Lokasi Server: {W}{geo.get('city')}, {geo.get('country')}{X}")
except Exception as e:
    print(f"\n{R}[1] Gagal resolve DNS: {e}{X}")

# 2. SSL/TLS Certificate Audit
try:
    ctx = ssl.create_default_context()
    with ctx.wrap_socket(socket.socket(), server_hostname=target) as s:
        s.settimeout(6)
        s.connect((target, 443))
        cert = s.getpeercert()
        issuer = dict(x[0] for x in cert.get("issuer", []))
        exp = datetime.datetime.strptime(cert["notAfter"], "%b %d %H:%M:%S %Y %Z").replace(tzinfo=datetime.timezone.utc).isoformat()
        print(f"\n{Y}[2] SSL/TLS CERTIFICATE AUDIT{X}")
        print(f"  {C}•{X} Issuer CA    : {W}{issuer.get('organizationName', 'Unknown')} ({issuer.get('commonName', '')}){X}")
        print(f"  {C}•{X} Valid Until  : {W}{fmt_dt(exp)}{X}")
except Exception:
    print(f"\n{Y}[2] SSL/TLS: Tidak tersedia / Port 443 tertutup{X}")

# 3. HTTP Fingerprint & Security Headers
try:
    req = u.Request(f"https://{target}", headers={"User-Agent": "Mozilla/5.0"})
    res = u.urlopen(req, timeout=8)
    hdr = res.headers
    print(f"\n{G}[3] HTTP FINGERPRINT & SECURITY HEADERS (Status: {res.status}){X}")
    print(f"  {C}•{X} Server       : {W}{hdr.get('Server', 'Hidden')}{X}")
    print(f"  {C}•{X} Powered-By   : {W}{hdr.get('X-Powered-By', 'None')}{X}")
    for h in ["Strict-Transport-Security", "Content-Security-Policy", "X-Frame-Options"]:
        val = hdr.get(h)
        st = f"{G}ACTIVE{X}" if val else f"{R}MISSING{X}"
        print(f"  {C}•{X} {h:<26}: {st}")
except Exception as e:
    print(f"\n{G}[3] HTTP Probe tertahan WAF / Timeout ({e}){X}")

print(f"\n{C}╚════════════════════════════════════════════════════════════════╝{X}\n")
