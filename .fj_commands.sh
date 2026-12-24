harvester() { python3 ~/tools/theHarvester/theHarvester.py -d "$@"; }
sqlmap() { python3 ~/tools/sqlmap/sqlmap.py "$@"; }
nikto() { perl ~/tools/nikto/program/nikto.pl -h "$@"; }
john() { ~/tools/john/run/john "$@"; }
searchsploit() { bash ~/tools/exploitdb/searchsploit "$@"; }
dirsearch() { python3 ~/tools/dirsearch/dirsearch.py -u "$@"; }
commix() { python3 ~/tools/commix/commix.py "$@"; }
blackbird() { python3 ~/tools/blackbird/blackbird.py -u "$@"; }
xsstrike() { python3 ~/tools/XSStrike/xsstrike.py "$@"; }
sublist3r() { python3 ~/tools/Sublist3r/sublist3r.py -d "$@"; }
ssl() { [ -z "$1" ] && echo "ssl <domain>" && return; echo | openssl s_client -servername "$1" -connect "$1":443 2>/dev/null | openssl x509 -noout -issuer -subject -dates; }
btwatch() { python3 ~/.fj_bt.py watch "$@"; }
btinfo() { python3 ~/.fj_bt.py info "$@"; }
btradar() { python3 ~/.fj_bt.py radar "$@"; }
btscan() { python3 ~/.fj_bt.py scan "$@"; }
chain() { python3 ~/.fj_recon.py chain "$@"; }
dork() { python3 ~/.fj_recon.py dork "$@"; }
wifiosint() { python3 ~/.fj_recon.py wifiosint "$@"; }
imint() { python3 ~/.fj_recon.py imint "$@"; }
geoint() { python3 ~/.fj_recon.py geoint "$@"; }
recon() { python3 ~/.fj_recon.py recon "$@"; }
intel() { python3 ~/.fj_intel.py "$@"; }
krl() { python3 ~/.fj_krl.py "$@"; }
cuaca() { python3 ~/.fj_cuaca.py "$@"; }
[ -f ~/.fj_secops.sh ] && source ~/.fj_secops.sh
ipinfo() { curl -s "https://ipinfo.io/$1/json"; echo ""; }
headers() { curl -sI "$1"; }
whois() { curl -s "https://rdap.org/domain/$1" | head -n 35; }
cls() { clear; }
reload() { source ~/.bashrc && echo "[OK] Sesi FJ-SYS dimuat ulang."; }


scanwifi() { local ip=$(python3 -c "import socket;s=socket.socket(2,2);s.connect(('8.8.8.8',80));print(s.getsockname()[0])" 2>/dev/null); [[ -z "$ip" || "$ip" == 10.* ]] && echo "Wi-Fi tidak aktif." && return; local sub=$(echo "$ip"|cut -d. -f1-3); printf "\n\033[1;36m[WIFI RECON] %s.0/24 (IP Anda: %s)\033[0m\n" "$sub" "$ip"; nmap -sT -Pn -p 53,80,443,8080,62078 --open "$sub.0/24" | grep -E "Nmap scan report|open"; }
ports() { [ -z "$1" ] && echo "ports <host>" && return; python3 -c 'import socket,sys,concurrent.futures as cf; h=sys.argv[1]; ps=[21,22,23,25,53,80,110,139,443,445,3306,3389,8080,8443]; f=lambda p: p if not socket.socket().connect_ex((h,p)) else None; socket.setdefaulttimeout(0.5); print("\n".join(f"  [OPEN] {p}" for p in cf.ThreadPoolExecutor(20).map(f,ps) if p))' "$1"; }
hash() { [ -z "$1" ] && echo "hash <teks>" && return; printf "Base64: %s\nMD5   : %s\nSHA256: %s\n" "$(printf "%s" "$1"|base64)" "$(printf "%s" "$1"|md5sum|cut -d' ' -f1)" "$(printf "%s" "$1"|sha256sum|cut -d' ' -f1)"; }


mykeyagent() {
  [ -z "$1" ] && echo "Penggunaan: mykeyagent <API_KEY>" && return 1
  printf '%s' "$1" > ~/.fj_agent_key && chmod 600 ~/.fj_agent_key
  export FJ_AGENT_KEY="$1"
  echo "[OK] Kunci API Agent tersimpan."
}

ai() { python3 ~/.fj_ai.py "$@"; }
agent() { python3 ~/.fj_agent.py "$@"; }

