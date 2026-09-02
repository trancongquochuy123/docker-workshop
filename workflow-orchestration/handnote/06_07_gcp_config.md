# Kestra Secrets + GCP Service Account

## 1. TL;DR

Khi dùng Kestra với GCP, **không nên hardcode Service Account JSON vào workflow**.

Cách đã thực hiện:

```text
GCP Service Account JSON
        ↓
my-cred.json
        ↓
Base64 encode
        ↓
.env_encoded
        ↓
Docker Compose
        ↓
Kestra Secret
        ↓
{{ secret('GCP_CREDS') }}
        ↓
GCP Plugin
        ↓
GCS / BigQuery
```

Trong đó:

* **KV Store** → lưu configuration không nhạy cảm.
* **Secret** → lưu credential nhạy cảm.
* `.env_encoded` → truyền Secret vào Kestra thông qua Docker Compose.
* `my-cred.json` → GCP Service Account credential.

---

# 2. Phân biệt KV Store và Secret

## KV Store

Dùng cho các giá trị configuration bình thường:

```text
GCP_PROJECT_ID
GCP_LOCATION
GCP_BUCKET_NAME
GCP_DATASET
```

Ví dụ:

```yaml
- id: gcp_project_id
  type: io.kestra.plugin.core.kv.Set
  key: GCP_PROJECT_ID
  kvType: STRING
  value: dtc-de-course-500609
```

Lấy giá trị:

```yaml
{{ kv('GCP_PROJECT_ID') }}
```

---

## Secret

Dùng cho thông tin nhạy cảm:

```text
Service Account JSON
Private Key
API Key
Password
Access Token
```

Lấy Secret:

```yaml
{{ secret('GCP_CREDS') }}
```

### Không nên

```yaml
value: "private-key-here"
```

hoặc:

```yaml
serviceAccount: "..."
```

trực tiếp trong workflow.

---

# 3. File GCP Service Account

File credential:

```text
/workspaces/docker-workshop/docker-terraform/terraform/terra-demo/key/my-cred.json
```

Đây là file JSON được tải từ GCP Service Account.

Ví dụ cấu trúc:

```json
{
  "type": "service_account",
  "project_id": "...",
  "private_key_id": "...",
  "private_key": "...",
  "client_email": "...",
  "client_id": "..."
}
```

> Không commit file này lên GitHub.

---

# 4. Tạo `.env_encoded`

Thay vì đưa JSON trực tiếp vào Docker Compose, encode JSON thành Base64.

Command:

```bash
echo "SECRET_GCP_CREDS=$(base64 -w 0 /workspaces/docker-workshop/docker-terraform/terraform/terra-demo/key/my-cred.json)" > .env_encoded
```

Kết quả:

```env
SECRET_GCP_CREDS=eyJ0eXBlIjoi...
```

Trong đó:

```text
SECRET_
```

là prefix để Kestra nhận diện Secret.

Còn:

```text
GCP_CREDS
```

là tên Secret.

Do đó:

```env
SECRET_GCP_CREDS=...
```

được sử dụng trong workflow bằng:

```yaml
{{ secret('GCP_CREDS') }}
```

### Quy tắc cần nhớ

```text
Docker environment variable:
SECRET_GCP_CREDS

Kestra expression:
secret('GCP_CREDS')
```

**Không viết:**

```yaml
{{ secret('SECRET_GCP_CREDS') }}
```

---

# 5. Tại sao dùng Base64?

JSON credential có nhiều ký tự đặc biệt và nhiều dòng.

Ví dụ:

```json
{
  "private_key": "-----BEGIN PRIVATE KEY-----\n..."
}
```

Base64 biến nó thành một chuỗi:

```text
eyJ0eXBlIjoi...
```

Điều này giúp dễ truyền qua environment variable.

Pipeline:

```text
JSON
 ↓
UTF-8 bytes
 ↓
Base64
 ↓
Environment Variable
 ↓
Kestra Secret
```

> Base64 **không phải encryption**. Nó chỉ là encoding. Vì vậy `.env_encoded` vẫn phải được bảo vệ.

---

# 6. Docker Compose

Trong `docker-compose.yml`, thay vì hardcode Secret:

```yaml
environment:
  SECRET_GCP_CREDS: ...
```

