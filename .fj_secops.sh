ipinfo() {
    echo -e "\n${C_P}[OSINT // IP RECON]${C_R}"
    curl -s "https://ipinfo.io/${1}/json" | jq -r '"  IP: \(.ip // "-") | \(.city // "-"), \(.country // "-")\n  ISP: \(.org // "-")"' 2>/dev/null
    echo ""
}
headers() {
    [ -z "$1" ] && echo "Contoh: headers https://example.com" && return
    local u="$1"; [[ "$u" != http* ]] && u="https://$u"
    echo -e "\n${C_P}[HTTP HEADERS]${C_R} -> $u"
    curl -sIL --max-time 8 "$u" | grep -iE "^(HTTP/|server:|strict-transport|content-security|x-frame)" | sed 's/^/  /'
    echo ""
}
ssl() {
    [ -z "$1" ] && echo "Contoh: ssl google.com" && return
    local d="${1#https://}"; d="${d#http://}"; d="${d%%/*}"
    echo -e "\n${C_P}[TLS CERT]${C_R} -> $d"
    echo | openssl s_client -servername "$d" -connect "$d:443" 2>/dev/null | openssl x509 -noout -issuer -dates 2>/dev/null | sed 's/^/  /'
    echo ""
}
ports() {
    [ -z "$1" ] && echo "Contoh: ports 192.168.1.1" && return
    echo -e "\n${C_P}[PORT SCAN]${C_R} -> $1"
    for p in 21 22 53 80 443 445 3306 8080; do timeout 1 bash -c "echo >/dev/tcp/$1/$p" 2>/dev/null && echo -e "  ${C_G}[OPEN]${C_R} $p"; done
    echo ""
}
hash() {
    [ -z "$1" ] && echo "Contoh: hash teks" && return
    printf "\n${C_C}Base64:${C_R} %s\n${C_C}MD5   :${C_R} %s\n${C_C}SHA256:${C_R} %s\n\n" "$(printf '%s' "$*"|base64)" "$(printf '%s' "$*"|md5sum|awk '{print $1}')" "$(printf '%s' "$*"|sha256sum|awk '{print $1}')"
}
sherlock() { PYTHONPATH="$HOME/sherlock" python3 -m sherlock_project "$@"; }