menu() {
  local C="\033[1;36m" P="\033[1;35m" W="\033[1;97m" D="\033[2m" X="\033[0m"
  local r="${C}│${X} ${W}%-16s${X} ${D}%-27s${X} ${C}│${X}\n"
  echo -e "\n${C}┌─ COMMAND DIRECTORY // FJ - SYS ──────────────┐${X}"
  printf "$r" "menu" "Direktori perintah"
  printf "$r" "reload" "Muat ulang sesi"
  printf "$r" "kl" "Mode Kali Linux"
  printf "$r" "fj" "Mode awal FJ-SYS"
  printf "$r" "cls" "Bersihkan konsol"
  echo -e "${C}├─ ${P}SecOps & Recon${C} ─────────────────────────────┤${X}"
  printf "$r" "ipinfo <ip>" "Pelacakan IP & ASN"
  printf "$r" "headers <url>" "Audit HTTP headers"
  printf "$r" "ssl <domain>" "Inspeksi TLS/SSL"
  printf "$r" "scanwifi" "Pindai host Wi-Fi"
  printf "$r" "ports <host>" "Pindai port terbuka"
  printf "$r" "hash <teks>" "Hash Base64/MD5/SHA256"
  printf "$r" "sherlock <u>" "OSINT username"
  printf "$r" "sublist3r <dom>" "Enumerasi subdomain"
  printf "$r" "harvester <dom>" "OSINT email & host"
  printf "$r" "blackbird <u>" "OSINT akun & email"
  printf "$r" "whois <dom>" "Info kepemilikan domain"
  printf "$r" "exiftool <file>" "Ekstrak metadata file"
  printf "$r" "r2 <bin>" "Reverse biner"
  echo -e "${C}├─ ${P}OSINT Intelligence${C} ──────────────────────────┤${X}"
  printf "$r" "recon <dom>" "DNS & SSL domain"
  printf "$r" "geoint <lat,lon>" "Peta & bayangan"
  printf "$r" "cuaca <kota>" "Radar cuaca & hujan"
  printf "$r" "krl [stasiun]" "Jadwal KRL & gangguan"
  printf "$r" "imint <file>" "EXIF & hash file"
  printf "$r" "wifiosint <mac>" "Lookup WiGLE & MAC"
  printf "$r" "intel" "Berita & CISA live"
  printf "$r" "btscan" "Pindai BT & BLE"
  printf "$r" "btradar <mac>" "Radar sinyal BT"
  printf "$r" "btinfo <mac>" "Vendor & WiGLE BT"
  printf "$r" "btwatch" "Monitor BT baru"
  printf "$r" "dork <dom>" "Google Dorking"
  printf "$r" "chain <addr>" "Lacak wallet kripto"
  echo -e "${C}├─ ${P}Web & Exploit Suite${C} ─────────────────────────┤${X}"
  printf "$r" "sqlmap <opts>" "Audit & exploit SQLi"
  printf "$r" "dirsearch <url>" "Brute direktori web"
  printf "$r" "nikto <host>" "Scanner celah web"
  printf "$r" "xsstrike <url>" "Deteksi & exploit XSS"
  printf "$r" "commix <url>" "Command injection"
  printf "$r" "searchsploit <q>" "Cari Exploit-DB"
  printf "$r" "hydra <opts>" "Brute login protokol"
  printf "$r" "john <hash>" "Crack hash password"
  echo -e "${C}├─ ${P}Tools & Package${C} ─────────────────────────────┤${X}"
  printf "$r" "mytools" "Peluncur modul & repo"
  printf "$r" "gettool <url>" "Kloning repo GitHub"
  printf "$r" "pkgstore" "Instalasi paket cepat"
  printf "$r" "app" "Daftar paket terinstal"
  printf "$r" "update" "Pembaruan sistem"
  echo -e "${C}├─ ${P}System & Network${C} ────────────────────────────┤${X}"
  printf "$r" "sysinfo" "Diagnostik hardware"
  printf "$r" "net" "Telemetri jaringan"
  printf "$r" "pingtest" "Uji latensi (5x)"
  printf "$r" "speedtest" "Uji kecepatan download"
  printf "$r" "backup" "Backup konfigurasi"
  printf "$r" "clean" "Bersihkan cache"
  echo -e "${C}├─ ${P}Market & Finance${C} ────────────────────────────┤${X}"
  printf "$r" "crypto <coin>" "Harga & grafik kripto"
  printf "$r" "saham <kode>" "Harga & grafik IDX"
  echo -e "${C}├─ ${P}Admin Utilities${C} ─────────────────────────────┤${X}"
  printf "$r" "note" "Catatan cepat"
  printf "$r" "todo" "Daftar tugas"
  printf "$r" "calc <expr>" "Kalkulator cepat"
  printf "$r" "ai <prompt>" "Artificial Intelligence FJ"
  printf "$r" "agent <tugas>" "Agen otonom FJ"
  printf "$r" "mykeyai <key>" "Kunci API AI"
  printf "$r" "mykeyagent <key>" "Kunci API Agent"
  echo -e "${C}└──────────────────────────────────────────────┘${X}\n"
}