sử dụng:

```yaml
env_file:
  - .env_encoded
```

Ví dụ:

```yaml
services:
  kestra:
    image: kestra/kestra:latest

    env_file:
      - .env_encoded
```

Docker Compose sẽ đọc:

```text
.env_encoded
```

và truyền:

```text
SECRET_GCP_CREDS
```

vào container Kestra.

---

# 7. Kiểm tra Docker Compose

Sau khi sửa `docker-compose.yml`:

```bash
docker compose config
```

Nếu không có lỗi YAML/configuration → có thể tiếp tục.

Kiểm tra container:

```bash
docker compose ps
```

---

# 8. Restart Kestra

Secret từ environment được load khi container khởi động.

Vì vậy sau khi thay đổi `.env_encoded`:

```bash
docker compose down
```

Sau đó:

```bash
docker compose up -d
```

Kiểm tra:

```bash
docker compose ps
```

---

# 9. Tạo KV Store cho GCP

Flow:

```yaml
id: 06_gcp_kv
namespace: zoomcamp

tasks:
  - id: gcp_project_id
    type: io.kestra.plugin.core.kv.Set
    key: GCP_PROJECT_ID
    kvType: STRING
    value: dtc-de-course-500609

  - id: gcp_location
    type: io.kestra.plugin.core.kv.Set
    key: GCP_LOCATION
    kvType: STRING
    value: europe-west2

  - id: gcp_bucket_name
    type: io.kestra.plugin.core.kv.Set
    key: GCP_BUCKET_NAME
    kvType: STRING
    value: your-unique-bucket-name

  - id: gcp_dataset
    type: io.kestra.plugin.core.kv.Set
    key: GCP_DATASET
    kvType: STRING
    value: zoomcamp
```

## Các giá trị

| Key               | Ý nghĩa              | Sensitive? |
| ----------------- | -------------------- | ---------- |
| `GCP_PROJECT_ID`  | GCP Project ID       | Không      |
| `GCP_LOCATION`    | Region/location      | Không      |
| `GCP_BUCKET_NAME` | GCS bucket           | Không      |
| `GCP_DATASET`     | BigQuery dataset     | Không      |
| `GCP_CREDS`       | Service Account JSON | **Có**     |

---

# 10. GCP Setup Flow

Flow bạn đang chạy:

```yaml
id: 07_gcp_setup
namespace: zoomcamp

tasks:
  - id: create_gcs_bucket
    type: io.kestra.plugin.gcp.gcs.CreateBucket
    ifExists: SKIP
    storageClass: REGIONAL
    name: "{{kv('GCP_BUCKET_NAME')}}"

  - id: create_bq_dataset
    type: io.kestra.plugin.gcp.bigquery.CreateDataset
    name: "{{kv('GCP_DATASET')}}"
    ifExists: SKIP

pluginDefaults:
  - type: io.kestra.plugin.gcp
    values:
      serviceAccount: "{{secret('GCP_CREDS')}}"
      projectId: "{{kv('GCP_PROJECT_ID')}}"
      location: "{{kv('GCP_LOCATION')}}"
      bucket: "{{kv('GCP_BUCKET_NAME')}}"
```

---

# 11. Hiểu `pluginDefaults`

Thay vì lặp lại credential/config trong từng task:

```yaml
pluginDefaults:
  - type: io.kestra.plugin.gcp
    values:
      serviceAccount: "{{secret('GCP_CREDS')}}"
      projectId: "{{kv('GCP_PROJECT_ID')}}"
      location: "{{kv('GCP_LOCATION')}}"
      bucket: "{{kv('GCP_BUCKET_NAME')}}"
```

Kestra áp dụng các giá trị mặc định này cho GCP plugins.

Các task:

```text
CreateBucket
CreateDataset
...
```

có thể sử dụng configuration chung.

---

# 12. Lỗi đã gặp

Bạn gặp:

```text
Cannot find secret for key 'GCP_CREDS'.
```

Nguyên nhân:

Workflow gọi:

```yaml
{{secret('GCP_CREDS')}}
```

nhưng Kestra không có Secret tương ứng.

---

# 13. Nguyên nhân thường gặp

### Case 1 — Sai tên Secret

Nếu `.env_encoded`:

```env
SECRET_GOOGLE_CREDENTIALS=...
```

thì phải dùng:

```yaml
{{secret('GOOGLE_CREDENTIALS')}}
```

Không phải:

```yaml
{{secret('GCP_CREDS')}}
```

---

### Case 2 — Chưa restart container

Sau khi sửa:

```text
.env_encoded
```

phải:

```bash
docker compose down
docker compose up -d
```

---

### Case 3 — `env_file` sai vị trí

Phải nằm trong service Kestra:

```yaml
services:
  kestra:
    env_file:
      - .env_encoded
```

---

# 14. Debug checklist

Khi Kestra báo:

```text
Cannot find secret for key 'GCP_CREDS'
```

kiểm tra theo thứ tự:

### Step 1

```bash
cat .env_encoded
```

Có:

```text
SECRET_GCP_CREDS=...
```

không?

### Step 2

Kiểm tra `docker-compose.yml`:

```yaml
env_file:
  - .env_encoded
```

### Step 3

Restart:

```bash
docker compose down
docker compose up -d
```

### Step 4

Kiểm tra:

```bash
docker compose ps
```

### Step 5

Kiểm tra workflow:

```yaml
serviceAccount: "{{secret('GCP_CREDS')}}"
```

Tên phải khớp:

```text
.env_encoded
        ↓
SECRET_GCP_CREDS
        ↓
secret('GCP_CREDS')
```

---

# 15. Security

Các file sau **không được commit**:

```text
my-cred.json
.env
.env_encoded
```

Thêm vào `.gitignore`:

```gitignore
.env
.env_encoded
*.json
```

Kiểm tra:

```bash
git status
```

Nếu credential đã từng bị commit lên GitHub, chỉ xóa file khỏi repository **không đủ**. Service Account key cần được revoke/delete và tạo key mới.

---

# 16. Mental Model

Hãy nhớ 3 loại dữ liệu:

```text
                    Kestra
                      │
        ┌─────────────┴─────────────┐
        │                           │
    KV Store                     Secret
        │                           │
        │                           │
 GCP_PROJECT_ID              GCP_CREDS
 GCP_LOCATION                     │
 GCP_BUCKET_NAME                  │
 GCP_DATASET                      ↓
                              my-cred.json
```

### KV

```yaml
{{kv('GCP_PROJECT_ID')}}
```

→ Configuration.

### Secret

```yaml
{{secret('GCP_CREDS')}}
```

→ Credential.

---

# 17. Cheat Sheet

### Encode GCP JSON

```bash
base64 -w 0 /path/to/my-cred.json
```

### Tạo Secret environment variable

```bash
echo "SECRET_GCP_CREDS=$(base64 -w 0 /path/to/my-cred.json)" > .env_encoded
```

### Docker Compose

```yaml
env_file:
  - .env_encoded
```

### Lấy KV

```yaml
{{kv('GCP_PROJECT_ID')}}
```

### Lấy Secret

```yaml
{{secret('GCP_CREDS')}}
```

### Restart

```bash
docker compose down
docker compose up -d
```

### Check

```bash
docker compose ps
```

---

# 18. 1-Minute Review

**Q: GCP credentials lưu ở đâu?**

→ Secret.

**Q: Project ID lưu ở đâu?**

→ KV Store.

**Q: Tại sao JSON được Base64 encode?**

→ Để dễ truyền qua environment variable; Base64 không phải encryption.

**Q: `SECRET_GCP_CREDS` tương ứng với gì?**

→ `secret('GCP_CREDS')`.

**Q: Sau khi sửa `.env_encoded` cần làm gì?**

```bash
docker compose down
docker compose up -d
```

**Q: Vì sao gặp `Cannot find secret for key 'GCP_CREDS'`?**

→ Kestra không tìm thấy Secret có key `GCP_CREDS`, thường do sai tên, chưa truyền `.env_encoded`, hoặc container chưa được restart.

**Core pattern cần nhớ:**

```text
GCP JSON
   ↓
Base64
   ↓
SECRET_GCP_CREDS
   ↓
.env_encoded
   ↓
Docker Compose
   ↓
Kestra
   ↓
{{secret('GCP_CREDS')}}
   ↓
GCP Plugin
   ↓
GCS / BigQuery
```
    