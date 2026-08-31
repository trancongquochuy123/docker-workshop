# Data Engineering Zoomcamp — Module 2: Workflow Orchestration & Kestra Fundamentals

> **Focus:** Hiểu Workflow Orchestration, Kestra và các building blocks để bắt đầu xây dựng Data Engineering Pipeline.

---

## 🎯 TL;DR

1. ⭐ **Workflow Orchestration** = điều phối nhiều tool độc lập để chúng phối hợp thành một workflow/pipeline.
2. ⭐ **Orchestrator** đóng vai trò như **conductor**: quyết định task nào chạy, khi nào chạy và xử lý execution.
3. ⭐ **Kestra** là một **open-source orchestration platform** dùng để quản lý workflows.
4. ⭐ Kestra có thể xây workflow bằng **code, no-code hoặc AI**.
5. ⭐ Kestra **language agnostic** → workflow có thể sử dụng nhiều ngôn ngữ/tool khác nhau.
6. ⭐ Một workflow Kestra được xây từ các **tasks**, mỗi task có `id`, `type` và các `properties`.
7. ⭐ **Inputs** đưa dữ liệu vào workflow khi execution bắt đầu.
8. ⭐ **Variables** lưu các giá trị dạng key-value để tái sử dụng trong workflow.
9. ⭐ **Outputs** cho phép task tạo dữ liệu và truyền dữ liệu sang task khác.
10. ⭐ **Triggers** quyết định workflow bắt đầu khi nào; source đề cập **schedule** và **event-based**.
11. ⭐ **Concurrency** kiểm soát số execution của cùng workflow được chạy đồng thời.
12. ⭐ Kestra cung cấp **logging, monitoring và execution view** để quan sát workflow.

---

# 🎯 Learning Objectives

Sau bài này, bạn có thể:

* Giải thích **Workflow Orchestration** là gì.
* Hiểu vai trò của **Kestra** trong Data Engineering.
* Phân biệt:

  * Workflow
  * Task
  * Input
  * Variable
  * Output
  * Trigger
  * Plugin Defaults
  * Concurrency
* Hiểu cách các task truyền dữ liệu cho nhau.
* Biết cách sử dụng **Expressions** để tham chiếu dữ liệu.
* Biết cách dùng `render` để render expressions đệ quy.
* Hiểu cách Kestra kết hợp với:

  * Python
  * PostgreSQL
  * Google Cloud
* Hiểu cách một **ETL pipeline** được orchestration bởi Kestra.
* Có thể chạy Kestra bằng **Docker Compose** theo setup của source.

---

# 🧠 Mental Model

## 1. Workflow Orchestration

Tư duy đơn giản:

```text
                  ORCHESTRATOR
                     Kestra
                       │
          ┌────────────┼────────────┐
          ↓            ↓            ↓
       Python       Database      Storage
          │            │            │
          └────────────┼────────────┘
                       ↓
                    Pipeline
```

Ví dụ ETL:

```text
Source
  │
  ↓
Extract
  │
  ↓
Python Transform
  │
  ↓
PostgreSQL
```

Kestra đứng ở giữa để **điều phối** các bước.

### 🎵 Music analogy

```text
Music Orchestra
────────────────────────

Instruments
Trumpet ─┐
Violin  ─┼──→ Orchestra
Drums   ─┘
             ↑
         Conductor


Data Engineering
────────────────────────

Python ──────┐
Database ────┼──→ Data Pipeline
Storage ─────┘
                 ↑
               Kestra
             Orchestrator
```

**Remember:**

> **Tools do the work — Orchestrator coordinates the work.**

---

# ⭐ Core Concepts

## ⭐ 1. Workflow Orchestration

### What

**Workflow Orchestration** là việc điều phối nhiều tools/tasks độc lập để chúng hoạt động cùng nhau thành một workflow.

Ví dụ:

```text
Extract data
     ↓
Python transformation
     ↓
Load database
```

### Why

Nếu không có orchestrator:

```text
Manual step 1
     ↓
Manual step 2
     ↓
Manual step 3
```

Có thể phải tự quản lý:

* Thứ tự execution
* Khi nào task chạy
* Task nào thất bại
* Logging
* Scheduling
* Data passing