crypto() { python3 ~/.fj_market.py crypto "$@"; }
saham() { python3 ~/.fj_market.py saham "$@"; }

exiftool() {
  [ -z "$1" ] && command exiftool && return
  if [ -e "$1" ]; then command exiftool "$@"; return; fi
  local f=$(find ~ /sdcard -iname "*$1*" -type f 2>/dev/null | head -n 1)
  if [ -n "$f" ]; then
    echo -e "\033[1;36m[TARGET]\033[0m $f"
    command exiftool "$f" "${@:2}"
  else
    echo "File '$1' tidak ditemukan di ~ maupun /sdcard."
  fi
}

imint() {
  [ -z "$1" ] && echo "imint <nama_file>" && return
  local f="$1"
  [ ! -e "$f" ] && f=$(find ~ /sdcard -iname "*$1*" -type f 2>/dev/null | head -n 1)
  [ -z "$f" ] && echo "File '$1' tidak ditemukan." && return
  echo -e "\033[1;36m[TARGET]\033[0m $f"
  python3 ~/.fj_recon.py imint "$f"
}

exiftool() {
  [ -z "$1" ] && command exiftool && return
  if [ -e "$1" ]; then command exiftool "$@"; return; fi
  local f=$(find ~ /storage/emulated/0 -iname "*$1*" -type f 2>/dev/null | head -n 1)
  if [ -n "$f" ]; then
    echo -e "\033[1;36m[TARGET]\033[0m $f"
    command exiftool "$f" "${@:2}"
  else
    echo "File '$1' tidak ditemukan."
  fi
}

imint() {
  [ -z "$1" ] && echo "imint <nama_file>" && return
  local f="$1"
  [ ! -e "$f" ] && f=$(find ~ /storage/emulated/0 -iname "*$1*" -type f 2>/dev/null | head -n 1)
  [ -z "$f" ] && echo "File '$1' tidak ditemukan." && return
  echo -e "\033[1;36m[TARGET]\033[0m $f"
  python3 ~/.fj_recon.py "$f"
}

exiftool() {
  [ -z "$1" ] && command exiftool && return
  local opts=() target=""
  for a in "$@"; do
    if [[ "$a" == -* ]]; then opts+=("$a"); else target="$a"; fi
  done
  [ -z "$target" ] && command exiftool "$@" && return
  if [ ! -e "$target" ]; then
    local f=$(find ~ /storage/emulated/0 -iname "*$target*" -type f 2>/dev/null | head -n 1)
    [ -n "$f" ] && echo -e "\033[1;36m[TARGET]\033[0m $f" && target="$f"
  fi
  command exiftool "${opts[@]}" "$target"
}

sherlock() { [ -z "$1" ] && echo "sherlock <username>" && return; PYTHONPATH="$HOME/sherlock" python3 -m sherlock_project "$@" --print-found; }


alias fj="clear && reload"



kl() {
  clear
  cat << 'DRAGON'
[1;34m      ..,;:ccc,.
    ......''';lxO.
.....''''..........,:ld;
           .';;;:::;,,.x,
      ..'''.            0Xxoc:,.  ...
  ....                ,ONkc;,;cokOdc',.
 .                   OMo           ':ddo.
                    dMc               :OO;
                    0M.                 .:o.
                    ;Wd
                     ;XO,
                       ,d0Odlc;,..
                           ..',;:cdOOd::,.
                                    .:d;.':;.
                                       'd,  .'
                                         ;l   ..
                                          .o
                                            c
                                            .'
                                             .
[1;36m [KALI NETHUNTER // fjx0][0m
[0;37m Ketik 'exit' lalu 'fj' untuk kembali[0m
DRAGON
  echo ""
  nh
}
