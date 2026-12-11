# ติดตั้งโปรแกรมทำหนังสือรวมโจทย์ บน Synology DS725+

DS725+ ใช้ CPU AMD Ryzen (x86_64) และรองรับ **Container Manager** (Docker) ใน DSM 7.2 ขึ้นไป
หลังติดตั้งเสร็จ เปิดใช้จากคอม ไอแพด หรือมือถือในวง LAN ได้ที่ `http://<IP ของ NAS>:8765`

## สิ่งที่ต้องเตรียม
1. **โค้ดโปรแกรมทำหนังสือ** โฟลเดอร์เดียวกับที่ใช้รันบนคอมตอนนี้ (ที่เปิดเป็น `localhost:8765`)
2. **ฟอนต์ TH Sarabun New** ไฟล์ `THSarabunNew.ttf`, `THSarabunNew Bold.ttf`, `THSarabunNew Italic.ttf`, `THSarabunNew BoldItalic.ttf`
3. ไฟล์ในโฟลเดอร์ `nas/` นี้: `Dockerfile`, `entrypoint.sh`, `docker-compose.yml`

## ขั้นที่ 1: ติดตั้ง Container Manager
DSM → **Package Center** → ค้นหา **Container Manager** → ติดตั้ง

## ขั้นที่ 2: วางไฟล์ลง NAS
เปิด **File Station** แล้วสร้างโฟลเดอร์ `docker/kk-book` (DSM สร้าง shared folder `docker` ให้ตอนติดตั้ง Container Manager)

```
docker/kk-book/
├── Dockerfile
├── entrypoint.sh
├── docker-compose.yml
├── app/      ← คัดลอกโค้ดโปรแกรมทั้งหมดมาไว้ที่นี่ (ไฟล์โจทย์และ PDF จะเก็บที่นี่ด้วย)
└── fonts/    ← วางไฟล์ THSarabunNew*.ttf ที่นี่
```

## ขั้นที่ 3: สร้างโปรเจกต์
Container Manager → **Project** → **Create**
- Project name: `kk-book`
- Path: เลือก `docker/kk-book`
- Source: **Use existing docker-compose.yml**
- กด Next ไปจนจบ แล้วกด **Done**

การสร้างครั้งแรกใช้เวลาประมาณ 5–15 นาที เพราะต้องดาวน์โหลด TeX Live (ราว 1.5–2 GB)

## ขั้นที่ 4: เปิดใช้งาน
1. ดู IP ของ NAS ได้ที่ Control Panel → Network → Network Interface (เช่น `192.168.1.50`)
2. เปิดเบราว์เซอร์จากเครื่องไหนก็ได้ในวงเดียวกัน แล้วไปที่ `http://192.168.1.50:8765`

ถ้าเปิดไม่ขึ้น ให้ดู Container Manager → Container → `kk-book` → **Log** ซึ่งจะบอกเป็นภาษาไทยว่าติดตรงไหน

## ข้อควรรู้
- **ไม่ต้องแก้โค้ดเดิม** ถ้าโปรแกรมฟังแค่ `127.0.0.1` สคริปต์จะเปิดทางให้เครื่องอื่นเข้าได้อัตโนมัติ
- **ปุ่ม "ปิดโปรแกรม"** กดแล้วโปรแกรมจะเปิดขึ้นใหม่เองภายในไม่กี่วินาที (ตั้ง `restart: always` ไว้)
- **ปุ่ม "เปิด PDF"** ถ้าโปรแกรมเปิด PDF ด้วยโปรแกรมของเครื่อง จะไม่เด้งบนจอเรา เพราะรันอยู่บน NAS ให้ใช้พรีวิวในหน้าเว็บ หรือดาวน์โหลดไฟล์แทน
- **หาคำสั่งเริ่มโปรแกรมไม่เจอ** สคริปต์จะลอง `server.py`, `app.py`, `main.py`, `package.json`, `server.js` ตามลำดับ ถ้าไม่ตรง ให้เปิด `docker-compose.yml` แล้วแก้บรรทัด `START_CMD` เช่น `START_CMD=python3 kk_book.py`
- **ใช้ไลบรารี Python/Node เพิ่ม** ถ้ามี `requirements.txt` หรือ `package.json` ระบบจะติดตั้งให้ตอนเริ่มครั้งแรก
- **ใช้จากนอกบ้านหรือนอกโรงเรียน** อย่าเปิดพอร์ต 8765 ออกอินเทอร์เน็ตตรง ๆ ให้ใช้ **Tailscale** (มีใน Package Center) หรือ VPN Server ของ Synology แทน
- **สำรองข้อมูล** งานทั้งหมดอยู่ใน `docker/kk-book/app` ตั้ง Hyper Backup หรือ Snapshot ที่โฟลเดอร์นี้ได้เลย

## อัปเดตโปรแกรม
- **แก้โค้ด**: คัดลอกไฟล์ใหม่ทับใน `app/` แล้วไปที่ Container Manager → Project → `kk-book` → **Action → Restart**
- **แก้ Dockerfile**: กด **Action → Build** แล้วกด Start ใหม่
