# Kestra Handnote — GCP Taxi ETL/ELT Pipeline

## 1. TL;DR

Flow:

```text
User chọn:
  taxi
  year
  month
       ↓
Tạo tên file
       ↓
Download .csv.gz
       ↓
Giải nén → CSV
       ↓
Upload CSV → GCS
       ↓
Tạo External Table → BigQuery
       ↓
Tạo Temporary Table
       ↓
MERGE vào bảng chính
       ↓
Purge execution files
```

Flow hỗ trợ 2 loại taxi:

```text
yellow
green
```

và có logic xử lý riêng cho từng loại.

---

# 2. Flow Metadata

```yaml
id: 08_gcp_taxi
namespace: zoomcamp
```

* `id`: tên workflow.
* `namespace`: namespace chứa workflow.

Description:

```yaml
description: |
  The CSV Data used in the course: https://github.com/DataTalksClub/nyc-tlc-data/releases
```

Nguồn dữ liệu là NYC TLC Taxi CSV files.

---

# 3. Inputs

Inputs cho phép người dùng chọn dữ liệu khi chạy flow.

## 3.1 Taxi type

```yaml
- id: taxi
  type: SELECT
  displayName: Select taxi type
  values: [yellow, green]
  defaults: green
```

Người dùng chọn:

```text
yellow
green
```

Default:

```text
green
```

---

## 3.2 Year

```yaml
- id: year
  type: SELECT
  displayName: Select year
  values: ["2019", "2020"]
  defaults: "2019"
  allowCustomValue: true
```

Có thể chọn:

```text
2019
2020
```

`allowCustomValue: true` cho phép nhập giá trị khác trực tiếp từ UI, ví dụ `2021`.

---

## 3.3 Month

```yaml
- id: month
  type: SELECT
  displayName: Select month
  values: ["01", "02", ..., "12"]
  defaults: "01"
```

Tháng được format bằng 2 chữ số:

```text
01
02
03
...
12
```

---

# 4. Variables

Đây là phần rất quan trọng.

```yaml
variables:
  file: "{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv"

  gcs_file: "gs://{{kv('GCP_BUCKET_NAME')}}/{{vars.file}}"

  table: "{{kv('GCP_DATASET')}}.{{inputs.taxi}}_tripdata_{{inputs.year}}_{{inputs.month}}"

  data: "{{outputs.extract.outputFiles[inputs.taxi ~ '_tripdata_' ~ inputs.year ~ '-' ~ inputs.month ~ '.csv']}}"
```

## 4.1 `vars.file`

```yaml
file: "{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv"
```

Ví dụ:

```text
taxi = green
year = 2019
month = 01
```

→

```text
green_tripdata_2019-01.csv
```

Mental model:

```text
inputs
  ↓
vars.file
```

---

## 4.2 `vars.gcs_file`

```yaml
gcs_file: "gs://{{kv('GCP_BUCKET_NAME')}}/{{vars.file}}"
```

Tạo GCS URI:

```text
gs://BUCKET_NAME/FILE_NAME
```

Ví dụ:

```text
gs://my-bucket/green_tripdata_2019-01.csv
```

Ở đây:

```yaml
{{kv('GCP_BUCKET_NAME')}}
```

lấy bucket từ Kestra KV Store.

---

## 4.3 `vars.table`

```yaml
table: "{{kv('GCP_DATASET')}}.{{inputs.taxi}}_tripdata_{{inputs.year}}_{{inputs.month}}"
```

Ví dụ:

```text
dataset = zoomcamp
taxi = green
year = 2019
month = 01
```

→

```text
zoomcamp.green_tripdata_2019_01
```

Lưu ý:

`table` dùng `_` giữa year/month:

```text
2019_01
```

trong khi filename dùng:

```text
2019-01
```

---

## 4.4 `vars.data`

```yaml
data: "{{outputs.extract.outputFiles[inputs.taxi ~ '_tripdata_' ~ inputs.year ~ '-' ~ inputs.month ~ '.csv']}}"
```

Đây là đường dẫn tới CSV được tạo bởi task `extract`.

Điểm cần nhớ:

```text
extract
   ↓
outputFiles
   ↓
vars.data
   ↓
upload_to_gcs
```

---

# 5. Task 1 — Labels

```yaml
- id: set_label
  type: io.kestra.plugin.core.execution.Labels
  labels:
    file: "{{render(vars.file)}}"
    taxi: "{{inputs.taxi}}"
```

Task này tạo labels cho execution.

Ví dụ:

```text
file = green_tripdata_2019-01.csv
taxi = green
```

Mục đích chính:

> Giúp execution dễ quan sát và filter trong Kestra UI.

