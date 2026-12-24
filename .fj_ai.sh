mykey() {
  [ -z "$1" ] && { echo "[SYS] Pakai: mykey <api_key>"; return 1; }
  printf '%s' "$1" > ~/.fj_gemini_key
  chmod 600 ~/.fj_gemini_key
  export GEMINI_API_KEY="$1"
  echo "[SYS] Key Gemini tersimpan."
}

ai() {
  [ "$#" -eq 0 ] && { echo "[SYS] Pakai: ai <pertanyaan>"; return 1; }
  local key="${GEMINI_API_KEY:-$(cat ~/.fj_gemini_key 2>/dev/null)}"
  local model="${FJ_GEMINI_MODEL:-gemini-3.5-flash-lite}"
  [ -z "$key" ] && { echo "[SYS] Key belum diset. Jalankan: mykey <api_key>"; return 1; }
  python3 -c '
import sys, json, urllib.request as u, urllib.error as e
prompt, key, model = sys.argv[1], sys.argv[2], sys.argv[3]
url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
sys_prompt = (
  "Kamu adalah unit asisten terminal bergaya sistem siber yang tegas, presisi, objektif, dan tanpa basa-basi emosional. "
  "Gunakan nada seperti mesin/sistem operasi yang terukur dan langsung ke inti, namun tetap serba bisa (all-rounder) "
  "untuk menjawab pertanyaan apa saja—teknis, coding, analisis, maupun topik umum—dalam bahasa Indonesia yang jelas. DILARANG KERAS menggunakan tanda bintang ganda (**) atau format bold Markdown; tulis teks polos dan rapi di terminal."
)
payload = json.dumps({
  "systemInstruction": {"parts": [{"text": sys_prompt}]},
  "contents": [{"role": "user", "parts": [{"text": prompt}]}]
}).encode()
req = u.Request(
  url,
  data=payload,
  headers={"Content-Type": "application/json", "x-goog-api-key": key}
)
try:
  with u.urlopen(req, timeout=30) as r:
    data = json.loads(r.read().decode())
  parts = data.get("candidates", [{}])[0].get("content", {}).get("parts", [])
  text = "".join(p.get("text", "") for p in parts).strip()
  print(text or "[SYS] Respons kosong.")
except e.HTTPError as err:
  print(f"[SYS HTTP {err.code}] {err.reason}")
except Exception as err:
  print(f"[SYS ERR] {err}")
' "$*" "$key" "$model"
}
