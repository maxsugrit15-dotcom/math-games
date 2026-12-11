#!/bin/sh
# เริ่มโปรแกรมทำหนังสือในคอนเทนเนอร์
set -e
PORT="${PORT:-8765}"

# 1) ติดตั้งฟอนต์ที่ครูวางไว้ใน /fonts (เช่น THSarabunNew*.ttf)
if ls /fonts/*.ttf /fonts/*.otf >/dev/null 2>&1; then
  mkdir -p /usr/local/share/fonts/kk
  cp -f /fonts/*.ttf /fonts/*.otf /usr/local/share/fonts/kk/ 2>/dev/null || true
fi
fc-cache -f >/dev/null
fc-list | grep -qi "sarabun" \
  && echo "[kk] พบฟอนต์ TH Sarabun New" \
  || echo "[kk] ⚠ ไม่พบ TH Sarabun New — วางไฟล์ .ttf ในโฟลเดอร์ fonts แล้วรีสตาร์ท"

# 2) ติดตั้งไลบรารีของโปรแกรม (ถ้ามี) — ทำครั้งแรกครั้งเดียว
cd /app
if [ -f requirements.txt ] && [ ! -f .kk-pip-done ]; then
  pip3 install --break-system-packages -r requirements.txt && touch .kk-pip-done
fi
if [ -f package.json ] && [ ! -d node_modules ]; then
  npm install --omit=dev
fi

# 3) หาคำสั่งเริ่มโปรแกรม (ตั้งเองได้ด้วยตัวแปร START_CMD)
if [ -z "$START_CMD" ]; then
  for f in server.py app.py main.py; do
    [ -f "$f" ] && START_CMD="python3 $f" && break
  done
  [ -z "$START_CMD" ] && [ -f package.json ] && START_CMD="npm start"
  [ -z "$START_CMD" ] && [ -f server.js ] && START_CMD="node server.js"
fi
if [ -z "$START_CMD" ]; then
  echo "[kk] ✖ ไม่พบไฟล์โปรแกรมใน /app — คัดลอกโค้ดลงโฟลเดอร์ app หรือตั้ง START_CMD"
  sleep 60; exit 1
fi

# 4) เริ่มโปรแกรม แล้วตรวจว่ามันฟังที่ไหน
#    ถ้าฟังแค่ 127.0.0.1 (เครื่องอื่นเข้าไม่ได้) จะเปิดทางต่อให้อัตโนมัติ ไม่ต้องแก้โค้ด
export BROWSER=true   # กันโปรแกรมพยายามเปิดเบราว์เซอร์ในเซิร์ฟเวอร์
echo "[kk] เริ่ม: $START_CMD"
sh -c "$START_CMD" &
APP=$!
trap 'kill $APP 2>/dev/null' TERM INT

HEXPORT=$(printf '%04X' "$PORT")
i=0
while [ $i -lt 120 ] && kill -0 $APP 2>/dev/null; do
  L=$(awk -v p=":$HEXPORT" '$4=="0A" && substr($2,length($2)-4)==p {print $2}' /proc/net/tcp /proc/net/tcp6 2>/dev/null)
  if [ -n "$L" ]; then
    if echo "$L" | grep -q '^0100007F:'; then
      IP=$(hostname -i | awk '{print $1}')
      socat TCP-LISTEN:"$PORT",bind="$IP",fork,reuseaddr TCP:127.0.0.1:"$PORT" &
      echo "[kk] โปรแกรมฟังแค่ 127.0.0.1 → เปิดทางต่อจาก $IP:$PORT ให้แล้ว"
    fi
    echo "[kk] พร้อมใช้งาน: http://<IP ของ NAS>:$PORT"
    break
  fi
  i=$((i+1)); sleep 1
done
wait $APP
