# Data Engineering — ETL vs ELT

## 1. TL;DR

### ETL

**ETL = Extract → Transform → Load**

```text
Source
  ↓
Extract
  ↓
Transform
  ↓
Load
  ↓
Destination
```

Trong pipeline trước:

```text
CSV trên GitHub
      ↓
   Extract
      ↓
Thêm unique IDs + filename
      ↓
   Transform
      ↓
PostgreSQL
      ↓
    Load
```

---

### ELT

**ELT = Extract → Load → Transform**

```text
Source
  ↓
Extract
  ↓
Load
  ↓
Data Lake
  ↓
Transform
  ↓
Data Warehouse
```

Trong bài này:

```text
GitHub CSV
    ↓
HTTP Request
    ↓
Google Cloud Storage
    ↓
Data Lake
    ↓
BigQuery
    ↓
Transform + Query
```

### ⭐ Ý tưởng cốt lõi

> **ETL:** Transform trước khi Load.
> **ELT:** Load dữ liệu trước, sau đó Transform trong hệ thống đích.

---

# 2. Learning Objectives

Sau bài này cần hiểu:

* ETL là gì?
* ELT là gì?
* ETL và ELT khác nhau ở đâu?
* Vì sao pipeline trước gặp vấn đề với Yellow Taxi dataset?
* Data Lake đóng vai trò gì?
* Google Cloud Storage được dùng như thế nào?
* BigQuery đóng vai trò gì?
* Vì sao ELT phù hợp với cloud và dữ liệu lớn?

---

# 3. Bối cảnh

Pipeline trước sử dụng:

```text
PostgreSQL
+
Kestra
+
CSV
```

Pipeline đã có:

* Extract dữ liệu CSV từ web.
* Transform dữ liệu.
* Thêm `unique IDs`.
* Thêm `filename`.
* Merge dữ liệu vào PostgreSQL.
* Schedule workflow.
* Backfill dữ liệu quá khứ.

Pipeline này là:

```text
ETL
```

---

# 4. ETL

## 4.1. Definition

**ETL = Extract → Transform → Load**

### Extract

Lấy dữ liệu từ source.

Trong bài:

```text
CSV file
stored on the web
```

Ví dụ:

```text
GitHub
   ↓
HTTP request
   ↓
CSV
```

---

## 4.2. Transform

Thay đổi hoặc bổ sung dữ liệu trước khi đưa vào destination.

Trong pipeline trước:

```text
CSV
 ↓
Add unique IDs
 ↓
Add filename
```

Sau đó mới đưa vào database.

---

## 4.3. Load

Đưa dữ liệu đã transform vào destination.

Trong bài:

```text
Transform
    ↓
PostgreSQL
```

PostgreSQL là nơi lưu trữ dữ liệu cuối cùng.

---

# 5. ETL Pipeline trong bài trước

Mental model:

```text
                  ETL
                   │
                   ▼
              Extract
                   │
                   ▼
              CSV file
                   │
                   ▼
              Transform
                   │
          ┌────────┴────────┐
          │                 │
    unique ID           filename
          │                 │
          └────────┬────────┘
                   ▼
                 Load
                   │
                   ▼
             PostgreSQL
```

---

# 6. Vấn đề với ETL trên máy cá nhân

Yellow Taxi dataset có **hàng triệu rows**.

Khi chạy pipeline trên PostgreSQL local, việc:

```text
Millions of rows
       ↓
Generate unique IDs
```

có thể rất chậm.

Đặc biệt:

```text
Personal laptop
        +
Large dataset
        +
Transformation
        ↓
Slow
```

Đây là lý do bài học chuyển sang:

```text
Cloud
```

và bắt đầu giới thiệu:

```text
ELT
```

---

# 7. ELT

## 7.1. Definition

**ELT = Extract → Load → Transform**

Khác với ETL:

```text
ETL:
Extract → Transform → Load

ELT:
Extract → Load → Transform
```

Transformation được thực hiện **sau khi dữ liệu đã được load vào hệ thống lưu trữ/đích**.

---

# 8. ELT Pipeline trong bài

Pipeline mới:

```text
GitHub
   │
   ▼
Extract
   │
   │ HTTP request
   ▼
CSV
   │
   ▼
Google Cloud Storage
   │
   │
   ▼
Data Lake
   │
   ▼
BigQuery
   │
   ▼
Transform
   │
   ▼
Query / Analysis
```