Orchestrator gom những logic này vào một workflow.

### How

Kestra có thể:

* Chạy tasks theo workflow.
* Pass data giữa các tasks.
* Log execution.
* Detect failures.
* Chạy tasks theo logic orchestration.
* Chạy tasks theo parallel/loop.
* Tự động trigger workflow.
* Schedule workflow.
* Trigger dựa trên event.

### Example

```text
Extract
   ↓
Transform
   ↓
Load
```

Kestra đảm bảo các bước được orchestration thành một pipeline.

**Remember:**

> **Orchestration = điều phối workflow, không phải tự mình làm toàn bộ processing.**

---

# ⭐ 2. Kestra

### What

Kestra là:

> **Open-source orchestration platform**

Source mô tả Kestra là nền tảng orchestration có khả năng mở rộng và dùng để quản lý business-critical workflows.

### Why

Data Engineering thường sử dụng nhiều công cụ:

```text
Python
PostgreSQL
Google Cloud
BigQuery
Storage
...
```

Kestra giúp kết nối và điều phối chúng trong một workflow.

### Key Features

| Feature             | Ý nghĩa                                    |
| ------------------- | ------------------------------------------ |
| Workflow as Code    | Xây workflow bằng code                     |
| No-code             | Có thể dùng no-code editor                 |
| AI                  | Có AI co-pilot hỗ trợ                      |
| Plugin Library      | Kết nối nhiều tools                        |
| Language Agnostic   | Không bị giới hạn một programming language |
| Logging             | Theo dõi execution                         |
| Error Alerting      | Thông báo khi có lỗi                       |
| Schedule Trigger    | Chạy theo lịch                             |
| Event-based Trigger | Chạy khi event xảy ra                      |

### Remember

> **Kestra = conductor của Data Engineering workflow.**

---

# ⭐ 3. Plugin Library

### What

Kestra có một **plugin library** với hơn 1,000 dedicated plugins theo source.

Các ví dụ trong bài:

```text
Kestra
 ├── PostgreSQL
 ├── Google Cloud
 └── Python
```

### Why

Không cần tự xây integration cho từng tool.

### Example

Trong module này, Kestra sẽ kết nối với:

```text
PostgreSQL
Google Cloud
Python
```

**Remember:**

> Plugin giúp Kestra nói chuyện với các tools bên ngoài.

---

# ⭐ 4. Language Agnostic

### What

Kestra **language agnostic** nghĩa là không bị giới hạn chỉ chạy một programming language.

Source đưa ra ví dụ:

```text
Python → nhanh để viết
Go / C → có thể phù hợp khi cần performance
```

### Why

Bạn có thể chọn language dựa trên công việc thay vì bị ép dùng language của orchestrator.

### Mental Model

```text
             Kestra
                │
       ┌────────┼────────┐
       ↓        ↓        ↓
    Python      Go       C
```

**Remember:**

> Chọn language phù hợp với task, không phải vì orchestrator bắt buộc.

---

# ⭐ 5. Workflow

### What

Workflow là tập hợp các **tasks** được orchestration để thực hiện một công việc.

Mental model:

```text
Workflow
   │
   ├── Task 1
   ├── Task 2
   ├── Task 3
   └── Task 4
```

### Source-confirmed properties

Mỗi workflow có:

```yaml
id:
namespace:
tasks:
```

`id` và `namespace` của workflow được cố định sau khi workflow được save theo source.

Nếu cần thay đổi chúng:

```text
Create new workflow
      ↓
Copy YAML
      ↓
Modify id / namespace
      ↓
Save
```

**Remember:**

> **Workflow = container chứa các tasks.**

---

# ⭐ 6. Task

### What

**Task** là một bước thực thi bên trong workflow.

Workflow có thể chứa nhiều tasks.

```text
Workflow
   │
   ├── Log
   ├── Return
   ├── Sleep
   └── Log
```

### Task Properties

Task có:

```yaml
id:
type:
```

và các properties riêng.

Một số properties:

* Required
* Optional

### Example từ source

Các task được demo:

```text
Log Task
Return Task
Sleep Task
```

