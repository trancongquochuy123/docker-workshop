# Kestra — Scheduled Workflow & Backfill

## 1. TL;DR

Workflow `05_postgres_taxi_scheduled` nâng cấp workflow `04_postgres_taxi` từ:

```text
Manual input year + month
        ↓
Download data
        ↓
PostgreSQL
```

thành:

```text
Schedule Trigger
        ↓
trigger.date
        ↓
YYYY-MM
        ↓
Download corresponding CSV
        ↓
Staging
        ↓
unique_row_id
        ↓
MERGE
        ↓
Final table
```

Điểm quan trọng:

* `Schedule` tự động trigger workflow theo Cron.
* `trigger.date` xác định thời điểm workflow được trigger.
* Workflow dùng `trigger.date` để xác định tháng cần xử lý.
* `Backfill` cho phép chạy lại workflow cho **những thời điểm trong quá khứ**.
* Backfill không phải một task bên trong workflow.
* Khi backfill, Kestra tạo execution tương ứng với những thời điểm mà Schedule đáng lẽ đã chạy.
* **Backfill range phải bao phủ thời điểm trigger thực tế.**

---

# 2. Learning Objectives

Sau phần này cần hiểu:

1. Schedule Trigger là gì?
2. `trigger.date` dùng để làm gì?
3. Tại sao workflow không cần `year` và `month` input?
4. Backfill là gì?
5. Backfill hoạt động như thế nào?
6. Tại sao phải chú ý đến giờ trigger khi chọn Backfill range?
7. Làm thế nào để Backfill January và February 2019?

---

# 3. Mental Model

Hãy hình dung Schedule giống như một chiếc đồng hồ:

```text
Schedule
   │
   ├── 01/01 09:00 ──→ Execution
   │
   ├── 02/01 09:00 ──→ Execution
   │
   ├── 03/01 09:00 ──→ Execution
   │
   └── ...
```

Mỗi lần trigger, Kestra có một:

```text
trigger.date
```

Workflow sử dụng ngày này để quyết định cần lấy dữ liệu tháng nào.

Ví dụ:

```text
trigger.date
    ↓
2019-01-01 09:00
    ↓
date('yyyy-MM')
    ↓
2019-01
    ↓
green_tripdata_2019-01.csv
```

---

# 4. Scheduled Workflow

## 4.1. Input

Workflow scheduled chỉ cần:

```yaml
inputs:
  - id: taxi
    type: SELECT
    displayName: Select taxi type
    values:
      - yellow
      - green
    defaults: yellow
```

Khác với workflow trước, không còn:

```text
year
month
```

Vì ngày/tháng được lấy tự động từ:

```text
trigger.date
```

---

# 5. `trigger.date`

## 5.1. Lấy tháng từ trigger

Code:

```yaml
variables:
  file: "{{inputs.taxi}}_tripdata_{{trigger.date | date('yyyy-MM')}}.csv"
```

Ý nghĩa:

```text
inputs.taxi
    +
trigger.date
    ↓
filename
```

Ví dụ:

```text
inputs.taxi = green
trigger.date = 2019-01-01 09:00
```

thì:

```text
trigger.date | date('yyyy-MM')
```

cho:

```text
2019-01
```

Filename:

```text
green_tripdata_2019-01.csv
```

---

## 5.2. Vì sao dùng `trigger.date`?

Workflow scheduled không cần người dùng nhập:

```text
year = 2019
month = 01
```

Thay vào đó:

```text
Schedule
   ↓
trigger.date
   ↓
yyyy-MM
   ↓
filename
```

Điều này giúp workflow phù hợp với automation.

---

# 6. Schedule Trigger

Ví dụ Green Schedule:

```yaml
- id: green_schedule
  type: io.kestra.plugin.core.trigger.Schedule
  cron: "0 9 1 * *"
  inputs:
    taxi: green
```

Yellow:

```yaml
- id: yellow_schedule
  type: io.kestra.plugin.core.trigger.Schedule
  cron: "0 10 1 * *"
  inputs:
    taxi: yellow
```

## 6.1. Cron

```text
0 9 1 * *
```

Đọc là:

```text
09:00
ngày 1
mỗi tháng
```

