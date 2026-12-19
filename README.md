# iText DITO SDK 2.4.2 (Docker ARM64 / AMD64)

Docker setup สำหรับรัน **iText DITO SDK PDF Producer API 2.4.2** แบบ Native บน Apple Silicon (ARM64) และ AMD64 ด้วย `bellsoft/liberica-openjre-alpine:17.0.19`

> **หมายเหตุด้านความปลอดภัย (Local Lab Only):**
> 1. **ห้าม commit ไฟล์ `config/license.json` ขึ้น Git เด็ดขาด** (ถูกป้องกันไว้ใน `.gitignore`, `.dockerignore` และ Gitleaks CI แล้ว)
> 2. `dito-sdk-docker.jar` (2.4.2, ปี 2022) มี dependency ภายในติด CVE สำคัญหลายรายการ (เช่น `commons-text 1.8` CVE-2022-42889, `snakeyaml 1.30` CVE-2022-1471, `batik 1.14`, `jackson-databind 2.13.3`, `jetty 9.4` EOL)
> โปรเจ็คนี้จัดทำเพื่อใช้ **เรียนรู้และทดสอบบนเครื่อง Local เท่านั้น** โดยผูกพอร์ตไว้เฉพาะ `127.0.0.1` สำหรับ Production ควรอัปเกรดเป็น iText DITO เวอร์ชันล่าสุดจาก iText Customer Portal

## การเตรียมไฟล์ก่อนใช้งาน

ไฟล์ binary เชิงพาณิชย์และ license ไม่ได้ถูกเก็บไว้ใน Git ให้เตรียมไฟล์ดังนี้:

1. วางไฟล์ `dito-sdk-docker.jar` (เวอร์ชัน 2.4.2) ไว้ที่ root ของโปรเจ็คนี้
2. คัดลอกไฟล์ license ตัวอย่างแล้วใส่ค่า license จริงของคุณ:
   ```bash
   cp config/license.json.example config/license.json
   # แก้ไข config/license.json ด้วยไฟล์ license ที่ได้จาก iText
   ```

## วิธีรันด้วย Docker Compose

```bash
# Build และรันในโหมด background
docker compose up -d --build

# ดู log แบบเรียลไทม์
docker compose logs -f

# ตรวจสอบสถานะ Healthcheck & SDK Status
curl -s http://127.0.0.1:8071/healthcheck
curl -s http://127.0.0.1:8070/api/status

# หยุดการทำงาน
docker compose down
```

### สำหรับผู้ใช้ Podman บน Linux ที่มี SELinux

```bash
podman compose -f docker-compose.yml -f docker-compose.podman.yml up -d --build
```

## Endpoints

| Service | URL | คำอธิบาย |
|---|---|---|
| SDK REST API | `http://127.0.0.1:8070/api/status` | ตรวจสอบสถานะ SDK |
| Swagger Docs | `http://127.0.0.1:8070/api/docs/` | เอกสาร OpenAPI/Swagger |
| PDF Producer API | `POST http://127.0.0.1:8070/api/pdf-producer` | สร้าง PDF จาก `.dito` template + JSON data |
| Admin / Healthcheck | `http://127.0.0.1:8071/healthcheck` | Dropwizard Admin & Healthcheck |

## การสแกนช่องโหว่ (Optional สำหรับบทเรียน DevSecOps)

```bash
# ตรวจ secret ใน Git
gitleaks detect --source . --redact -v

# สแกน Docker image หลัง build (ต้องติดตั้ง trivy)
trivy image docker.io/jaturon2526/itext-dito-sdk-mac-arm64:2.4.2
```
