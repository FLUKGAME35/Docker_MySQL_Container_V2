# Dockerfile สำหรับ MySQL
# รับเวอร์ชันจาก build arg (ส่งมาจาก .env ผ่าน docker-compose)
ARG MYSQL_VERSION=8.0
FROM mysql:${MYSQL_VERSION}

# ค่า charset/collation และ command หลัก ถูกกำหนดจาก docker-compose แล้ว
# ถ้าจะใช้ Dockerfile นี้เดี่ยวๆ ก็ยัง run ได้ตามปกติ

EXPOSE 3306