---

# 6. Task 2 — Extract

```yaml
- id: extract
  type: io.kestra.plugin.scripts.shell.Commands
```

Đây là task chạy shell command.

```yaml
outputFiles:
  - "*.csv"
```

Kestra sẽ lưu các file CSV được tạo ra làm output của task.

---

## Command

```bash
wget -qO- URL | gunzip > FILE
```

Code:

```yaml
- wget -qO- https://github.com/DataTalksClub/nyc-tlc-data/releases/download/{{inputs.taxi}}/{{render(vars.file)}}.gz | gunzip > {{render(vars.file)}}
```

Ví dụ:

```text
green_tripdata_2019-01.csv.gz
```

được download và giải nén thành:

```text
green_tripdata_2019-01.csv
```

Pipeline:

```text
GitHub
  │
  │ .csv.gz
  ↓
wget
  ↓
gunzip
  ↓
.csv
```

---

# 7. Task 3 — Upload to GCS

```yaml
- id: upload_to_gcs
  type: io.kestra.plugin.gcp.gcs.Upload
  from: "{{render(vars.data)}}"
  to: "{{render(vars.gcs_file)}}"
```

## Input

```yaml
from:
```

→ CSV local được tạo bởi `extract`.

## Destination

```yaml
to:
```

→ GCS.

Ví dụ:

```text
gs://my-bucket/green_tripdata_2019-01.csv
```

Pipeline:

```text
Local CSV
    ↓
GCS Upload
    ↓
gs://bucket/file.csv
```

---

# 8. Conditional Flow

Sau khi upload, flow chia thành 2 nhánh:

```text
             taxi
               │
       ┌───────┴───────┐
       ↓               ↓
    yellow            green
       ↓               ↓
BigQuery flow      BigQuery flow
```

---

# 9. Yellow Taxi

```yaml
- id: if_yellow_taxi
  type: io.kestra.plugin.core.flow.If
  condition: "{{inputs.taxi == 'yellow'}}"
```

Nếu:

```text
inputs.taxi == yellow
```

→ chạy `then`.

Nếu không → bỏ qua nhánh này.

---

# 10. Yellow — Create Main Table

Task:

```yaml
id: bq_yellow_tripdata
type: io.kestra.plugin.gcp.bigquery.Query
```

SQL:

```sql
CREATE TABLE IF NOT EXISTS
`PROJECT.DATASET.yellow_tripdata`
(
    unique_row_id BYTES,
    filename STRING,
    VendorID STRING,
    ...
)
PARTITION BY DATE(tpep_pickup_datetime);
```

## Mục đích

Tạo bảng chính:

```text
yellow_tripdata
```

nếu bảng chưa tồn tại.

Nếu đã tồn tại:

```sql
IF NOT EXISTS
```

→ không tạo lại.

---

# 11. BigQuery Partition

```sql
PARTITION BY DATE(tpep_pickup_datetime);
```

Bảng được partition theo ngày pickup.

Mental model:

```text
yellow_tripdata
       │
       └── partition
             │
             ├── 2019-01-01
             ├── 2019-01-02
             ├── ...
```

Mục đích trong code:

> Tổ chức dữ liệu theo ngày dựa trên `tpep_pickup_datetime`.

---

# 12. Yellow — External Table

```yaml
id: bq_yellow_table_ext
type: io.kestra.plugin.gcp.bigquery.Query
```

Tạo:

```text
yellow_tripdata_YYYY_MM_ext
```

Điểm quan trọng:

```sql
OPTIONS (
    format = 'CSV',
    uris = ['{{render(vars.gcs_file)}}'],
    skip_leading_rows = 1,
    ignore_unknown_values = TRUE
);
```

BigQuery đọc CSV trực tiếp từ GCS.

```text
GCS CSV
   ↓
BigQuery External Table
```

Không cần load CSV thành native table ngay lập tức.

---

# 13. `skip_leading_rows`

```sql
skip_leading_rows = 1
```

CSV thường có header:

```text
VendorID,tpep_pickup_datetime,...
```

Dòng đầu tiên không phải data.

Do đó:

```text
skip 1 row
```

---

# 14. `ignore_unknown_values`

```sql
ignore_unknown_values = TRUE
```

Cho phép BigQuery bỏ qua các giá trị/field không khớp với schema theo cấu hình của external table.

---

# 15. Yellow — Temporary Table

```yaml
id: bq_yellow_table_tmp
```

SQL:

```sql
CREATE OR REPLACE TABLE
`PROJECT.DATASET.yellow_tripdata_YYYY_MM`
AS
SELECT
    MD5(CONCAT(...)) AS unique_row_id,
    "filename.csv" AS filename,
    *
FROM
    `PROJECT.DATASET.yellow_tripdata_YYYY_MM_ext`;
```

