# 🐳 Docker_MySQL_Container

โปรเจคนี้เป็นแบบฝึกหัดสร้าง **ฐานข้อมูล MySQL 8.0** พร้อมหน้าจัดการ **phpMyAdmin** ด้วย **Docker** ทั้งหมด โดยข้อมูลจะถูกเก็บถาวรไว้ใน **Volume** ไม่หายแม้ลบ Container และตั้งค่าต่างๆ ผ่านไฟล์ `.env` ที่เดียว

> เป้าหมายการเรียนรู้: เข้าใจ Dockerfile, Docker Compose, Environment Variable, Volume, Network และวงจรชีวิตของ Container ตั้งแต่สร้างจนตรวจสอบการทำงาน

---

## 📋 สิ่งที่ต้องมีก่อนเริ่ม (Prerequisites)

- ติดตั้ง **Docker Desktop** (Windows / macOS) หรือ **Docker Engine + Docker Compose** (Linux) ให้เรียบร้อย
- ตรวจสอบว่า Docker พร้อมใช้งาน โดยเปิด Terminal แล้วพิมพ์:

```bash
docker --version
docker compose version
```

ถ้าขึ้นเลขเวอร์ชันแปลว่าพร้อมแล้วครับ

---

## 🗂️ โครงสร้างโปรเจค (Project Structure)

เมื่อทำเสร็จ โฟลเดอร์จะมีหน้าตาแบบนี้:

```
Docker_MySQL_Container/
├── .env               # เก็บค่าตั้งต่างๆ (รหัสผ่าน, port, เวอร์ชัน) — ค่าจริง
├── .env.example       # แม่แบบของ .env ไว้แชร์ (ไม่มีรหัสจริง)
├── .gitignore         # กันไม่ให้ .env จริงหลุดขึ้น git
├── Dockerfile         # สูตรสร้าง image ของ MySQL
├── docker-compose.yml # ไฟล์ควบคุมทั้ง MySQL + phpMyAdmin
└── README.md          # คู่มือนี้
```

---

# 🛠️ ขั้นตอนการสร้างโปรเจค

## ขั้นที่ 1: สร้างโฟลเดอร์โปรเจค

```bash
mkdir Docker_MySQL_Container
cd Docker_MySQL_Container
```

**ทำไมต้องสร้างไฟล์นี้** เราต้องการโฟลเดอร์แยกเป็นสัดส่วน เพราะ Docker Compose จะอ่านไฟล์ `.env` และ `docker-compose.yml` จากโฟลเดอร์ที่เรารันคำสั่งโดยอัตโนมัติ

---

## ขั้นที่ 2: สร้างไฟล์ `.env`

สร้างไฟล์ชื่อ `.env` แล้วใส่โค้ดนี้:

```dotenv
# ==========================================
#  MySQL Configuration
# ==========================================
MYSQL_VERSION=8.0
MYSQL_ROOT_PASSWORD=admin@3585
MYSQL_CONTAINER_NAME=mysql_db

# ตั้งค่า database / user เริ่มต้น (ถ้าไม่ต้องการ ปล่อยว่างไว้ได้)
# MYSQL_DATABASE=mydb
# MYSQL_USER=appuser
# MYSQL_PASSWORD=userpass

# Charset
MYSQL_CHARSET=utf8mb4
MYSQL_COLLATION=utf8mb4_unicode_ci

# ==========================================
#  phpMyAdmin Configuration
# ==========================================
PMA_VERSION=latest
PMA_CONTAINER_NAME=phpmyadmin_web
PMA_PORT=8080
PMA_UPLOAD_LIMIT=100M

# ==========================================
#  Volume & Network
# ==========================================
MYSQL_VOLUME_NAME=mysql_data
NETWORK_NAME=db_network
```

**ทำไมต้องสร้างไฟล์นี้** ไฟล์ `.env` (Environment File) คือที่เก็บ "ค่าตั้งตัวแปร" ทั้งหมดของโปรเจคไว้ที่เดียว เช่น รหัสผ่าน เวอร์ชัน หมายเลข port ทำให้เวลาอยากแก้อะไร เราแก้ที่ไฟล์นี้ไฟล์เดียว ไม่ต้องไปไล่แก้ในไฟล์อื่น และยังปลอดภัยกว่า เพราะเราสามารถกันไม่ให้ไฟล์นี้หลุดขึ้น git ได้ (ในขั้นถัดไป)

> 📌 **utf8mb4** คือชุดตัวอักษรที่รองรับภาษาไทยและ emoji ได้ครบ เราจึงตั้งไว้เป็นค่าเริ่มต้น

---