`Sleep` được cấu hình để pause workflow trong **15 seconds**.

### Documentation

Kestra cung cấp documentation cho từng task/plugin.

Documentation cho biết:

* Examples
* Required properties
* Optional properties
* Default values
* Possible values

**Remember:**

> `type` xác định task làm gì; `properties` xác định task hoạt động như thế nào.

---

# ⭐ 7. Inputs

### What

**Input** là dữ liệu được truyền vào workflow khi execution bắt đầu.

```text
User / External Input
        ↓
     Workflow
```

### Why

Workflow có thể cần dữ liệu đầu vào như:

* File
* Date/time
* Options
* String

### Example

Source sử dụng:

```yaml
inputs:
  - type: STRING
    id: name
    defaults: Will
```

> Syntax trên phản ánh cấu trúc minh họa trong source; hãy dùng documentation của phiên bản Kestra đang chạy để xác nhận property name chính xác.

Khi execute workflow:

```text
Execute
   ↓
Input: name
   ↓
Workflow
```

Nếu có default value, input được điền sẵn.

**Remember:**

> **Input = data đi vào workflow.**

---

# ⭐ 8. Expressions

### What

**Expression** cho phép tham chiếu dữ liệu động trong workflow.

Ví dụ source dùng input:

```text
input.name
```

Mental model:

```text
Input
  │
  ↓
input.name
  │
  ↓
Expression
  │
  ↓
Task / Variable
```

### Why

Không cần hard-code dữ liệu.

Thay vì:

```text
hello Will
```

có thể dùng:

```text
hello {{ input.name }}
```

để giá trị thay đổi theo execution.

**Remember:**

> Expression = cách lấy dữ liệu động trong workflow.

---

# ⭐ 9. Variables

### What

Variables là các **key-value pairs**.

```text
key → value
```

Ví dụ concept:

```text
base_url → https://example.com
```

### Why

Khi một giá trị được dùng nhiều lần, có thể định nghĩa một lần và reference lại.

```text
Variable
   │
   ├── Task 1
   ├── Task 2
   └── Task 3
```

### Example

Source minh họa use case:

```text
API request
```

Nếu cùng một URL được sử dụng nhiều lần:

```text
variables
   ↓
API URL
   ↓
Multiple tasks
```

### Connection với Input

Có thể chain:

```text
Input
  ↓
Variable
  ↓
Task
```

Ví dụ:

```text
Input = path
       ↓
Variable = base URL + path
       ↓
HTTP request
```

**Remember:**

> **Input = dữ liệu được đưa vào. Variable = giá trị muốn tái sử dụng trong workflow.**

---

# ⭐ 10. `render`

### What

Source sử dụng `render` để **render expressions recursively**.

### Why

Khi một expression chứa một expression khác, cần render nhiều lớp.

Mental model:

```text
Input
  ↓
Variable
  ↓
render
  ↓
Final value
```

Source minh họa:

```text
input.name
    ↓
variable
    ↓
render
    ↓
"hello Will"
```

Nếu không render recursive, expression bên trong có thể vẫn còn ở dạng string.

### Remember

> `render` giúp expressions được render tiếp khi expression chứa expression khác.

---

# ⭐ 11. Outputs

### What

**Output** là dữ liệu được task tạo ra trong quá trình workflow execution.

```text
Task A
  │
  │ output
  ↓
Task B
```

### Why

Các task cần truyền dữ liệu cho nhau.

Ví dụ:

```text
Extract CSV
     ↓
Output
     ↓
Python
     ↓
Transform CSV
```

### Example từ source

`Return` task tạo output.

Output có thể được access theo concept:

```text
outputs.<task_id>.<output_name>
```

Ví dụ source:

```text
outputs.generate_output.value
```

Trong đó:

```text
generate_output
      ↑
    task ID

value
      ↑
 output name
```

### Real Data Engineering Use Case

```text
Extract CSV
     ↓
CSV output
     ↓
Python task
     ↓
Transform
```

**Remember:**

> **Output = data được tạo ra bởi task và có thể được task khác sử dụng.**

---

# ⭐ 12. Plugin Defaults

### What