Pipeline:

```text
GCS
 ↓
External Table
 ↓
Temporary Table
```

---

# 16. Tạo `unique_row_id`

Code:

```sql
MD5(CONCAT(
  COALESCE(CAST(VendorID AS STRING), ""),
  COALESCE(CAST(tpep_pickup_datetime AS STRING), ""),
  COALESCE(CAST(tpep_dropoff_datetime AS STRING), ""),
  COALESCE(CAST(PULocationID AS STRING), ""),
  COALESCE(CAST(DOLocationID AS STRING), "")
)) AS unique_row_id
```

Ý tưởng:

```text
Một số field của trip
        ↓
CONCAT
        ↓
MD5
        ↓
unique_row_id
```

Mục đích trong workflow:

> Tạo identifier để phục vụ logic `MERGE`.

---

# 17. Yellow — MERGE

```yaml
id: bq_yellow_merge
```

SQL:

```sql
MERGE INTO
`PROJECT.DATASET.yellow_tripdata` T
USING
`PROJECT.DATASET.yellow_tripdata_YYYY_MM` S
ON T.unique_row_id = S.unique_row_id

WHEN NOT MATCHED THEN
INSERT (...)
VALUES (...);
```

Mental model:

```text
Temporary Table
      │
      ↓
    MERGE
      │
      ↓
Main Table
```

Chỉ insert khi:

```sql
WHEN NOT MATCHED
```

Điều này giúp tránh insert duplicate dựa trên:

```text
unique_row_id
```

---

# 18. Green Taxi

Nhánh Green có cấu trúc tương tự Yellow:

```yaml
condition: "{{inputs.taxi == 'green'}}"
```

Pipeline:

```text
Create green table
       ↓
Create external table
       ↓
Create temporary table
       ↓
MERGE
```

---

# 19. Green Schema khác Yellow

Green Taxi sử dụng:

```text
lpep_pickup_datetime
lpep_dropoff_datetime
```

thay vì:

```text
tpep_pickup_datetime
tpep_dropoff_datetime
```

Green cũng có các field như:

```text
ehail_fee
trip_type
```

Điều này giải thích tại sao workflow cần 2 nhánh xử lý riêng thay vì dùng một schema duy nhất.

---

# 20. Green — External Table

```yaml
id: bq_green_table_ext
type: io.kestra.plugin.gcp.bigquery.Query
```

External table đọc CSV từ:

```text
GCS
```

với:

```sql
format = 'CSV'
skip_leading_rows = 1
ignore_unknown_values = TRUE
```

---

# 21. Green — Temporary Table

```yaml
id: bq_green_table_tmp
```

Tạo temporary table:

```text
green_tripdata_YYYY_MM
```

và tạo:

```sql
unique_row_id
```

bằng MD5 từ các field:

```text
VendorID
lpep_pickup_datetime
lpep_dropoff_datetime
PULocationID
DOLocationID
```

---

# 22. Green — MERGE

```yaml
id: bq_green_merge
```

Logic:

```sql
MERGE INTO main_table T
USING temp_table S
ON T.unique_row_id = S.unique_row_id

WHEN NOT MATCHED THEN
    INSERT ...
```

---

# 23. Cleanup

Cuối workflow:

```yaml
- id: purge_files
  type: io.kestra.plugin.core.storage.PurgeCurrentExecutionFiles
  description: If you'd like to explore Kestra outputs, disable it.
  disabled: false
```

Task này xóa execution files của workflow.

Nếu muốn inspect output files trong Kestra:

```yaml
disabled: true
```

---

# 24. pluginDefaults — GCP Configuration

Cuối workflow:

```yaml
pluginDefaults:
  - type: io.kestra.plugin.gcp
    values:
      serviceAccount: "{{secret('GCP_CREDS')}}"
      projectId: "{{kv('GCP_PROJECT_ID')}}"
      location: "{{kv('GCP_LOCATION')}}"
      bucket: "{{kv('GCP_BUCKET_NAME')}}"
```

Đây là phần kết nối workflow với GCP.

---

## `serviceAccount`

```yaml
serviceAccount: "{{secret('GCP_CREDS')}}"
```

Credential lấy từ:

```text
Kestra Secret
```

Không hardcode credential vào workflow.

---

## `projectId`

```yaml
projectId: "{{kv('GCP_PROJECT_ID')}}"
```

Lấy từ:

```text
Kestra KV Store
```

---

## `location`

```yaml
location: "{{kv('GCP_LOCATION')}}"
```

Lấy GCP location từ KV.

---

