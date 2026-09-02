Đây là một **Kestra workflow dùng để tải CSV NYC Taxi → đưa vào PostgreSQL → chống duplicate bằng `unique_row_id`**.

Mình sẽ giải thích theo luồng thực tế, từ **input → variables → download → staging → merge → cleanup**, sau đó đi sâu từng đoạn SQL/Kestra.

---

# 1. Bức tranh tổng thể

Workflow này thực hiện:

```text
User chọn
  │
  ├── taxi = yellow / green
  ├── year = 2019 / 2020
  └── month = 01 ... 12
          │
          ▼
     Tạo tên file
          │
          ▼
     Download .csv.gz
          │
          ▼
      Giải nén CSV
          │
          ▼
    PostgreSQL staging
          │
          ▼
   Tạo unique_row_id
          │
          ▼
       MERGE
          │
          ▼
   Main PostgreSQL table
          │
          ▼
      Xóa CSV tạm
```

Điểm quan trọng nhất:

> **Không load CSV trực tiếp vào bảng production.**

Thay vào đó:

```text
CSV
 ↓
staging table
 ↓
transform / generate ID
 ↓
MERGE
 ↓
final table
```

Đây là pattern rất phổ biến trong Data Engineering:

**Extract → Stage → Transform → Load/Merge**

---

# 2. Metadata của workflow

```yaml
id: 04_postgres_taxi
namespace: zoomcamp
description: |
  The CSV Data used in the course: https://github.com/DataTalksClub/nyc-tlc-data/releases
```

## `id`

```yaml
id: 04_postgres_taxi
```

Tên duy nhất của workflow.

Kestra dùng:

```text
namespace + id
```

để xác định workflow.

Ở đây:

```text
namespace = zoomcamp
id        = 04_postgres_taxi
```

nên workflow đầy đủ có thể hiểu là:

```text
zoomcamp.04_postgres_taxi
```

---

## `namespace`

```yaml
namespace: zoomcamp
```

Namespace dùng để **nhóm các workflow**.

Ví dụ:

```text
zoomcamp
├── 01_getting_started
├── 02_python
├── 03_bigquery
└── 04_postgres_taxi
```

---

# 3. Inputs — tham số người dùng nhập

```yaml
inputs:
  - id: taxi
    type: SELECT
    displayName: Select taxi type
    values: [yellow, green]
    defaults: yellow
```

Workflow tạo một dropdown:

```text
Select taxi type

[ yellow ▼ ]
```

Người dùng có thể chọn:

```text
yellow
green
```

Giá trị này được truy cập bằng:

```jinja
{{inputs.taxi}}
```

Ví dụ:

```text
inputs.taxi = yellow
```

---

## Year

```yaml
- id: year
  type: SELECT
  displayName: Select year
  values: ["2019", "2020"]
  defaults: "2019"
```

Người dùng chọn:

```text
2019
2020
```

Truy cập:

```jinja
{{inputs.year}}
```

---

## Month

```yaml
- id: month
  type: SELECT
  displayName: Select month
  values: ["01", "02", ...]
  defaults: "01"
```

Tháng được giữ dạng:

```text
01
02
03
...
12
```

chứ không phải:

```text
1
2
3
```

Điều này quan trọng vì filename của dataset có format:

```text
yellow_tripdata_2019-01.csv
```

---

# 4. Variables — xây dựng các giá trị dùng lại

Đây là phần rất đáng học.

```yaml
variables:
  file: "{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv"
```

Nếu user chọn:

```text
taxi = yellow
year = 2019
month = 01
```

thì:

```text
vars.file
```

sẽ trở thành:

```text
yellow_tripdata_2019-01.csv
```

---

## `staging_table`

```yaml
staging_table: "public.{{inputs.taxi}}_tripdata_staging"
```

Với yellow:

```text
public.yellow_tripdata_staging
```

Với green:

```text
public.green_tripdata_staging
```

---

## `table`