Do đó:

```text
01/01 09:00
02/01 09:00
03/01 09:00
...
```

Green workflow được trigger.

Yellow:

```text
0 10 1 * *
```

→ `10:00` ngày 1 hàng tháng.

---

# 7. Scheduled Workflow Flow

```text
                Schedule
                    │
                    ▼
             trigger.date
                    │
                    ▼
            date('yyyy-MM')
                    │
                    ▼
       green_tripdata_YYYY-MM.csv
                    │
                    ▼
             wget + gunzip
                    │
                    ▼
                 CSV
                    │
                    ▼
               Staging
                    │
                    ▼
             unique_row_id
                    │
                    ▼
                 MERGE
                    │
                    ▼
             Final Table
                    │
                    ▼
              Purge Files
```

---

# 8. Backfill

## 8.1. Backfill là gì?

**Backfill** là việc chạy workflow cho những thời điểm trong quá khứ mà Schedule đáng lẽ đã chạy.

Ví dụ:

Workflow hiện tại có Schedule:

```text
09:00 ngày 1 hàng tháng
```

Nhưng bạn muốn lấy dữ liệu:

```text
January 2019
February 2019
```

Hai thời điểm đó đã xảy ra trong quá khứ.

Thay vì chạy thủ công từng tháng, có thể dùng:

```text
Backfill
```

để Kestra tạo các execution tương ứng.

---

# 9. Backfill không phải là Task

Điểm rất quan trọng:

```text
Backfill ≠ Task
```

Trong workflow không có task kiểu:

```yaml
- id: backfill
```

Backfill là **cách trigger/re-run workflow cho các thời điểm trong quá khứ**.

Workflow vẫn chạy các task bình thường:

```text
Extract
   ↓
Create table
   ↓
Create staging
   ↓
CopyIn
   ↓
Update
   ↓
MERGE
   ↓
Purge
```

Điểm khác biệt nằm ở:

```text
trigger.date
```

---

# 10. Backfill hoạt động như thế nào?

Giả sử Schedule:

```text
0 9 1 * *
```

Tức:

```text
09:00 ngày 1 hàng tháng
```

Khi backfill January và February 2019, Kestra tạo execution tương ứng:

```text
2019-01-01 09:00
        ↓
Execution
        ↓
trigger.date = 2019-01-01
        ↓
2019-01
        ↓
green_tripdata_2019-01.csv
```

và:

```text
2019-02-01 09:00
        ↓
Execution
        ↓
trigger.date = 2019-02-01
        ↓
2019-02
        ↓
green_tripdata_2019-02.csv
```

Kết quả:

```text
2 executions
    ↓
January data
+
February data
```

---

# 11. ⚠️ Backfill Range — Phần dễ sai nhất

Giả sử trigger là:

```text
09:00 ngày 1 hàng tháng
```

Bạn muốn chạy:

```text
January
February
```

Không nên chỉ chọn:

```text
Start: 2019-01-01 00:00
End:   2019-02-01 00:00
```

Vì February trigger xảy ra lúc:

```text
2019-02-01 09:00
```

nhưng Backfill range kết thúc lúc:

```text
2019-02-01 00:00
```

→ Chưa bao phủ thời điểm trigger.

---

# 12. Ví dụ đúng

Video chọn:

```text
Start:
2019-01-01

End:
2019-02-02
```

Nhờ vậy range chắc chắn bao phủ:

```text
2019-01-01 09:00 ✅
2019-02-01 09:00 ✅
```

Kestra tạo:

```text
Execution 1
2019-01-01 09:00
      ↓
January 2019
```

và:

```text
Execution 2
2019-02-01 09:00
      ↓
February 2019
```

---

# 13. Visualize Backfill Range

```text
2019-01-01                                      2019-02-02
     │                                                │
     │                                                │
     ▼                                                ▼
     ├─────────────── Backfill Range ─────────────────┤
     │                                                │
     │                                                │
     ▼                                                ▼
Jan 1 09:00                                      Feb 1 09:00
     │                                                │
     ▼                                                ▼
January Execution                             February Execution
     │                                                │
     ▼                                                ▼
Jan data                                        Feb data
```

### Rule