**Plugin Defaults** cho phép định nghĩa properties dùng chung cho nhiều tasks cùng loại.

### Why

Tránh lặp lại configuration.

Không dùng defaults:

```text
Log Task 1 → level: error
Log Task 2 → level: error
Log Task 3 → level: error
```

Có defaults:

```text
Plugin Defaults
      │
      ↓
level: error
      │
 ┌────┼────┐
 ↓    ↓    ↓
Log  Log  Log
```

### Source Use Case

Ba `log` tasks đều muốn:

```text
level = error
```

Thay vì khai báo ba lần, có thể định nghĩa một lần bằng Plugin Defaults.

Source cũng đề cập việc dùng concept này sau đó để định nghĩa:

```text
PostgreSQL database/login details
```

**Remember:**

> **Plugin Defaults = configure once, reuse across tasks of that type.**

---

# ⭐ 13. Trigger

### What

**Trigger** quyết định workflow bắt đầu execution khi nào.

```text
Trigger
   ↓
Workflow
   ↓
Tasks
```

### Types được source đề cập

```text
Schedule
Event-based
```

### Schedule

Workflow chạy theo lịch.

Ví dụ concept:

```text
Nightly job
     ↓
Workflow starts
```

### Event-based

Workflow bắt đầu khi một event xảy ra.

Source đưa ví dụ:

```text
Data arrives
     ↓
Storage bucket / data lake
     ↓
Workflow starts
```

### Trigger Properties

Trigger có concept tương tự task:

```text
id
type
properties
```

### Disabled

Tasks và triggers đều hỗ trợ:

```text
disabled
```

Dùng để ngăn workflow tự động chạy.

Trong source, `disabled` được dùng để tránh workflow tự động chạy background trong lúc demo.

**Remember:**

> **Trigger = "Khi nào workflow bắt đầu?"**

---

# ⭐ 14. Concurrency

### What

**Concurrency** kiểm soát số execution của cùng workflow được phép chạy đồng thời và behavior khi vượt giới hạn.

### Why

Đặc biệt quan trọng khi nhiều execution cùng ghi vào database.

Ví dụ:

```text
Execution 1 ──┐
Execution 2 ──┼──→ PostgreSQL
Execution 3 ──┘
```

Nếu không kiểm soát concurrency, nhiều executions có thể cùng thao tác trên database.

### Source Example

Source cấu hình:

```text
Maximum active executions = 2
```

Khi:

```text
Execution 1 → RUNNING
Execution 2 → RUNNING
Execution 3 → FAIL
```

Khi một execution hoàn thành:

```text
Execution 1 → SUCCESS
                 ↓
            Slot opens
                 ↓
Execution 3 → can run
```

### Mental Model

```text
Concurrency = 2

┌─────────────┐
│ Slot 1      │ → Execution A
├─────────────┤
│ Slot 2      │ → Execution B
└─────────────┘

Execution C
     ↓
No available slot
     ↓
FAIL
```

**Remember:**

> **Concurrency = giới hạn số execution chạy cùng lúc.**

---

# ⭐ 15. Execution View & Observability

### What

Kestra cung cấp execution view để quan sát workflow đang chạy và đã chạy.

Có thể xem:

* Task execution
* Logs
* Duration
* Failed tasks
* Skipped tasks
* Outputs
* Topology

### Example

```text
Workflow Execution
       │
       ├── Log
       ├── Sleep
       ├── Return
       └── Log
```

Execution view cho phép nhìn thấy task nào mất thời gian.

Source example:

```text
Sleep = 15 seconds
```

nên đây là task mất thời gian lâu nhất trong execution demo.

### Observability Mental Model

```text
Workflow
   │
   ├── Execution status
   ├── Logs
   ├── Outputs
   ├── Duration
   └── Topology
```

**Remember:**

> Không chỉ chạy pipeline — phải biết pipeline đang làm gì và có lỗi ở đâu.

---

# 💻 Hands-on

## Goal

Chạy Kestra bằng Docker Compose và tạo workflow đầu tiên với:

```text
Workflow
 ↓
Input
 ↓
Variable
 ↓
Log
 ↓
Sleep
 ↓
Return / Output
```

---