## ขั้นที่ 3: สร้างไฟล์ `.env.example`

สร้างไฟล์ชื่อ `.env.example` เนื้อหาเหมือน `.env` ทุกอย่าง **ยกเว้นรหัสผ่านให้ใส่เป็นค่าหลอก**:

```dotenv
MYSQL_VERSION=8.0
MYSQL_ROOT_PASSWORD=changeme
MYSQL_CONTAINER_NAME=mysql_db

# MYSQL_DATABASE=mydb
# MYSQL_USER=appuser
# MYSQL_PASSWORD=userpass

MYSQL_CHARSET=utf8mb4
MYSQL_COLLATION=utf8mb4_unicode_ci

PMA_VERSION=latest
PMA_CONTAINER_NAME=phpmyadmin_web
PMA_PORT=8080
PMA_UPLOAD_LIMIT=100M

MYSQL_VOLUME_NAME=mysql_data
NETWORK_NAME=db_network
```

**ทำไมต้องสร้างไฟล์นี้** เวลาแชร์โปรเจคให้เพื่อนหรืออัปขึ้น git เราจะ **ไม่แชร์ `.env` จริง** (เพราะมีรหัสผ่าน) แต่จะแชร์ `.env.example` แทน เพื่อให้คนอื่นรู้ว่าต้องตั้งค่าตัวแปรอะไรบ้าง แล้วเขาค่อยก๊อปไปสร้าง `.env` ของตัวเอง

---

## ขั้นที่ 4: สร้างไฟล์ `.gitignore`

```gitignore
# อย่า commit .env จริง (มีรหัสผ่าน) ขึ้น git
.env

# commit ได้เฉพาะ .env.example ที่เป็นแม่แบบ
!.env.example
```

**ทำไมต้องสร้างไฟล์นี้** `.gitignore` เป็นไฟล์บอก git ว่า "ไฟล์ไหนห้ามเก็บ" เราสั่งให้มันข้าม `.env` (ที่มีรหัสจริง) แต่ยังเก็บ `.env.example` ได้ตามปกติ เป็นนิสัยด้านความปลอดภัยที่ดีที่ควรทำทุกโปรเจค

---

## ขั้นที่ 5: สร้างไฟล์ `Dockerfile`

```dockerfile
# Dockerfile สำหรับ MySQL
# รับเวอร์ชันจาก build arg (ส่งมาจาก .env ผ่าน docker-compose)
ARG MYSQL_VERSION=8.0
FROM mysql:${MYSQL_VERSION}

# ค่า charset/collation และ command หลัก ถูกกำหนดจาก docker-compose แล้ว
# ถ้าจะใช้ Dockerfile นี้เดี่ยวๆ ก็ยัง run ได้ตามปกติ

EXPOSE 3306
```

**ทำไมต้องสร้างไฟล์นี้** `Dockerfile` คือ "สูตร" ในการสร้าง image ของเราเอง

- `ARG MYSQL_VERSION=8.0` — ประกาศตัวแปรตอน build เพื่อให้เลือกเวอร์ชัน MySQL จาก `.env` ได้
- `FROM mysql:${MYSQL_VERSION}` — เอา image MySQL อย่างเป็นทางการมาเป็นฐาน
- `EXPOSE 3306` — ประกาศว่า container นี้ให้บริการที่ port 3306 (port มาตรฐานของ MySQL) *ภายในเครือข่าย Docker*

---

## ขั้นที่ 6: สร้างไฟล์ `docker-compose.yml`

นี่คือไฟล์หัวใจของโปรเจค ที่สั่งให้ทั้ง MySQL และ phpMyAdmin ทำงานร่วมกัน:

```yaml
services:
  # ===== MySQL 8.0 =====
  mysql:
    build:
      context: .
      args:
        MYSQL_VERSION: ${MYSQL_VERSION}
    image: mysql-custom:${MYSQL_VERSION}
    container_name: ${MYSQL_CONTAINER_NAME}
    restart: unless-stopped
    env_file: .env
    environment:
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      MYSQL_DATABASE: ${MYSQL_DATABASE:-}
      MYSQL_USER: ${MYSQL_USER:-}
      MYSQL_PASSWORD: ${MYSQL_PASSWORD:-}
    command:
      - "mysqld"
      - "--character-set-server=${MYSQL_CHARSET}"
      - "--collation-server=${MYSQL_COLLATION}"
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - db_network
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-p${MYSQL_ROOT_PASSWORD}"]
      interval: 10s
      timeout: 5s
      retries: 5

  # ===== phpMyAdmin =====
  phpmyadmin:
    image: phpmyadmin:${PMA_VERSION}
    container_name: ${PMA_CONTAINER_NAME}
    restart: unless-stopped
    ports:
      - "${PMA_PORT}:80"
    environment:
      PMA_HOST: ${MYSQL_CONTAINER_NAME}
      PMA_PORT: 3306
      UPLOAD_LIMIT: ${PMA_UPLOAD_LIMIT}
    depends_on:
      mysql:
        condition: service_healthy
    networks:
      - db_network

volumes:
  mysql_data:
    name: ${MYSQL_VOLUME_NAME}

networks:
  db_network:
    name: ${NETWORK_NAME}
    driver: bridge
```

