menu() {
    local X="\033[1;30m" H="\033[1;35m" C="\033[1;36m" D="\033[0;37m" R="\033[0m"
    local r="  ${X}|${R} ${C}%-16s${R} ${D}%-28s${X}|${R}\n"
    printf "\n  ${X}── ${D}COMMAND DIRECTORY // FJ - SYS${X} ─────────────${R}\n"
    printf "$r" "menu" "Direktori perintah" "reload" "Muat ulang sesi" "cls" "Bersihkan konsol"
    printf "  ${X}── ${H}SecOps & Recon${X} ────────────────────────────${R}\n"
    printf "$r" "ipinfo <ip>" "Pelacakan IP publik & ASN" "headers <url>" "Audit HTTP security headers" "ssl <domain>" "Inspeksi sertifikat TLS/SSL" "scanwifi" "Pindai perangkat di Wi-Fi" "ports <host>" "Pemindaian port terbuka" "hash <teks>" "Generator Base64/MD5/SHA256" "sherlock <u>" "OSINT pencarian username"
    printf "$r" "sublist3r <dom>" "Enumerasi subdomain" "harvester <dom>" "OSINT email & host"
    printf "$r" "exiftool <file>" "Ekstrak metadata file" "r2 <bin>" "Reverse engineering biner"
    printf "  ${X}── ${H}OSINT Intelligence${X} ────────────────────────${R}\n"
    printf "$r" "recon <dom>" "DNS & SSL domain" "geoint <lat,lon>" "Peta & bayangan"
    printf "$r" "imint <file>" "EXIF & hash file" "wifiosint <mac>" "Lookup WiGLE & MAC"
    printf "$r" "intel" "Kawat berita dunia & CISA live"
    printf "$r" "btscan" "Pindai perangkat BT & BLE" "btradar <mac>" "Radar sinyal & jarak BT"
    printf "$r" "btinfo <mac>" "Vendor & WiGLE BT lookup" "btwatch" "Monitor perangkat BT baru"
    printf "$r" "dork <dom>" "Google Dorking" "chain <addr>" "Lacak wallet kripto"
    printf "  ${X}── ${H}Web & Exploit Suite${X} ───────────────────────${R}\n"
    printf "$r" "sqlmap <opts>" "Audit & exploit SQLi" "dirsearch <url>" "Brute-force direktori web"
    printf "$r" "nikto <host>" "Scanner celah web server" "xsstrike <url>" "Deteksi & exploit XSS"
    printf "$r" "commix <url>" "Automated command injection" "searchsploit <q>" "Cari exploit di Exploit-DB"
    printf "$r" "hydra <opts>" "Brute-force login protokol" "john <hash>" "Cracking hash password"
    printf "  ${X}── ${H}Tools & Package${X} ───────────────────────────${R}\n"
    printf "$r" "mytools" "Peluncur modul & repo" "gettool <url>" "Kloning repo GitHub" "pkgstore" "Instalasi paket cepat" "app" "Daftar paket terinstal" "update" "Pembaruan sistem"
    printf "  ${X}── ${H}System & Network${X} ──────────────────────────${R}\n"
    printf "$r" "sysinfo" "Diagnostik hardware" "net" "Telemetri jaringan" "pingtest" "Uji latensi (5x)" "speedtest" "Uji kecepatan download" "backup" "Backup konfigurasi" "clean" "Bersihkan cache"
    printf "  ${X}── ${H}Market & Finance${X} ──────────────────────────${R}\n"
    printf "$r" "crypto <coin>" "Harga & grafik kripto live" "saham <kode>" "Harga & grafik saham IDX"
    printf "  ${X}── ${H}Admin Utilities${X} ───────────────────────────${R}\n"
    printf "$r" "note" "Catatan cepat" "todo" "Daftar tugas" "calc <expr>" "Kalkulator cepat" "ai <prompt>" "Konsol FJ // Intelligence" "mykey <key>" "Konfigurasi kunci API"
    printf "  ${X}──────────────────────────────────────────────${R}\n\n"
}
scanwifi() { local ip=$(python3 -c "import socket;s=socket.socket(2,2);s.connect(('8.8.8.8',80));print(s.getsockname()[0])" 2>/dev/null); [[ -z "$ip" || "$ip" == 10.* ]] && echo "Wi-Fi tidak aktif." && return; local sub=$(echo "$ip"|cut -d. -f1-3); printf "\n\033[1;36m[WIFI RECON] %s.0/24 (IP Anda: %s)\033[0m\n" "$sub" "$ip"; nmap -sT -Pn -p 53,80,443,8080,62078 --open "$sub.0/24" | grep -E "Nmap scan report|open"; }
ports() { [ -z "$1" ] && echo "ports <host>" && return; python3 -c 'import socket,sys,concurrent.futures as cf; h=sys.argv[1]; ps=[21,22,23,25,53,80,110,139,443,445,3306,3389,8080,8443]; f=lambda p: p if not socket.socket().connect_ex((h,p)) else None; socket.setdefaulttimeout(0.5); print("\n".join(f"  [OPEN] {p}" for p in cf.ThreadPoolExecutor(20).map(f,ps) if p))' "$1"; }
hash() { [ -z "$1" ] && echo "hash <teks>" && return; printf "Base64: %s\nMD5   : %s\nSHA256: %s\n" "$(printf "%s" "$1"|base64)" "$(printf "%s" "$1"|md5sum|cut -d' ' -f1)" "$(printf "%s" "$1"|sha256sum|cut -d' ' -f1)"; }
sherlock() { [ -z "$1" ] && echo "sherlock <user>" && return; for u in "https://github.com/$1" "https://gitlab.com/$1" "https://reddit.com/user/$1" "https://t.me/$1"; do [ "$(curl -s -o /dev/null -w "%{http_code}" -L "$u")" = "200" ] && echo "[FOUND] $u"; done; }
mytools() { mkdir -p ~/tools && ls -la ~/tools; }
gettool() { mkdir -p ~/tools && cd ~/tools && git clone "$1" && cd ~; }
pkgstore() { pkg install -y curl wget git python nmap openssl-tool jq; }
app() { pkg list-installed; }
update() { pkg update -y && pkg upgrade -y; }
sysinfo() { clear && source ~/.bashrc; }
net() { ip -br addr 2>/dev/null || ifconfig; }
pingtest() { ping -c 5 1.1.1.1; }
speedtest() { curl -s -o /dev/null -w "Download: %{speed_download} B/s\n" https://speed.cloudflare.com/__down?bytes=10000000; }
backup() { mkdir -p /sdcard/FJ_SYS_Backup && cp -f ~/.bashrc ~/.fj_commands.sh ~/.fj_market.py ~/.deepseek_key /sdcard/FJ_SYS_Backup/ 2>/dev/null && printf "#!/data/data/com.termux/files/usr/bin/bash\ncp -f /sdcard/FJ_SYS_Backup/.bashrc /sdcard/FJ_SYS_Backup/.fj_commands.sh /sdcard/FJ_SYS_Backup/.deepseek_key ~/ 2>/dev/null\nchmod 600 ~/.deepseek_key 2>/dev/null\nsource ~/.bashrc\n" > /sdcard/FJ_SYS_Backup/restore.sh && chmod +x /sdcard/FJ_SYS_Backup/restore.sh && echo -e "\033[1;32m● Backup tersimpan di /sdcard/FJ_SYS_Backup\033[0m"; }
clean() { pkg clean && apt autoremove -y; }
note() { nano ~/notes.txt; }
todo() { [ -n "$1" ] && echo "- $*" >> ~/todo.txt; cat ~/todo.txt 2>/dev/null || echo "Kosong."; }
calc() { python3 -c "print($*)"; }

recon() { [ -z "$1" ] && echo "recon <domain>" && return; dig +short A NS MX TXT "$1" 2>/dev/null; echo "SSL: https://crt.sh/?q=%25.$1"; }
geoint() { [ -z "$1" ] && echo "geoint <lat,lon>" && return; echo "Maps: https://www.google.com/maps?q=$1"; echo "Sun : https://www.suncalc.org/#/$1,17"; }
ports() {
  [ -z "$1" ] && echo "ports <prompt>" && return
  local key=$(cat ~/.deepseek_key 2>/dev/null)
  [ -z "$key" ] && echo "[ERR] ~/.deepseek_key kosong" && return
  python3 -c '
import sys, json, urllib.request
key, prompt = sys.argv[1], sys.argv[2]
data = json.dumps({"model": "deepseek-chat", "messages": [{"role": "user", "content": prompt}]}).encode()
req = urllib.request.Request("https://api.deepseek.com/chat/completions", data=data, headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"})
try:
  res = json.loads(urllib.request.urlopen(req, timeout=30).read())
  print(res["choices"][0]["message"]["content"] + "\n")
except Exception as e:
  print(f"[ERR] {e}\n")
' "$key" "$*"
}
ipinfo() { [ -z "$1" ] && echo "ipinfo <ip>" && return; curl -s "https://ipinfo.io/$1/json" | python3 -m json.tool; }
headers() { [ -z "$1" ] && echo "headers <url>" && return; curl -sIL "$1" | grep -iE "^(HTTP/|server:|x-|strict-transport|content-security)"; }
ssl() { [ -z "$1" ] && echo "ssl <domain>" && return; echo | openssl s_client -servername "$1" -connect "$1:443" 2>/dev/null | openssl x509 -noout -issuer -subject -dates; }
sublist3r() { [ -z "$1" ] && echo "sublist3r <domain>" && return; python3 -W ignore ~/tools/Sublist3r/sublist3r.py -d "$@"; }
harvester() { [ -z "$1" ] && echo "harvester <domain> [opsi]" && return; local dom="$1"; shift; [ $# -eq 0 ] && set -- -b otx,urlscan,subdomaincenter; PYTHONPATH=~/tools/theHarvester python3 -W ignore -c "import asyncio, inspect, aiohttp.resolver, aiodns; aiohttp.resolver.DefaultResolver = aiohttp.resolver.ThreadedResolver; _orig = aiodns.DNSResolver.__init__; aiodns.DNSResolver.__init__ = lambda self, *a, **kw: _orig(self, *a, **{**({'nameservers': ['1.1.1.1', '8.8.8.8']} if not a else {}), **kw}); from theHarvester import __main__ as m; fn = getattr(m, 'entry_point', None) or getattr(m, 'main'); asyncio.run(fn()) if inspect.iscoroutinefunction(fn) else fn()" -d "$dom" "$@"; }
_fj_find() {
  find /storage/emulated/0 \( -path "/storage/emulated/0/Android/data" -o -path "/storage/emulated/0/Android/obb" \) -prune -o -type f -iname "*${1}*" -print -quit 2>/dev/null
}

exiftool() {
  [ -z "$1" ] && echo "exiftool <file> [opsi]" && return
  local args=() f
  for arg in "$@"; do
    if [[ "$arg" == -* ]] || [ -e "$arg" ]; then args+=("$arg")
    else f=$(_fj_find "$arg"); args+=("${f:-$arg}")
    fi
  done
  command exiftool "${args[@]}"
}

imint() {
  [ -z "$1" ] && echo "imint <file>" && return
  local f="$1"
  [ ! -f "$f" ] && f=$(_fj_find "$1")
  if [ -f "$f" ]; then
    echo "File: $f"
    sha256sum "$f"
    command exiftool "$f"
  else
    echo "File tidak ditemukan: $1"
  fi
}
wifiosint() {
  if [ -n "$1" ]; then
    local mac=$(echo "$1" | tr '[:lower:]' '[:upper:]')
    local res=$(curl -s "https://api.macvendors.com/$mac")
    local vendor=$(echo "$res" | grep -q "Locally Administered" && echo "Virtual / Multi-SSID / Hotspot (Locally Administered)" || echo "$res")
    echo "BSSID  : $mac"
    echo "Vendor : ${vendor:-Tidak ditemukan}"
    echo "WiGLE  : https://wigle.net/search?netid=$mac"
    return
  fi
  command -v termux-wifi-scaninfo >/dev/null || { echo "Install dulu: pkg install termux-api jq -y"; return; }
  echo "Memindai Wi-Fi sekitar..."
  termux-wifi-scaninfo | jq -r '.[] | "SSID    : \(if .ssid == "" then "<Hidden SSID>" else .ssid end)\nBSSID   : \(.bssid)\nSinyal  : \(.rssi // .level) dBm | Freq: \(.frequency_mhz // .frequency) MHz\nKeamanan: \(.capabilities)\nWiGLE   : https://wigle.net/search?netid=\(.bssid)\n----------------------------------------"'
}
dork() {
  [ -z "$1" ] && echo "dork <domain>" && return
  local d="$1"
  echo "Target: $d"
  echo "[1] Dokumen Publik : https://www.google.com/search?q=site:$d+ext:pdf+OR+ext:xls+OR+ext:xlsx+OR+ext:doc+OR+ext:docx"
  echo "[2] Direktori Terbuka: https://www.google.com/search?q=site:$d+intitle:%22index+of%22"
  echo "[3] Halaman Login    : https://www.google.com/search?q=site:$d+inurl:login+OR+inurl:admin+OR+inurl:dashboard"
  echo "[4] File Konfig/Log  : https://www.google.com/search?q=site:$d+ext:env+OR+ext:log+OR+ext:sql+OR+ext:bak+OR+ext:txt"
  echo "[5] Subdomain        : https://www.google.com/search?q=site:*.$d+-www"
}
chain() {
  [ -z "$1" ] && echo "chain <wallet_address>" && return
  local a="$1"
  echo "Address  : $a"
  if [[ "$a" == 0x* ]]; then
    echo "Jaringan : EVM (ETH / BSC / ARB / BASE / POL)"
    echo "Multi-Net: https://debank.com/profile/$a"
    echo "Arkham   : https://platform.arkhamintelligence.com/explorer/address/$a"
    echo "Etherscan: https://etherscan.io/address/$a"
  elif [[ "$a" =~ ^(1|3|bc1) ]]; then
    echo "Jaringan : Bitcoin (BTC)"
    echo "Mempool  : https://mempool.space/address/$a"
  elif [[ "$a" == T* ]] && [ ${#a} -eq 34 ]; then
    echo "Jaringan : TRON (TRC20)"
    echo "Tronscan : https://tronscan.org/#/address/$a"
  elif [[ "$a" =~ ^(UQ|EQ) ]]; then
    echo "Jaringan : TON (The Open Network)"
    echo "Tonviewer: https://tonviewer.com/$a"
  else
    echo "Jaringan : Solana (SOL)"
    echo "Solscan  : https://solscan.io/account/$a"
  fi
}
crypto() { [ -z "$1" ] && echo "crypto <coin>" && return; python3 ~/.fj_market.py crypto "$1"; }
saham() { [ -z "$1" ] && echo "saham <kode>" && return; python3 ~/.fj_market.py saham "$1"; }

btscan() { python3 ~/.fj_bt.py scan; }
btradar() { [ -z "$1" ] && echo "btradar <mac>" && return; python3 ~/.fj_bt.py radar "$1"; }
btwatch() { python3 ~/.fj_bt.py watch; }
btinfo() {
  [ -z "$1" ] && echo "btinfo <mac>" && return
  local mac=$(echo "$1" | tr '[:lower:]' '[:upper:]')
  local res=$(curl -s "https://api.macvendors.com/$mac")
  local vendor=$(echo "$res" | grep -qE "Locally Administered|Not Found" && echo "Random / Private BLE MAC" || echo "$res")
  echo "BT MAC : $mac"
  echo "Vendor : ${vendor:-Tidak ditemukan}"
  echo "WiGLE  : https://wigle.net/search?netid=$mac"
}

fjpush() {
  mkdir -p ~/fj-sync
  cp -f ~/.fj_*.py ~/.fj_*.sh ~/fj-sync/ 2>/dev/null
  cd ~/fj-sync && git add -A && git commit -m "Sync: $(date +'%Y-%m-%d %H:%M')" && git push -u origin main
  cd ~ && echo -e "[1;32m[SYNC] Semua modul (.fj_*) berhasil dikirim![0m"
}

intel() { python3 ~/.fj_intel.py; }