## Step 1 — Chuẩn bị Docker Compose

Source sử dụng các container:

```text
Kestra
PostgreSQL for Kestra
PostgreSQL for pipeline data
pgAdmin
```

Mental model:

```text
Docker Compose
│
├── Kestra
│
├── PostgreSQL
│   └── Kestra metadata
│
├── PostgreSQL
│   └── Pipeline data
│
└── pgAdmin
```

Ngoài các services, source thêm volumes để lưu data:

```text
PostgreSQL volume
Kestra volume
```

> **Lưu ý:** Source yêu cầu sử dụng Docker Compose configuration trong repository của module 2 và copy các services/volumes tương ứng vào configuration của module 1.

---

## Step 2 — Start Services

Source sử dụng:

```bash
docker compose up
```

Sau khi chạy, Docker sẽ:

```text
Pull Kestra image
      ↓
Start PostgreSQL
      ↓
Start Kestra PostgreSQL
      ↓
Start pgAdmin
      ↓
Start Kestra
```

### ⚠️ Warning

`docker compose up` sẽ **start containers** và có thể pull images.

Không sử dụng các command xóa resources nếu bạn chưa hiểu tác động.

---

## Step 3 — Open Kestra

Source truy cập Kestra qua:

```text
localhost:8080
```

> Source transcript ghi `localhost880`, nhưng ngữ cảnh URL bị thiếu ký tự. Hãy ưu tiên configuration thực tế của Docker Compose/module repository để xác định port chính xác.

---

## Step 4 — Login

Source demo tài khoản:

```text
admin@kestra.io
```

> Đây là thông tin từ source demo. Với môi trường thực tế, hãy sử dụng credentials được cấu hình cho deployment của bạn.

---

## Step 5 — Create Workflow

Trong Git repository của module có folder:

```text
flows/
```

Folder này chứa các workflow examples.

Quy trình:

```text
GitHub
  ↓
flows/
  ↓
Copy YAML
  ↓
Kestra
  ↓
Create workflow
  ↓
Paste YAML
  ↓
Topology View
  ↓
Save
```

---

## Step 6 — Explore Workflow

Kiểm tra:

```text
ID
Namespace
Tasks
Inputs
Variables
Outputs
Plugin Defaults
Trigger
Concurrency
```

---

## Step 7 — Execute

Nhấn:

```text
Execute
```

Nếu workflow có input:

```text
name
```

Kestra sẽ yêu cầu nhập input trước execution.

---

## Step 8 — Verify

Kiểm tra:

### Logs

Xem message từ `Log` task.

Expected concept:

```text
hello Will
```

### Output

Kiểm tra output được tạo bởi `Return` task.

### Execution

Kiểm tra:

```text
Task duration
Task status
Logs
Outputs
Topology
```

### Concurrency

Execute workflow nhiều lần để quan sát giới hạn concurrency.

Với source example:

```text
2 executions → running
3rd execution → failed
```

---

# 🌎 Data Engineering Context

Workflow Orchestration nằm ở **layer điều phối** của Data Engineering pipeline.

```text
                  Kestra
              Orchestration
                   │
                   ↓
Source → Ingestion → Storage → Transform → Warehouse → BI
                   │
                   └── coordinates tools
```

Trong module này:

```text
              Kestra
                 │
        ┌────────┼────────┐
        ↓        ↓        ↓
      Extract Transform   Load
        │        │        │
      Source   Python   PostgreSQL
```

Pipeline đầu tiên của module:

```text
New York Taxi Data
       ↓
    Extract
       ↓
   Transform
       ↓
   PostgreSQL
```

Sau đó module mở rộng sang:

```text
Google Cloud Storage
        ↓
      BigQuery
        ↓
       ELT
```

---

# 🔗 Connection

## Module 1

Module 1 đã có:

```text
Docker
PostgreSQL
pgAdmin
```

Module 2 thêm:

```text
Kestra
PostgreSQL for Kestra metadata
```

---

## Module 2

Flow kiến thức:

```text
Workflow Orchestration
        ↓
      Kestra
        ↓
Workflow Concepts
        ↓
Python orchestration
        ↓
ETL Pipeline
        ↓
ELT + GCS + BigQuery
        ↓
AI in Data Engineering
        ↓
Production Deployment
```