## `bucket`

```yaml
bucket: "{{kv('GCP_BUCKET_NAME')}}"
```

Lấy GCS bucket từ KV.

---

# 25. Tổng thể kiến trúc

```text
                 Kestra
                    │
                    ▼
              User Inputs
          ┌─────────┼─────────┐
          │         │         │
        taxi       year      month
          └─────────┼─────────┘
                    ↓
                Variables
                    ↓
              Download .gz
                    ↓
                gunzip CSV
                    ↓
              Upload to GCS
                    ↓
             ┌──────┴──────┐
             │             │
          yellow         green
             │             │
             ↓             ↓
       External Table External Table
             │             │
             ↓             ↓
        Temp Table     Temp Table
             │             │
             ↓             ↓
          MERGE          MERGE
             │             │
             └──────┬──────┘
                    ↓
             BigQuery Main
                    ↓
                 Cleanup
```

---

# 26. Data Flow: ETL vs ELT

Workflow này có thể nhìn theo hướng:

```text
Extract
   ↓
Transform
   ↓
Load
```

nhưng phần BigQuery thể hiện rõ tư duy **ELT**:

```text
Extract
   ↓
Load → GCS
   ↓
Load/Reference → BigQuery External Table
   ↓
Transform → SQL
   ↓
MERGE → Main Table
```

Điểm đáng nhớ:

> Data được đưa lên GCS trước, sau đó BigQuery thực hiện phần transform bằng SQL.

---

# 27. Những Kestra Syntax cần nhớ

### Input

```yaml
{{inputs.taxi}}
```

### KV

```yaml
{{kv('GCP_PROJECT_ID')}}
```

### Secret

```yaml
{{secret('GCP_CREDS')}}
```

### Variable

```yaml
{{vars.file}}
```

### Render

```yaml
{{render(vars.file)}}
```

### Output

```yaml
{{outputs.extract.outputFiles[...]}}
```

### Condition

```yaml
{{inputs.taxi == 'yellow'}}
```

### Concatenation trong Pebble

```yaml
inputs.taxi ~ '_tripdata_'
```

---

# 28. Cần nhớ nhất

## Pattern 1 — Dynamic filename

```yaml
{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv
```

---

## Pattern 2 — Dynamic GCS path

```yaml
gs://{{kv('GCP_BUCKET_NAME')}}/{{vars.file}}
```

---

## Pattern 3 — Dynamic BigQuery table

```yaml
{{kv('GCP_DATASET')}}.{{inputs.taxi}}_tripdata_{{inputs.year}}_{{inputs.month}}
```

---

## Pattern 4 — Secret + KV

```yaml
serviceAccount: "{{secret('GCP_CREDS')}}"
projectId: "{{kv('GCP_PROJECT_ID')}}"
```

---

## Pattern 5 — Conditional branch

```yaml
type: io.kestra.plugin.core.flow.If
condition: "{{inputs.taxi == 'yellow'}}"
```

---

# 29. 1-Minute Review

### Q1. `inputs` dùng để làm gì?

→ Nhận parameter khi chạy workflow.

### Q2. `vars.file` làm gì?

→ Tạo filename động.

### Q3. CSV được lưu ở đâu sau khi extract?

→ Execution output của task `extract`.

### Q4. CSV được upload đi đâu?

→ Google Cloud Storage.

### Q5. BigQuery đọc CSV từ đâu?

→ GCS thông qua External Table.

### Q6. Tại sao có Yellow và Green branch?

→ Hai loại taxi có schema khác nhau.

### Q7. `unique_row_id` dùng để làm gì?

→ Tạo identifier phục vụ logic `MERGE`.

### Q8. `WHEN NOT MATCHED` làm gì?

→ Insert record chưa tồn tại trong main table.

### Q9. Credential lấy từ đâu?

```yaml
{{secret('GCP_CREDS')}}
```

→ Kestra Secret.

### Q10. Project ID lấy từ đâu?

```yaml
{{kv('GCP_PROJECT_ID')}}
```

→ Kestra KV Store.

---

# 30. Mental Model cuối cùng

Chỉ cần nhớ:

```text
INPUT
  ↓
VARIABLE
  ↓
EXTRACT
  ↓
GCS
  ↓
BIGQUERY EXTERNAL TABLE
  ↓
TEMP TABLE
  ↓
MERGE
  ↓
MAIN TABLE
```

Và:

```text
Secret
  → GCP credentials

KV
  → GCP configuration

Inputs
  → User parameters

Variables
  → Dynamic values

Outputs
  → Data generated by previous tasks
```

Đây là pattern rất quan trọng khi xây dựng **parameterized Data Pipeline bằng Kestra**.
