#!/data/data/com.termux/files/usr/bin/bash

# ============ GANTI DI SINI ============
UJI_USER="gthjang"        # username akun uji (yang benar-benar ada)
UJI_PASS_BENAR="asak321#"     # password akun uji
UJI_PASS_SALAH="asakkkk"
# =======================================

BASE="https://auth.roblox.com"
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"

warm() {
  local resp
  resp=$(curl -s -i -X POST "$BASE/v2/login" \
    -H "Content-Type: application/json" \
    -H "User-Agent: $UA" \
    -d '{}')
  CSRF=$(echo "$resp" | grep -i '^x-csrf-token:' | tr -d '\r' | awk '{print $2}')
  COOKIES=$(echo "$resp" | grep -i '^set-cookie:' | tr -d '\r' | sed 's/^[Ss]et-[Cc]ookie: //' | cut -d';' -f1 | paste -sd'; ' -)
}

post() {
  local url="$1" body="$2" out status bodystr
  out=$(curl -s -i -X POST "$url" \
    -H "Content-Type: application/json" \
    -H "User-Agent: $UA" \
    -H "X-CSRF-TOKEN: $CSRF" \
    -H "Cookie: $COOKIES" \
    -H "Origin: https://www.roblox.com" \
    -H "Referer: https://www.roblox.com/" \
    -d "$body")
  status=$(echo "$out" | head -1 | awk '{print $2}')
  bodystr=$(echo "$out" | sed -n '/^\r\{0,1\}$/,$p' | tail -n +2)
  echo "status=$status"
  echo "body=$bodystr"
}

run_test() {
  local name="$1" url="$2" body="$3"
  echo ""
  echo "===== $name ====="
  warm
  if [ -z "$CSRF" ] || [ -z "$COOKIES" ]; then
    echo "GAGAL warm-up: CSRF atau COOKIES kosong"
    return
  fi
  echo "-- percobaan 1 --"
  res=$(post "$url" "$body")
  echo "$res"
  # deteksi CSRF gagal
  if echo "$res" | grep -qE 'status=403|Token Validation Failed'; then
    echo "-- CSRF gagal, warm ulang & retry --"
    sleep 1
    warm
    res=$(post "$url" "$body")
    echo "$res"
  fi
  sleep 2
}

echo "========================"
echo " TES ROBOX AUTH API"
echo "========================"

run_test "A: password SALAH, username ASLI (harus code != 0 / 200)" \
  "$BASE/v2/passwords/validate" \
  "{\"username\":\"$UJI_USER\",\"password\":\"$UJI_PASS_SALAH\"}"

run_test "B: password BENAR, username ASLI (harus code = 0, message kosong)" \
  "$BASE/v2/passwords/validate" \
  "{\"username\":\"$UJI_USER\",\"password\":\"$UJI_PASS_BENAR\"}"

run_test "C: username NGAWUR (harus code = 0 = tersedia / tidak ada)" \
  "$BASE/v2/usernames/validate" \
  "{\"username\":\"zzz_user_ngawur_9x7q2\",\"birthday\":\"2000-01-01T00:00:00.000Z\",\"context\":0}"

run_test "D: username ASLI (harus code = 1 = sudah dipakai)" \
  "$BASE/v2/usernames/validate" \
  "{\"username\":\"$UJI_USER\",\"birthday\":\"2000-01-01T00:00:00.000Z\",\"context\":0}"

echo ""
echo "========================"
echo " SELESAI"
echo "========================"