---

# 🧪 Practice

## 🟢 Basic — Rebuild Example

Tạo workflow có:

```text
Input
  ↓
Variable
  ↓
Log
  ↓
Sleep
  ↓
Return
```

Kiểm tra:

* Input được nhận.
* Variable được render.
* Log xuất đúng value.
* Sleep tạo delay.
* Return tạo output.

---

## 🟡 Intermediate — Modify

Thay đổi:

```text
name
```

từ giá trị mặc định trong example sang một giá trị khác.

Sau đó kiểm tra:

```text
Log
```

có sử dụng input mới hay không.

Tiếp theo thay đổi:

```text
Sleep duration
```

và quan sát execution duration.

---

## 🔴 Challenge — Data Passing

Thiết kế workflow concept:

```text
Input
  ↓
Variable
  ↓
Task A
  ↓
Output
  ↓
Task B
```

Mục tiêu:

> Task B sử dụng output do Task A tạo ra.

Sau đó kiểm tra output và logs trong Execution View.

---

# ⚠️ Common Mistakes

| Lỗi                         | Nguyên nhân                      | Cách xử lý                                                   |
| --------------------------- | -------------------------------- | ------------------------------------------------------------ |
| Không truy cập được Kestra  | Container/port chưa đúng         | Kiểm tra `docker compose up` và Docker Compose configuration |
| Workflow không chạy tự động | Trigger bị `disabled`            | Kiểm tra `disabled`                                          |
| Input không có giá trị      | Không truyền input/default       | Kiểm tra phần Inputs                                         |
| Variable không render       | Expression chưa được render đúng | Kiểm tra expression và `render`                              |
| Không lấy được output       | Sai task ID/output name          | Kiểm tra `outputs.<task_id>.<output_name>`                   |
| Task không nhận property    | Thiếu required property          | Mở documentation của plugin                                  |
| Execution thứ 3 fail        | Đã đạt concurrency limit         | Kiểm tra concurrency configuration                           |
| Không biết task lỗi ở đâu   | Chưa xem Execution View          | Kiểm tra topology + logs                                     |

---

# 🧠 Knowledge Classification

| Concept                  | Priority        | Lý do                            |
| ------------------------ | --------------- | -------------------------------- |
| Workflow Orchestration   | ⭐ Must Know     | Core concept của module          |
| Kestra                   | ⭐ Must Know     | Orchestrator được sử dụng        |
| Workflow                 | ⭐ Must Know     | Container của tasks              |
| Task                     | ⭐ Must Know     | Building block chính             |
| Inputs                   | ⭐ Must Know     | Data đi vào workflow             |
| Expressions              | ⭐ Must Know     | Dynamic data passing             |
| Variables                | ⭐ Must Know     | Reuse configuration/data         |
| Outputs                  | ⭐ Must Know     | Data passing giữa tasks          |
| Triggers                 | ⭐ Must Know     | Điều khiển workflow start        |
| Concurrency              | ⭐ Must Know     | Control parallel executions      |
| Logging / Execution View | ⭐ Must Know     | Debug & observability            |
| Plugin Defaults          | 🔹 Good to Know | Giảm configuration duplication   |
| `render` recursive       | 🔹 Good to Know | Quan trọng khi chain expressions |
| No-code editor           | 🔹 Good to Know | Một cách build workflow          |
| AI co-pilot              | 🔹 Good to Know | Hỗ trợ xây workflow              |
| Plugin Library           | 🔹 Good to Know | Integration ecosystem            |
| Language Agnostic        | 🔹 Good to Know | Chọn tool/language phù hợp       |
| Production deployment    | 🔬 Optional     | Bonus part của module            |

---

# 🧠 Quick Recall

1. **Workflow Orchestration là gì?**
   → Điều phối nhiều tools/tasks để tạo thành workflow.

2. **Kestra đóng vai trò gì?**
   → Orchestrator/conductor.

3. **Workflow gồm những gì?**
   → Một hoặc nhiều tasks và các configuration liên quan.

4. **Task dùng để làm gì?**
   → Thực hiện một bước trong workflow.