> Backfill range phải bao phủ thời điểm mà Schedule trigger sẽ execute.

---

# 14. `backfill:true` Label

Workflow có label:

```text
backfill:true
```

Label này dùng để **đánh dấu/nhận diện execution là backfill**.

Không nên hiểu:

```text
backfill:true
```

là:

> "Workflow sẽ tự động backfill."

Đúng hơn:

```text
backfill:true
       ↓
metadata / label
       ↓
nhận diện execution
```

Còn việc thực sự tạo execution cho quá khứ là do thao tác **Execute Backfill**.

---

# 15. Code liên quan đến Backfill

## Schedule

```yaml
- id: green_schedule
  type: io.kestra.plugin.core.trigger.Schedule
  cron: "0 9 1 * *"
  inputs:
    taxi: green
```

## Dynamic filename

```yaml
variables:
  file: "{{inputs.taxi}}_tripdata_{{trigger.date | date('yyyy-MM')}}.csv"
```

## Data output

```yaml
data: "{{outputs.extract.outputFiles[inputs.taxi ~ '_tripdata_' ~ (trigger.date | date('yyyy-MM')) ~ '.csv']}}"
```

Hai đoạn trên kết hợp với nhau:

```text
Schedule
   ↓
trigger.date
   ↓
yyyy-MM
   ↓
filename
   ↓
Extract
   ↓
PostgreSQL
```

---

# 16. `concurrency`

Workflow có:

```yaml
concurrency:
  limit: 1
```

Ý nghĩa:

```text
chỉ cho phép 1 execution
chạy đồng thời
```

Ví dụ:

```text
January Backfill
      ↓
    RUNNING
      ↓
February Backfill
      ↓
   WAITING
```

Sau khi January hoàn thành:

```text
January
   ↓
SUCCESS
   ↓
February
   ↓
RUNNING
```

Điều này đặc biệt hữu ích khi workflow sử dụng staging table dùng chung.

---

# 17. Full ETL Flow

Backfill không thay đổi logic ETL.

Ví dụ Green:

```text
BACKFILL
    │
    ▼
trigger.date = 2019-01-01
    │
    ▼
green_tripdata_2019-01.csv
    │
    ▼
wget
    │
    ▼
gunzip
    │
    ▼
CSV
    │
    ▼
PostgreSQL staging
    │
    ▼
unique_row_id
    │
    ▼
MERGE
    │
    ▼
public.green_tripdata
```

Sau đó execution February chạy:

```text
trigger.date = 2019-02-01
    │
    ▼
green_tripdata_2019-02.csv
    │
    ▼
staging
    │
    ▼
MERGE
    │
    ▼
public.green_tripdata
```

---

# 18. Schedule vs Backfill

|                | Schedule                    | Backfill                         |
| -------------- | --------------------------- | -------------------------------- |
| Mục đích       | Chạy tự động theo lịch      | Chạy lại thời điểm quá khứ       |
| Thời gian      | Future/current schedule     | Past                             |
| Trigger        | Schedule                    | Backfill operation               |
| `trigger.date` | Có                          | Có                               |
| Tạo execution  | 1 execution mỗi lần trigger | Nhiều execution theo range       |
| Dùng để        | Automation                  | Historical data recovery/loading |

---

# 19. Workflow 04 vs Workflow 05

## Workflow 04

```text
User
 │
 ├── taxi
 ├── year
 └── month
       ↓
Workflow
```

Ví dụ:

```text
taxi = green
year = 2019
month = 01
```

---

## Workflow 05

```text
Schedule
    ↓
trigger.date
    ↓
yyyy-MM
    ↓
Workflow
```

Ví dụ:

```text
trigger.date = 2019-01-01 09:00
```

→ tự động lấy:

```text
2019-01
```

### Ý tưởng chính

```text
04 = Manual / parameterized

05 = Scheduled / date-driven
```

---

# 20. Practical Example

Muốn backfill Green:

```text
January 2019
February 2019
```

Schedule:

```yaml
cron: "0 9 1 * *"
```

### Step 1 — Chọn Green Schedule

```text
green_schedule
```

### Step 2 — Chọn Backfill

Chọn khoảng thời gian:

```text
2019-01-01
        →
2019-02-02
```

### Step 3 — Execute Backfill

Kestra tạo:

```text
Execution #1
2019-01-01 09:00
```

và:

```text
Execution #2
2019-02-01 09:00
```

### Step 4 — Kiểm tra Execution

Cần thấy:

```text
201901
201902
```

và các execution được đánh dấu backfill.

### Step 5 — Kiểm tra Database

Kiểm tra dữ liệu:

```text
January 2019
February 2019
```

đã được merge vào bảng Green.

---

# 21. Common Mistakes

## Mistake 1 — Nghĩ `backfill:true` tự chạy backfill

Sai:

```text
backfill:true
    ↓
tự động chạy dữ liệu quá khứ
```

Đúng:

```text
backfill:true
    ↓
label / metadata
```

Backfill phải được execute bằng thao tác Backfill.

---

## Mistake 2 — Chọn End Date quá sớm

Schedule:

```text
09:00 ngày 1
```

Nhưng chọn:

```text
End = ngày 1, 00:00
```

→ Có thể bỏ qua execution lúc `09:00`.

### Nhớ:

```text
Trigger time phải nằm trong Backfill range.
```

---

## Mistake 3 — Nghĩ Backfill chỉ download data

Không.

Backfill chạy **toàn bộ workflow**:

```text
Extract
↓
Staging
↓
Transform
↓
MERGE
↓
Purge
```

---

## Mistake 4 — Nghĩ Backfill tạo một execution duy nhất

Nếu range chứa nhiều scheduled trigger times:

```text
Jan 1 09:00
Feb 1 09:00
```

Kestra có thể tạo:

```text
Execution Jan
Execution Feb
```

---

# 22. Quick Recall

### Q1. Backfill là gì?

> Chạy workflow cho những thời điểm trong quá khứ mà Schedule đáng lẽ đã trigger.

### Q2. Backfill có phải task không?

> Không.

### Q3. Workflow lấy tháng từ đâu?

```text
trigger.date
```

### Q4. Code format ngày?

```text
{{trigger.date | date('yyyy-MM')}}
```

### Q5. `0 9 1 * *` là gì?

```text
09:00 ngày 1 hàng tháng
```

### Q6. Tại sao End Date phải bao phủ trigger time?

Vì Kestra cần range chứa thời điểm mà Schedule thực sự được trigger.

### Q7. `backfill:true` có tự backfill không?

> Không. Nó chỉ là label để nhận diện/đánh dấu.

---

# 23. Cheat Sheet

```text
Schedule
────────────────────────────
cron: "0 9 1 * *"
        ↓
09:00 ngày 1 mỗi tháng
```

```text
Trigger date
────────────────────────────
{{trigger.date}}
```

```text
Format
────────────────────────────
{{trigger.date | date('yyyy-MM')}}
```

```text
Dynamic filename
────────────────────────────
{{inputs.taxi}}_tripdata_{{trigger.date | date('yyyy-MM')}}.csv
```

```text
Backfill
────────────────────────────
Past scheduled executions
```

```text
Backfill rule
────────────────────────────
Range MUST cover trigger time
```

```text
Concurrency
────────────────────────────
limit: 1
→ chỉ 1 execution chạy đồng thời
```

---

# 24. 1-Minute Review

```text
WORKFLOW 05
     │
     ▼
SCHEDULE
     │
     ▼
trigger.date
     │
     ▼
yyyy-MM
     │
     ▼
CSV filename
     │
     ▼
Extract
     │
     ▼
Staging
     │
     ▼
unique_row_id
     │
     ▼
MERGE
     │
     ▼
Final table
```

Nếu cần dữ liệu quá khứ:

```text
BACKFILL
    │
    ▼
chọn date range
    │
    ▼
range phải chứa
scheduled trigger time
    │
    ▼
Kestra tạo executions
    │
    ├── January
    │
    └── February
         ↓
       ETL
         ↓
      Database
```

### ⭐ Core idea

> **Schedule quyết định workflow chạy khi nào. `trigger.date` cho workflow biết đang xử lý thời điểm nào. Backfill cho phép Kestra tái tạo những scheduled executions trong quá khứ.**