```yaml
table: "public.{{inputs.taxi}}_tripdata"
```

Yellow:

```text
public.yellow_tripdata
```

Green:

```text
public.green_tripdata
```

Ta có:

```text
yellow
 ├── yellow_tripdata_staging
 └── yellow_tripdata

green
 ├── green_tripdata_staging
 └── green_tripdata
```

---

# 5. `data` — lấy file từ output của task `extract`

```yaml
data: "{{outputs.extract.outputFiles[inputs.taxi ~ '_tripdata_' ~ inputs.year ~ '-' ~ inputs.month ~ '.csv']}}"
```

Đây là đoạn khó nhất trong `variables`.

Phần:

```jinja
inputs.taxi ~ '_tripdata_' ~ inputs.year
```

dùng `~` để **nối chuỗi**.

Ví dụ:

```text
yellow
+
_tripdata_
+
2019
+
-
+
01
+
.csv
```

→

```text
yellow_tripdata_2019-01.csv
```

Sau đó:

```text
outputs.extract.outputFiles[...]
```

lấy file CSV mà task `extract` đã tạo.

---

# 6. Task `set_label`

```yaml
- id: set_label
  type: io.kestra.plugin.core.execution.Labels
```

Task này không xử lý data.

Nó tạo **label/metadata** cho execution.

```yaml
labels:
  file: "{{render(vars.file)}}"
  taxi: "{{inputs.taxi}}"
```

Ví dụ execution có:

```text
file = yellow_tripdata_2019-01.csv
taxi = yellow
```

Điều này giúp việc:

* tìm execution
* filter execution
* debugging
* monitoring

dễ hơn.

---

# 7. `render(vars.file)` là gì?

Bạn thấy:

```yaml
{{render(vars.file)}}
```

thay vì:

```yaml
{{vars.file}}
```

`render()` yêu cầu Kestra **render/resolve lại expression**.

Ví dụ:

```text
vars.file
↓
{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv
↓
yellow_tripdata_2019-01.csv
```

---

# 8. Task `extract`

```yaml
- id: extract
  type: io.kestra.plugin.scripts.shell.Commands
```

Đây là task chạy **shell command**.

Nó thực hiện download dataset.

---

## `outputFiles`

```yaml
outputFiles:
  - "*.csv"
```

Nói với Kestra:

> Hãy lấy các file `.csv` được tạo bởi task này làm output của task.

Sau khi task chạy:

```text
yellow_tripdata_2019-01.csv
```

được Kestra quản lý như output file.

Vì vậy task phía sau có thể truy cập nó thông qua:

```text
outputs.extract.outputFiles
```

---

# 9. `taskRunner`

```yaml
taskRunner:
  type: io.kestra.plugin.core.runner.Process
```

Nói rằng shell command chạy dưới dạng **process**.

Tức là Kestra thực thi command trên environment nơi task runner hoạt động.

---

# 10. Download dataset

```bash
wget -qO- https://github.com/DataTalksClub/nyc-tlc-data/releases/download/{{inputs.taxi}}/{{render(vars.file)}}.gz | gunzip > {{render(vars.file)}}
```

Đây là command cực kỳ quan trọng.

Giả sử:

```text
taxi = yellow
file = yellow_tripdata_2019-01.csv
```

command trở thành:

```bash
wget -qO- https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2019-01.csv.gz | gunzip > yellow_tripdata_2019-01.csv
```

---

# 11. Phân tích command

## `wget`

```bash
wget URL
```

Dùng để download file từ internet.

---

## `-q`

```bash
-q
```

= quiet.

Không in nhiều output.

---

## `-O-`

```bash
-O-
```

Nói:

> Đưa nội dung download ra stdout thay vì lưu trực tiếp thành file.

Nên:

```bash
wget -qO- URL
```

có nghĩa gần giống:

```text
download file
      ↓
stdout
```

---

# 12. Pipe `|`

```bash
wget ... | gunzip
```