**ทำไม? มาดูทีละส่วนกัน:**

### ส่วน `services` (บริการที่ต้องรัน)

เราสร้าง 2 service คือ `mysql` (ฐานข้อมูล) และ `phpmyadmin` (หน้าเว็บจัดการ)

**Service `mysql`:**

| บรรทัด | ความหมาย |
|--------|----------|
| `build` | สั่งให้ build จาก Dockerfile ในโฟลเดอร์นี้ พร้อมส่งเวอร์ชันเข้าไป |
| `container_name` | ตั้งชื่อ container เป็น `mysql_db` |
| `restart: unless-stopped` | ถ้า container ล่ม ให้เปิดใหม่อัตโนมัติ (เว้นแต่เราสั่งหยุดเอง) |
| `env_file: .env` | โหลดตัวแปรทั้งหมดจากไฟล์ `.env` |
| `MYSQL_DATABASE/USER/PASSWORD` | ถ้ากรอกใน `.env` จะสร้าง database + user ให้อัตโนมัติตอนสร้างครั้งแรก |
| `command` | สั่งเปิด MySQL พร้อมตั้ง charset เป็น utf8mb4 |
| `volumes` | ผูก volume `mysql_data` ไว้กับที่เก็บข้อมูลจริงของ MySQL |
| `networks` | ให้อยู่ในเครือข่ายเดียวกับ phpMyAdmin |
| `healthcheck` | เช็คทุก 10 วิว่า MySQL พร้อมทำงานหรือยัง |

> 📌 สังเกตว่า service `mysql` **ไม่มี `ports`** เพราะเราตั้งใจไม่เปิด port 3306 ออกสู่เครื่องภายนอก เพื่อความปลอดภัย ให้เข้าถึงผ่าน phpMyAdmin เท่านั้น

**Service `phpmyadmin`:**

| บรรทัด | ความหมาย |
|--------|----------|
| `ports: "8080:80"` | เปิดหน้าเว็บที่ `localhost:8080` (พอร์ต 80 ข้างใน map ออกมาเป็น 8080) |
| `PMA_HOST` | บอกว่าจะเชื่อมกับ MySQL container ตัวไหน (ชี้ด้วยชื่อ container) |
| `depends_on` + `condition: service_healthy` | รอให้ MySQL **พร้อมจริงๆ** ก่อนค่อยเปิด phpMyAdmin |

### ส่วน `volumes` (ที่เก็บข้อมูลถาวร)

`mysql_data` คือ **Volume** ที่ Docker สร้างไว้เก็บข้อมูลฐานข้อมูลจริงๆ **แม้เราลบ container ทิ้ง ข้อมูลก็ยังอยู่** เพราะมันแยกออกมาต่างหาก

### ส่วน `networks` (เครือข่ายภายใน)

`db_network` เป็นเครือข่ายส่วนตัวให้ 2 container คุยกันได้ โดยเรียกหากันด้วยชื่อ container ได้เลย ไม่ต้องใช้ IP

---

# 🚀 การรันและตรวจสอบ Container

## คำสั่งที่ 1: สร้างและเริ่มทำงาน

```bash
docker compose up -d --build
```

**อธิบายการทำงาน:**
- `up` — สร้างและเริ่ม container ทั้งหมดตามที่เขียนใน `docker-compose.yml`
- `-d` (detached) — รันเบื้องหลัง ไม่ค้าง terminal ไว้
- `--build` — สั่ง build image จาก Dockerfile ใหม่ก่อนรัน

เมื่อรันครั้งแรก Docker จะ: ดาวน์โหลด image → build → สร้าง volume + network → เริ่ม MySQL → รอจน MySQL พร้อม → เริ่ม phpMyAdmin

---

## คำสั่งที่ 2: ตรวจสอบสถานะ Container

```bash
docker compose ps
```

**อธิบาย:** แสดงรายการ container ที่กำลังรัน พร้อมสถานะ ควรเห็นทั้ง `mysql_db` และ `phpmyadmin_web` เป็นสถานะ `Up` (และ MySQL ขึ้น `healthy`)

