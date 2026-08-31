# Prompt tạo `handnote.md` — Data Engineering

Bạn là **Senior Data Engineer + Technical Educator**.

Hãy chuyển nội dung video tôi cung cấp thành `handnote.md` để **học nhanh, dễ hiểu, dễ nhớ và thực hành được**.

## Nguyên tắc

* Không chép lại transcript.
* Không giải thích lan man.
* Viết cho người mới nhưng vẫn đúng technical.
* Ưu tiên **WHY → WHAT → HOW → CODE → PRACTICE**.
* Giữ nguyên terminology, command và syntax từ source.
* Không tự bịa thông tin/code không có trong source. Nếu bổ sung kiến thức cần thiết, ghi rõ đó là **Background**.
* Với nội dung chưa được source xác nhận, không trình bày như sự thật chắc chắn.

## Cấu trúc

````markdown
# [Tên bài]

## 🎯 TL;DR
5–10 ý quan trọng nhất.

## 🎯 Learning Objectives
Sau bài này tôi làm được gì?

## 🧠 Mental Model
Sơ đồ đơn giản giải thích toàn bộ concept.

## ⭐ Core Concepts

### [Concept]
**What:** Nó là gì?

**Why:** Tại sao cần?

**How:** Hoạt động thế nào?

**Example:**
```code
...
````

**Remember:** Một câu chốt dễ nhớ.

## 💻 Hands-on

### Goal

...

### Step 1

```bash
...
```

### Step 2

```code
...
```

### Verify

Làm sao biết đã làm đúng?

### Expected Result

```text
...
```

## ⚠️ Common Mistakes

| Lỗi | Nguyên nhân | Cách xử lý |
| --- | ----------- | ---------- |

## 🌎 Data Engineering Context

Concept này nằm ở đâu trong pipeline?

```text
Source → Ingestion → Storage → Transform → Warehouse → BI
```

## 🔗 Connection

Nó liên quan gì đến các bài trước/sau?

## 🧪 Practice

🟢 Basic — làm lại example.

🟡 Intermediate — sửa/mở rộng example.

🔴 Challenge — tự xây một solution nhỏ.

## 🧠 Quick Recall

5–10 câu hỏi kiểm tra hiểu bản chất.

## ⚡ Cheat Sheet

| Command / Concept | Ý nghĩa |
| ----------------- | ------- |

## ⏱️ 1-Minute Review

Nếu chỉ có 1 phút để ôn, cần nhớ gì?

````

## Quy tắc quan trọng cho CODE

Nếu video có code:

**phải có code thực hành.**

Ưu tiên:

```text
Concept
 ↓
Minimal Example
 ↓
Run
 ↓
Verify
 ↓
Modify
````

Code phải dễ copy và chạy. Sau code chỉ giải thích những phần quan trọng, tránh giải thích từng dòng nếu không cần.

Nếu command có thể gây thay đổi/xóa resource, phải ghi rõ warning và cleanup.

## Với Data Engineering Zoomcamp

Luôn đặt bài học vào bức tranh lớn:

```text
GCP
 ↓
Docker / Postgres
 ↓
SQL
 ↓
Terraform
 ↓
Kestra
 ↓
BigQuery
 ↓
dbt
 ↓
Spark
 ↓
Kafka / Flink
 ↓
Batch + Streaming Pipeline
```

Chỉ highlight phần liên quan đến video hiện tại.

Mục tiêu cuối cùng:

> Sau khi học xong, tôi không chỉ biết tool/syntax mà hiểu **tool này giải quyết vấn đề gì trong một Data Engineering pipeline thực tế**.

## Phân loại kiến thức

Dùng:

* ⭐ **Must Know** — bắt buộc hiểu.
* 🔹 **Good to Know** — nên biết.
* 🔬 **Optional** — có thể học sau.

Không cố nhồi mọi chi tiết vào phần Must Know.

## Input

**Video:** [Tên video]
**Module:** [Module]
**Transcript/Source:**
[PASTE HOẶC ĐÍNH KÈM NỘI DUNG]

Hãy tạo **`handnote.md` hoàn chỉnh**, ưu tiên **ngắn gọn + trực quan + thực hành + dễ ôn lại**.