---

# 9. Data Lake

## 9.1. Data Lake là gì?

Theo bài:

> Data Lake là nơi lưu trữ dữ liệu mà không cần tổ chức/sắp xếp dữ liệu giống như database.

Có thể hiểu đơn giản:

```text
Data Lake
=
nơi chứa dữ liệu
```

Trong bài, CSV có thể được đưa thẳng vào Data Lake:

```text
CSV
 ↓
Google Cloud Storage
 ↓
Data Lake
```

Không cần transform dữ liệu trước.

---

# 10. Google Cloud Storage

Trong pipeline ELT:

```text
Google Cloud Storage
```

được sử dụng như:

```text
Data Lake
```

Flow:

```text
GitHub
   ↓
HTTP request
   ↓
CSV
   ↓
Google Cloud Storage Bucket
```

CSV được lưu trực tiếp trong bucket.

---

# 11. Data Warehouse

Bài sử dụng:

```text
BigQuery
```

làm:

```text
Data Warehouse
```

BigQuery có thể sử dụng dữ liệu từ Data Lake để:

* Query data.
* Transform data.
* Phân tích dữ liệu.

Mental model:

```text
Google Cloud Storage
        │
        │ Data Lake
        │
        ▼
     CSV file
        │
        │ reference
        ▼
     BigQuery
        │
        ├── Query
        │
        └── Transform
```

---

# 12. Data Lake vs Data Warehouse

|           | Data Lake                      | Data Warehouse             |
| --------- | ------------------------------ | -------------------------- |
| Trong bài | Google Cloud Storage           | BigQuery                   |
| Vai trò   | Lưu trữ data                   | Query + Transform          |
| Data      | CSV có thể giữ nguyên          | Sử dụng data để xử lý      |
| Tổ chức   | Không cần tổ chức như database | Có khả năng xử lý/query    |
| Mục tiêu  | Storage                        | Analytics / Transformation |

### Mental model

```text
Data Lake
"Giữ data"

       ↓

Data Warehouse
"Xử lý data"
```

---

# 13. BigQuery không nhất thiết phải copy toàn bộ data

Một điểm quan trọng trong bài:

BigQuery có thể **reference dữ liệu từ Data Lake** thay vì phải load toàn bộ dữ liệu vào BigQuery.

Concept:

```text
        Google Cloud Storage
              │
              │
              ▼
         CSV remains
         untouched
              │
              │ reference
              ▼
           BigQuery
              │
        ┌─────┴─────┐
        ▼           ▼
      Query      Transform
```

Điều này giúp:

* Original data vẫn được giữ nguyên.
* Có thể query trên dữ liệu.
* Có thể thực hiện transformation bằng cloud computing.

---

# 14. Tại sao ELT có lợi?

## 14.1. Cloud computing power

Thay vì:

```text
Laptop
   ↓
Process millions of rows
```

có thể:

```text
Cloud
   ↓
Process large dataset
```

Cloud cung cấp khả năng xử lý mạnh hơn cho workload lớn.

---

## 14.2. Original data không bị thay đổi

Data được lưu trong Data Lake:

```text
Original CSV
```

giữ nguyên.

Transformation thực hiện ở phía trên:

```text
Original data
     │
     ├── Query
     │
     ├── Transform
     │
     └── Analysis
```

Điều này cho phép quay lại dữ liệu gốc khi cần.

---

## 14.3. Tách Storage và Compute

Một ý tưởng quan trọng:

```text
Storage
   ≠
Compute
```

### Storage

```text
Google Cloud Storage
```

→ lưu data.

### Compute / Processing

```text
BigQuery
```

→ query và transform.

Mental model:

```text
             Cloud
               │
       ┌───────┴───────┐
       │               │
    Storage          Compute
       │               │
       ▼               ▼
      GCS           BigQuery
       │               │
       └───────┬───────┘
               │
           Analytics
```

---

# 15. ETL vs ELT

## ETL

```text
Source
  ↓
Extract
  ↓
Transform
  ↓
Load
  ↓
Destination
```

Transformation xảy ra **trước khi Load**.

---

## ELT

```text
Source
  ↓
Extract
  ↓
Load
  ↓
Destination / Data Lake
  ↓
Transform
```

Transformation xảy ra **sau khi Load**.

---

# 16. So sánh trực quan

Giả sử có:

```text
10 million rows
```

### ETL