5. **Input khác Output thế nào?**
   → Input đi vào workflow; Output được task tạo ra trong execution.

6. **Variable dùng khi nào?**
   → Khi cần lưu và reuse key-value trong workflow.

7. **Expression dùng để làm gì?**
   → Truy cập dữ liệu động.

8. **`render` dùng để làm gì?**
   → Render expressions recursively.

9. **Trigger trả lời câu hỏi nào?**
   → "Khi nào workflow bắt đầu?"

10. **Concurrency trả lời câu hỏi nào?**
    → "Bao nhiêu execution của workflow được chạy cùng lúc?"

---

# ⚡ Cheat Sheet

| Command / Concept                 | Ý nghĩa                                     |
| --------------------------------- | ------------------------------------------- |
| `docker compose up`               | Start services defined trong Docker Compose |
| Kestra                            | Workflow orchestrator                       |
| Workflow                          | Tập hợp các tasks                           |
| Task                              | Một bước trong workflow                     |
| `id`                              | Identifier của workflow/task                |
| `namespace`                       | Namespace của workflow                      |
| `type`                            | Loại task/trigger                           |
| `properties`                      | Configuration của task/trigger              |
| Input                             | Data đi vào workflow                        |
| Variable                          | Key-value có thể reuse                      |
| Expression                        | Dynamic reference                           |
| `input.name`                      | Reference input `name` theo source          |
| `render`                          | Recursive expression rendering              |
| Output                            | Data do task tạo ra                         |
| `outputs.<task_id>.<output_name>` | Reference task output                       |
| Plugin Defaults                   | Shared configuration cho plugin/task type   |
| Trigger                           | Xác định workflow start                     |
| Schedule                          | Trigger theo lịch                           |
| Event-based                       | Trigger dựa trên event                      |
| `disabled`                        | Disable task/trigger                        |
| Concurrency                       | Giới hạn execution đồng thời                |
| Execution View                    | Quan sát execution                          |
| Logs                              | Theo dõi execution messages                 |
| Topology View                     | Visualize workflow execution                |

---

# ⏱️ 1-Minute Review

```text
KES​TRA
  │
  │ Orchestrates
  ↓
WORKFLOW
  │
  ├── TASKS
  │     ├── Log
  │     ├── Sleep
  │     └── Return
  │
  ├── INPUTS
  │     ↓
  │   workflow data
  │
  ├── VARIABLES
  │     ↓
  │   reusable values
  │
  ├── EXPRESSIONS
  │     ↓
  │   dynamic references
  │
  ├── OUTPUTS
  │     ↓
  │   task → task
  │
  ├── TRIGGERS
  │     ↓
  │   when to start
  │
  ├── CONCURRENCY
  │     ↓
  │   how many executions
  │
  └── OBSERVABILITY
        ↓
      logs
      topology
      outputs
```

### Câu chốt

> **Kestra không thay thế Python, PostgreSQL hay Cloud. Kestra điều phối chúng để cùng hoạt động như một Data Engineering workflow.**

### ETL Connection

```text
EXTRACT
   ↓
TRANSFORM
   ↓
LOAD
```

Kestra đứng phía trên để orchestration:

```text
             KESTRA
                │
      ┌─────────┼─────────┐
      ↓         ↓         ↓
   Extract   Transform    Load
      │         │         │
    Source    Python   PostgreSQL
```

**Nếu chỉ nhớ 5 thứ:**

```text
1. Kestra = Orchestrator
2. Workflow = Tasks + configuration
3. Input → workflow
4. Output → task → task
5. Trigger + Concurrency + Logs = control & observe execution
```

---

## 📌 Background

Các nội dung sau được giữ ở mức background vì source chỉ giới thiệu hoặc đề cập, chưa đi sâu:

* ETL vs ELT
* BigQuery architecture
* Google Cloud Storage architecture
* Production deployment
* AI co-pilot
* Context engineering
* Detailed YAML syntax của từng plugin
* Detailed authentication/configuration cho PostgreSQL
* Parallelism/loop implementation cụ thể

Những phần này sẽ phù hợp hơn khi đi vào các bài tiếp theo của Module 2.