Pipe chuyển output của command bên trái thành input của command bên phải.

```text
wget
  │
  │ compressed data
  ▼
gunzip
```

---

# 13. `gunzip`

Dataset trên GitHub có dạng:

```text
yellow_tripdata_2019-01.csv.gz
```

`.gz` là compressed file.

```bash
gunzip
```

giải nén nó.

---

# 14. `>`

```bash
gunzip > yellow_tripdata_2019-01.csv
```

`>` redirect stdout vào file.

Kết quả:

```text
yellow_tripdata_2019-01.csv
```

---

# 15. Toàn bộ Extract

```text
GitHub
   │
   │ .csv.gz
   ▼
 wget
   │
   │ compressed bytes
   ▼
 gunzip
   │
   │ CSV
   ▼
yellow_tripdata_2019-01.csv
```

---

# 16. `if_yellow_taxi`

```yaml
- id: if_yellow_taxi
  type: io.kestra.plugin.core.flow.If
  condition: "{{inputs.taxi == 'yellow'}}"
```

Đây là conditional branching.

Nếu:

```text
inputs.taxi == yellow
```

thì chạy:

```yaml
then:
```

Nếu chọn:

```text
green
```

thì toàn bộ nhánh này bị skip.

---

# 17. Tại sao phải tách Yellow và Green?

Vì schema của hai dataset khác nhau.

Yellow có:

```text
tpep_pickup_datetime
tpep_dropoff_datetime
```

Green có:

```text
lpep_pickup_datetime
lpep_dropoff_datetime
```

Ngoài ra Green có:

```text
ehail_fee
trip_type
```

trong khi Yellow không có.

Do đó không thể dùng cùng một schema.

---

# 18. Create Yellow table

```sql
CREATE TABLE IF NOT EXISTS public.yellow_tripdata (
    unique_row_id text,
    filename text,
    VendorID text,
    tpep_pickup_datetime timestamp,
    ...
);
```

Đây là **main/final table**.

```text
yellow_tripdata
```

sẽ chứa dữ liệu cuối cùng.

---

## `IF NOT EXISTS`

```sql
CREATE TABLE IF NOT EXISTS
```

Nếu table chưa tồn tại:

```text
CREATE
```

Nếu đã tồn tại:

```text
không tạo lại
```

Điều này rất quan trọng vì workflow có thể chạy nhiều lần.

---

# 19. Tại sao `unique_row_id` và `filename` không có trong CSV?

CSV gốc không nhất thiết có:

```text
unique_row_id
filename
```

Hai field này được workflow **bổ sung**.

```text
CSV
 ↓
staging
 ↓
add unique_row_id
 ↓
add filename
 ↓
final table
```

Đây là metadata phục vụ Data Engineering.

---

# 20. Data types

Ví dụ:

```sql
VendorID text
```

VendorID được lưu dạng text.

```sql
tpep_pickup_datetime timestamp
```

thời gian pickup.

```sql
passenger_count integer
```

số hành khách.

```sql
trip_distance double precision
```

khoảng cách.

```sql
fare_amount double precision
```

tiền fare.

---

# 21. Staging table

```yaml
- id: yellow_create_staging_table
```

Tạo:

```text
yellow_tripdata_staging
```

Schema gần như giống final table.

Tại sao cần staging?

Vì ta muốn:

```text
Raw CSV
   ↓
Staging
   ↓
Transform
   ↓
MERGE
   ↓
Final
```

Thay vì:

```text
Raw CSV
   ↓
Final
```

Staging giúp pipeline dễ kiểm soát và idempotent hơn.

---

# 22. Truncate staging

```sql
TRUNCATE TABLE public.yellow_tripdata_staging;
```

`TRUNCATE` xóa toàn bộ rows trong staging.

Ví dụ:

```text
Before:

yellow_tripdata_staging
100 rows

        ↓ TRUNCATE

0 rows
```

Nhưng **không xóa table**.

Khác với:

```sql
DROP TABLE
```

`DROP TABLE` xóa cả cấu trúc table.

---

# 23. Copy CSV → PostgreSQL

```yaml
- id: yellow_copy_in_to_staging_table
  type: io.kestra.plugin.jdbc.postgresql.CopyIn
```

Đây là task dùng PostgreSQL `COPY` để load CSV.

```yaml
format: CSV
```

Nguồn:

```yaml
from: "{{render(vars.data)}}"
```

Đích:

```yaml
table: "{{render(vars.staging_table)}}"
```

---

# 24. `header: true`

```yaml
header: true
```

CSV có header:

```csv
VendorID,tpep_pickup_datetime,tpep_dropoff_datetime,...
1,2019-01-01 00:00:00,...
```

PostgreSQL sẽ bỏ qua dòng header.

---

# 25. `columns`

```yaml
columns:
  [VendorID,tpep_pickup_datetime,tpep_dropoff_datetime,...]
```

Đây là mapping:

```text
CSV column
     ↓
PostgreSQL column
```

Ví dụ:

```text
CSV:

VendorID
tpep_pickup_datetime
tpep_dropoff_datetime

        ↓

staging:

VendorID
tpep_pickup_datetime
tpep_dropoff_datetime
```

---

# 26. Tại sao không copy `unique_row_id` và `filename`?

Vì CSV không có chúng.

Sau khi COPY:

```text
unique_row_id = NULL
filename       = NULL
```

Sau đó workflow mới populate hai column này.

---

# 27. Generate `unique_row_id`

Đây là một trong những phần quan trọng nhất:

```sql
UPDATE public.yellow_tripdata_staging
SET 
  unique_row_id = md5(
    COALESCE(CAST(VendorID AS text), '') ||
    COALESCE(CAST(tpep_pickup_datetime AS text), '') || 
    COALESCE(CAST(tpep_dropoff_datetime AS text), '') || 
    COALESCE(PULocationID, '') || 
    COALESCE(DOLocationID, '') || 
    COALESCE(CAST(fare_amount AS text), '') || 
    COALESCE(CAST(trip_distance AS text), '')      
  ),
  filename = 'yellow_tripdata_2019-01.csv';
```

Mục tiêu:

> Tạo một ID đại diện cho một record.

---

# 28. `||` trong PostgreSQL

```sql
A || B || C
```

là nối chuỗi.

Ví dụ:

```text
VendorID = 1
pickup = 2019-01-01
dropoff = 2019-01-01
```

Có thể tạo:

```text
12019-01-012019-01-01...
```

rồi hash nó.

---

# 29. `CAST(... AS text)`

Ví dụ:

```sql
CAST(VendorID AS text)
```

chuyển dữ liệu thành text.

Tại sao?

Vì ta đang xây dựng một chuỗi để hash.

---

# 30. `COALESCE`

Ví dụ:

```sql
COALESCE(PULocationID, '')
```

Nếu:

```text
PULocationID = NULL
```

thì:

```text
''
```

được sử dụng.

Nếu không có `COALESCE`, `NULL` có thể làm kết quả concatenation thành `NULL`.

---

# 31. `md5()`

```sql
md5(...)
```

biến chuỗi thành hash.

Ví dụ conceptually:

```text
"1|2019-01-01|2019-01-02|..."
                    ↓
                 md5()
                    ↓
        "8f14e45fceea167a5a36dedd4bea2543"
```

Kết quả là một chuỗi hash 32 ký tự hex.

---

# 32. Tại sao cần `unique_row_id`?

Giả sử workflow chạy:

```text
yellow 2019-01
```

lần đầu:

```text
10,000,000 rows
```

Sau đó bạn chạy lại cùng tháng.

Nếu chỉ:

```sql
INSERT
```

thì có thể:

```text
10M
 ↓
20M
```

bị duplicate.

Nhưng với:

```text
unique_row_id
```

workflow có thể kiểm tra:

```text
record này đã tồn tại chưa?
```

---

# 33. `MERGE`

Đây là phần quan trọng nhất:

```sql
MERGE INTO {{render(vars.table)}} AS T
USING {{render(vars.staging_table)}} AS S
ON T.unique_row_id = S.unique_row_id
WHEN NOT MATCHED THEN
  INSERT (...)
  VALUES (...);
```

Có hai table:

```text
T = target/final table
S = staging table
```

Ví dụ:

```text
yellow_tripdata         ← T
yellow_tripdata_staging ← S
```

---

# 34. `ON`

```sql
ON T.unique_row_id = S.unique_row_id
```

PostgreSQL tìm record tương ứng.

Ví dụ:

```text
T:
ABC
DEF
GHI

S:
DEF
GHI
JKL
```

So sánh:

```text
DEF → exists
GHI → exists
JKL → doesn't exist
```

---

# 35. `WHEN NOT MATCHED`

```sql
WHEN NOT MATCHED THEN
  INSERT (...)
```

Nếu record trong staging **không tồn tại** ở final table:

```text
INSERT
```

Ví dụ:

```text
T = ABC, DEF, GHI
S = DEF, GHI, JKL

              ↓ MERGE

T = ABC, DEF, GHI, JKL
```

Không insert lại:

```text
DEF
GHI
```

---

# 36. Đây chính là cơ chế chống duplicate

Pipeline:

```text
CSV
 ↓
staging
 ↓
generate hash
 ↓
MERGE
 │
 ├── exists → bỏ qua
 │
 └── new    → INSERT
```

Đây là lý do workflow có thể chạy lại mà không liên tục duplicate data.

---

# 37. Green branch

Phần Green gần như giống Yellow:

```text
create table
      ↓
create staging
      ↓
truncate staging
      ↓
COPY CSV
      ↓
generate unique ID
      ↓
MERGE
```

Nhưng schema khác.

---

# 38. Green schema

Green có:

```sql
lpep_pickup_datetime
lpep_dropoff_datetime
```

thay vì:

```sql
tpep_pickup_datetime
tpep_dropoff_datetime
```

Ngoài ra:

```sql
ehail_fee
trip_type
```

là các field riêng của Green.

---

# 39. Green unique ID

```sql
md5(
  COALESCE(CAST(VendorID AS text), '') ||
  COALESCE(CAST(lpep_pickup_datetime AS text), '') || 
  COALESCE(CAST(lpep_dropoff_datetime AS text), '') || 
  COALESCE(PULocationID, '') || 
  COALESCE(DOLocationID, '') || 
  COALESCE(CAST(fare_amount AS text), '') || 
  COALESCE(CAST(trip_distance AS text), '')      
)
```

Concept giống Yellow:

```text
business fields
      ↓
concatenate
      ↓
MD5
      ↓
unique_row_id
```

---

# 40. `filename`

Workflow cũng lưu:

```sql
filename = '{{render(vars.file)}}'
```

Ví dụ:

```text
yellow_tripdata_2019-01.csv
```

Tại sao hữu ích?

Khi debug hoặc audit, bạn có thể biết:

```text
record này đến từ file nào?
```

Ví dụ:

```text
unique_row_id | filename
--------------|---------------------------
ABC123        | yellow_tripdata_2019-01.csv
DEF456        | yellow_tripdata_2019-02.csv
```

---

# 41. `purge_files`

Cuối workflow:

```yaml
- id: purge_files
  type: io.kestra.plugin.core.storage.PurgeCurrentExecutionFiles
```

Task này xóa output files của execution hiện tại.

CSV:

```text
yellow_tripdata_2019-01.csv
```

được tạo trong execution.

Sau khi load database xong:

```text
CSV
 ↓
PostgreSQL
 ↓
CSV không cần nữa
 ↓
PURGE
```

---

# 42. Tại sao phải purge?

Nếu không:

```text
Execution 1 → CSV
Execution 2 → CSV
Execution 3 → CSV
Execution 4 → CSV
...
```

Storage có thể tăng lên.

Do đó:

```text
process → load → delete temporary files
```

là hợp lý.

---

# 43. `pluginDefaults`

Cuối cùng:

```yaml
pluginDefaults:
  - type: io.kestra.plugin.jdbc.postgresql
    values:
      url: jdbc:postgresql://pgdatabase:5432/ny_taxi
      username: root
      password: root
```

Đây là **default configuration** cho PostgreSQL plugin.

Thay vì mỗi task viết:

```yaml
url: ...
username: ...
password: ...
```

thì khai báo một lần.

---

# 44. JDBC URL

```text
jdbc:postgresql://pgdatabase:5432/ny_taxi
```

Phân tích:

```text
jdbc
 │
 └── PostgreSQL
       │
       ├── host = pgdatabase
       ├── port = 5432
       └── database = ny_taxi
```

---

# 45. Tại sao host là `pgdatabase`?

Trong Docker Compose trước đó của bạn có service:

```yaml
pgdatabase:
  image: postgres
```

Trong Docker network, container có thể giao tiếp với nhau bằng **service name**.

Do đó Kestra container có thể gọi:

```text
pgdatabase:5432
```

thay vì:

```text
localhost:5432
```

Đây là điểm cực kỳ quan trọng khi làm Docker.

```text
Kestra container
       │
       │ PostgreSQL connection
       ▼
pgdatabase:5432
       │
       ▼
ny_taxi
```

---

# 46. Toàn bộ workflow bằng một ví dụ

Giả sử bạn chọn:

```text
taxi = yellow
year = 2019
month = 01
```

### Step 1 — Variables

```text
file =
yellow_tripdata_2019-01.csv

staging_table =
public.yellow_tripdata_staging

table =
public.yellow_tripdata
```

---

### Step 2 — Download

Kestra chạy:

```bash
wget .../yellow/yellow_tripdata_2019-01.csv.gz \
| gunzip \
> yellow_tripdata_2019-01.csv
```

---

### Step 3 — Create final table

```text
public.yellow_tripdata
```

nếu chưa tồn tại.

---

### Step 4 — Create staging

```text
public.yellow_tripdata_staging
```

---

### Step 5 — Clear staging

```sql
TRUNCATE TABLE public.yellow_tripdata_staging;
```

---

### Step 6 — Load CSV

```text
yellow_tripdata_2019-01.csv
              ↓
COPY
              ↓
yellow_tripdata_staging
```

---

### Step 7 — Generate ID

Ví dụ:

```text
VendorID
pickup
dropoff
PULocationID
DOLocationID
fare
distance
```

↓

```text
concatenate
```

↓

```text
md5
```

↓

```text
unique_row_id
```

---

### Step 8 — MERGE

```text
staging
   │
   ├── row đã tồn tại ──────→ bỏ qua
   │
   └── row mới ─────────────→ INSERT
```

---

### Step 9 — Cleanup

```text
CSV temporary file
        ↓
      purge
```

---

# 47. Mental model cần nhớ

Bạn có thể nhớ workflow này bằng 6 chữ:

> **D → S → C → I → M → P**

| Step  | Ý nghĩa             |
| ----- | ------------------- |
| **D** | Download            |
| **S** | Staging             |
| **C** | Copy                |
| **I** | Identify unique row |
| **M** | Merge               |
| **P** | Purge               |

Hoặc nhìn theo Data Engineering:

```text
EXTRACT
   ↓
Download .csv.gz
   ↓
LOAD
   ↓
PostgreSQL staging
   ↓
TRANSFORM
   ↓
unique_row_id + filename
   ↓
LOAD/MERGE
   ↓
Production table
   ↓
CLEANUP
```

---

# 48. Một điểm rất đáng chú ý trong code

`unique_row_id` **không thực sự là database-generated primary key**.

Nó là:

```text
MD5(
  một tập hợp các column
)
```

Cụ thể:

```text
VendorID
+ pickup time
+ dropoff time
+ pickup location
+ dropoff location
+ fare
+ trip distance
```

Do đó nó là một **deterministic hash-based identifier**.

Cùng một input:

```text
A + B + C + D
```

sẽ tạo cùng một hash.

```text
run 1 → ABC → hash X
run 2 → ABC → hash X
run 3 → ABC → hash X
```

→ giúp `MERGE` nhận diện record đã tồn tại.

---

# 49. Nhưng có một caveat kỹ thuật

Cách tạo ID này **không đảm bảo tuyệt đối uniqueness**.

Ví dụ hai records có cùng:

```text
VendorID
pickup
dropoff
PULocationID
DOLocationID
fare
trip_distance
```

thì chúng sẽ có cùng `unique_row_id`.

Vì vậy trong production system, khi cần đảm bảo identity tuyệt đối, thường phải cân nhắc một business key tốt hơn hoặc một cơ chế ID phù hợp với source data.

Nhưng đối với bài học **Data Engineering Zoomcamp**, cách này rất hữu ích để minh họa:

```text
deduplication
+
idempotent loading
+
staging/merge pattern
```

---

# 50. Tóm tắt từng Task

| Task                                | Vai trò                                  |
| ----------------------------------- | ---------------------------------------- |
| `set_label`                         | Gắn metadata cho execution               |
| `extract`                           | Download + giải nén CSV                  |
| `if_yellow_taxi`                    | Chạy logic Yellow nếu taxi = yellow      |
| `yellow_create_table`               | Tạo final table                          |
| `yellow_create_staging_table`       | Tạo staging table                        |
| `yellow_truncate_staging_table`     | Xóa data staging cũ                      |
| `yellow_copy_in_to_staging_table`   | CSV → staging                            |
| `yellow_add_unique_id_and_filename` | Tạo hash ID + filename                   |
| `yellow_merge_data`                 | Deduplicate + insert record mới          |
| `if_green_taxi`                     | Chạy logic Green nếu taxi = green        |
| `green_*`                           | Logic tương tự Yellow nhưng schema Green |
| `purge_files`                       | Xóa temporary output                     |

---

## 51. Sơ đồ cuối cùng

```text
                    USER INPUT
                        │
          ┌─────────────┼─────────────┐
          │             │             │
        taxi          year          month
          │             │             │
          └─────────────┼─────────────┘
                        ↓
                 Build filename
                        ↓
          yellow_tripdata_2019-01.csv
                        │
                        ↓
             GitHub .csv.gz
                        │
                     wget
                        │
                    gunzip
                        ↓
                     CSV
                        │
             ┌──────────┴──────────┐
             ↓                     ↓
        taxi=yellow           taxi=green
             ↓                     ↓
       Yellow schema         Green schema
             ↓                     ↓
          staging               staging
             │                     │
             ↓                     ↓
       COPY CSV → DB         COPY CSV → DB
             │                     │
             ↓                     ↓
       Generate MD5           Generate MD5
       unique_row_id          unique_row_id
             │                     │
             └──────────┬──────────┘
                        ↓
                      MERGE
                        │
                 ┌──────┴──────┐
                 ↓             ↓
               EXISTS        NEW
                 │             │
               SKIP          INSERT
                 └──────┬──────┘
                        ↓
                  Final table
                        ↓
                      PURGE
                        ↓
                  Cleanup files
```

**Nếu học để đi Data Engineering**, 4 concept quan trọng nhất của workflow này là:

1. **Kestra `inputs` + `variables`** → parameterize workflow.
2. **Staging table** → không đẩy raw data trực tiếp vào production table.
3. **`unique_row_id` + MD5** → tạo deterministic identifier để deduplicate.
4. **`MERGE`** → biến pipeline thành dạng gần **idempotent**, chạy lại cùng file không insert lại những record đã tồn tại.