```text
10M rows
    ↓
Laptop
    ↓
Transform
    ↓
10M transformed rows
    ↓
Database
```

### ELT

```text
10M rows
    ↓
Cloud Storage
    ↓
Data Lake
    ↓
BigQuery
    ↓
Cloud transformation
```

---

# 17. Tại sao chuyển sang ELT?

Vấn đề:

```text
Yellow Taxi
    ↓
Millions of rows
    ↓
Generate unique IDs
    ↓
PostgreSQL local
    ↓
Very slow
```

Giải pháp được giới thiệu:

```text
Yellow Taxi
    ↓
Google Cloud Storage
    ↓
Data Lake
    ↓
BigQuery
    ↓
Cloud transformation
```

### Core idea

> **Đẩy phần xử lý dữ liệu lớn lên cloud thay vì bắt máy cá nhân xử lý toàn bộ dataset.**

---

# 18. Code / Syntax

Phần transcript này **chưa đưa ra code cụ thể cho BigQuery hoặc Google Cloud Storage**.

Do đó ở giai đoạn này cần nhớ architecture thay vì tự thêm code chưa có trong source:

```text
HTTP Request
    ↓
Google Cloud Storage Bucket
    ↓
BigQuery
```

Các code triển khai cụ thể sẽ nằm ở phần tiếp theo của course.

---

# 19. Workflow mới sẽ thay đổi như thế nào?

Workflow cũ:

```text
Kestra
   ↓
Extract
   ↓
Transform
   ↓
PostgreSQL
```

Workflow mới được giới thiệu:

```text
Kestra
   ↓
Extract
   ↓
Google Cloud Storage
   ↓
BigQuery
   ↓
Transform
```

---

# 20. Practice — Tự giải thích

### Câu 1

ETL viết tắt của gì?

```text
E = Extract
T = Transform
L = Load
```

### Câu 2

ELT khác ETL ở đâu?

```text
ETL:
Extract → Transform → Load

ELT:
Extract → Load → Transform
```

### Câu 3

Trong bài, Data Lake là gì?

```text
Google Cloud Storage
```

### Câu 4

Data Warehouse là gì trong bài?

```text
BigQuery
```

### Câu 5

Tại sao không transform CSV ngay trên laptop?

Vì dataset Yellow Taxi có hàng triệu rows, việc transform có thể rất chậm trên máy cá nhân.

---

# 21. Quick Recall

### ETL

```text
E → Extract
T → Transform
L → Load
```

### ELT

```text
E → Extract
L → Load
T → Transform
```

### ETL

```text
Transform BEFORE Load
```

### ELT

```text
Transform AFTER Load
```

### Data Lake

```text
Google Cloud Storage
```

### Data Warehouse

```text
BigQuery
```

---

# 22. Cheat Sheet

```text
ETL
Extract
   ↓
Transform
   ↓
Load
```

```text
ELT
Extract
   ↓
Load
   ↓
Transform
```

```text
ELT Architecture
────────────────────────────

GitHub
  ↓
HTTP Request
  ↓
Google Cloud Storage
  ↓
Data Lake
  ↓
BigQuery
  ↓
Transform + Query
```

```text
GCS
=
Storage

BigQuery
=
Query + Transform
```

---

# 23. 1-Minute Review

### Câu chuyện của bài

Pipeline ban đầu:

```text
PostgreSQL + ETL
```

gặp vấn đề khi xử lý:

```text
Yellow Taxi
Millions of rows
```

→ Transformation trên laptop chậm.

Giải pháp:

```text
ELT
```

Architecture mới:

```text
             EXTRACT
GitHub ──────────────────→ CSV
                             │
                             ▼
                           LOAD
                             │
                             ▼
                    Google Cloud Storage
                             │
                         Data Lake
                             │
                             ▼
                         BigQuery
                             │
                        TRANSFORM
                             │
                             ▼
                       Query / Analysis
```

### ⭐ 3 câu phải nhớ

> **ETL = Extract → Transform → Load**

> **ELT = Extract → Load → Transform**

> **Data Lake giữ dữ liệu; Data Warehouse như BigQuery được dùng để query và transform dữ liệu.**

### ⭐ Core takeaway

**ELT tận dụng cloud để lưu trữ dữ liệu gốc trước, sau đó sử dụng khả năng xử lý của cloud để transform/query dữ liệu thay vì phải xử lý toàn bộ dataset lớn trên máy cá nhân.**