ดู container ทั้งหมดในเครื่อง (รวมที่หยุดแล้ว):

```bash
docker ps -a
```

---

## คำสั่งที่ 3: ดู Log การทำงาน

```bash
docker compose logs -f mysql
```

**อธิบาย:**
- `logs` — ดูข้อความ log ที่ container พ่นออกมา (ไว้ดูว่ามี error ไหม)
- `-f` (follow) — ดูแบบ real-time ไหลตลอด (กด `Ctrl + C` เพื่อออก)

ถ้าจะดู log ของ phpMyAdmin ก็เปลี่ยนเป็น `docker compose logs -f phpmyadmin`

---

## คำสั่งที่ 4: เข้าใช้งาน phpMyAdmin

เปิดเบราว์เซอร์ไปที่:

```
http://localhost:8080
```

Login ด้วย:
- **Username:** `root`
- **Password:** `admin@3585`

---

## คำสั่งที่ 5: เข้าไปใน Container (สำหรับดูข้างใน)

```bash
docker exec -it mysql_db bash
```

**อธิบาย:**
- `exec` — สั่งให้รันคำสั่งภายใน container ที่กำลังทำงาน
- `-it` — เปิดโหมดโต้ตอบ (interactive terminal)
- `bash` — เปิด shell ข้างใน

พอเข้าไปแล้ว ลองเข้า MySQL โดยตรง:

```bash
mysql -u root -p
# แล้วพิมพ์รหัส admin@3585
```

พิมพ์ `exit` เพื่อออกจาก MySQL และ `exit` อีกครั้งเพื่อออกจาก container

---

# 🧹 คำสั่งจัดการ Container (Lifecycle)

| คำสั่ง | ความหมาย |
|--------|----------|
| `docker compose stop` | หยุด container ชั่วคราว (ข้อมูลและ container ยังอยู่) |
| `docker compose start` | เริ่ม container ที่หยุดไว้ใหม่ |
| `docker compose restart` | รีสตาร์ท container |
| `docker compose down` | ลบ container + network (แต่ **volume ยังอยู่** ข้อมูลไม่หาย) |
| `docker compose down -v` | ลบ container + network + **volume** (⚠️ ข้อมูลหายหมด!) |

---

# 🔍 คำสั่ง Docker พื้นฐานที่ควรรู้

```bash
docker images              # ดู image ทั้งหมดในเครื่อง
docker volume ls           # ดู volume ทั้งหมด (จะเห็น mysql_data)
docker network ls          # ดู network ทั้งหมด (จะเห็น db_network)
docker volume inspect mysql_data   # ดูรายละเอียด volume
docker stats               # ดูการใช้ CPU/RAM ของ container แบบ real-time
```

---

# 💡 เกร็ดความรู้เพิ่มเติม

### อยากสร้าง database อัตโนมัติ?
เปิด comment (`#`) ในไฟล์ `.env` แล้วใส่ค่า:
```dotenv
MYSQL_DATABASE=myschooldb
MYSQL_USER=student
MYSQL_PASSWORD=student123
```
ตอน container สร้าง **ครั้งแรก** มันจะสร้าง database และ user นี้ให้เลย

> ⚠️ **สำคัญ:** ค่าเหล่านี้มีผลเฉพาะตอน volume ยังว่าง (สร้างครั้งแรก) เท่านั้น ถ้าเคยรันไปแล้ว ต้องลบ volume เก่าก่อน (`docker compose down -v`) แล้วสร้างใหม่

### อยากเปลี่ยน port phpMyAdmin?
ถ้า port 8080 ชนกับโปรแกรมอื่น แก้ `PMA_PORT` ใน `.env` เป็นเลขอื่น เช่น `8888` แล้วรัน `docker compose up -d` ใหม่

### อยากเปลี่ยนเวอร์ชัน MySQL?
แก้ `MYSQL_VERSION` ใน `.env` (เช่น `5.7`) แล้วรัน `docker compose up -d --build` ใหม่

---

# 📝 สรุปขั้นตอนแบบสั้น (Cheat Sheet)

```bash
# 1. สร้างโฟลเดอร์และไฟล์ทั้ง 5 (.env, .env.example, .gitignore, Dockerfile, docker-compose.yml)
# 2. เข้าโฟลเดอร์
cd Docker_MySQL_Container

# 3. สร้างและรัน
docker compose up -d --build

# 4. ตรวจสอบ
docker compose ps

# 5. เปิดเบราว์เซอร์ http://localhost:8080  (root / admin@3585)
```

จบแล้วครับ! ขอให้สนุกกับการเรียน Docker 🎉