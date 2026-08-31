# DE Zoomcamp 1.3.2 — Terraform Basics

> **Goal:** Hiểu cách Terraform quản lý infrastructure, sử dụng nhiều resources, variables và function `file()`.

---

## 🎯 TL;DR

* Terraform cho phép định nghĩa infrastructure bằng **code**.
* `terraform plan` → xem trước Terraform sẽ thay đổi gì.
* `terraform apply` → thực sự tạo/thay đổi resources.
* `terraform destroy` → xóa resources do Terraform quản lý.
* Terraform sử dụng **state file** để theo dõi resources đã tạo.
* Có thể tạo nhiều resources trong cùng một configuration.
* `variables.tf` dùng để khai báo variables, giúp configuration linh hoạt và dễ tái sử dụng.
* Dùng `var.<name>` để sử dụng variable.
* `terraform fmt` tự format Terraform code.
* Function `file()` có thể đọc nội dung từ một file.
* `tfvars` là bước tiếp theo để truyền các giá trị khác nhau cho variables.

---

# 🎯 Learning Objectives

Sau bài này, bạn có thể:

* Hiểu vai trò của Terraform State.
* Tạo BigQuery Dataset bằng Terraform.
* Tạo nhiều GCP resources trong một configuration.
* Tạo và sử dụng Terraform variables.
* Hiểu cách dùng `var.<variable_name>`.
* Sử dụng `terraform fmt`.
* Biết function `file()` dùng để làm gì.
* Biết workflow cơ bản:

```text
terraform plan
      ↓
terraform apply
      ↓
terraform destroy
```

---

# 🧠 Mental Model

Terraform có thể hiểu đơn giản như:

```text
Terraform Configuration
        │
        ▼
 terraform plan
        │
        ▼
Xem Terraform sẽ làm gì
        │
        ▼
 terraform apply
        │
        ▼
GCP Resources
        │
        ▼
Terraform State
```

Khi muốn xóa:

```text
terraform destroy
        ↓
GCP Resources bị xóa
        ↓
State được cập nhật
```

### Ý tưởng cốt lõi

Bạn không cần thao tác thủ công từng resource trên GCP.

Thay vào đó, mô tả:

> "Tôi muốn infrastructure trông như thế này."

Terraform sẽ thực hiện các thay đổi cần thiết để đạt trạng thái đó.

---

# ⭐ Core Concepts

## 1. Terraform State

### What?

Terraform State là file Terraform sử dụng để **ghi nhận các resources mà Terraform đang quản lý**.

Thông thường bạn sẽ thấy:

```text
terraform.tfstate
```

Trong video, sau khi tạo Bucket và BigQuery Dataset, state chứa thông tin về những resources đó.

### Why?

Terraform cần biết:

```text
Configuration hiện tại
        +
State hiện tại
        ↓
Terraform biết cần thay đổi gì
```

Ví dụ:

```text
Terraform configuration
        ↓
"Muốn có 1 bucket"
        │
        ▼
Terraform State
        │
        ▼
"Bucket này đã tồn tại"
```

Nhờ đó Terraform có thể xác định infrastructure hiện tại và thực hiện thay đổi phù hợp.

### Remember

> **State = thông tin Terraform dùng để theo dõi infrastructure mà nó quản lý.**

---

## 2. Terraform State Backup

Trong video có đề cập:

```text
terraform.tfstate
terraform.tfstate.backup
```

File `.backup` được mô tả như một bản backup của state trước thay đổi.

Ví dụ:

```text
terraform.tfstate
terraform.tfstate.backup
```

Video giải thích rằng backup có thể hữu ích nếu xảy ra vấn đề trong quá trình cập nhật state.

> ⚠️ Đây là cách video giải thích cơ chế backup; không nên tự ý chỉnh sửa state file nếu chưa hiểu rõ Terraform State.

---

# ⭐ 3. Terraform Resource

Resource là thành phần Terraform dùng để **mô tả một infrastructure object cần quản lý**.

Ví dụ:

```hcl
resource "google_storage_bucket" "demo_bucket" {
  ...
}
```

Ở đây:

```text
resource
    ↓
Terraform resource block

google_storage_bucket
    ↓
Resource type

demo_bucket
    ↓
Tên local của resource trong Terraform
```

Một configuration có thể chứa nhiều resources:

```text
Terraform
   │
   ├── Storage Bucket
   │
   └── BigQuery Dataset
```

---

# ⭐ 4. BigQuery Dataset

Video mở rộng configuration bằng cách tạo:

```text
BigQuery Dataset
```

Ví dụ resource:

```hcl
resource "google_bigquery_dataset" "demo_dataset" {
  dataset_id = "demo_data_set"
}
```

### What?

Dataset là container logic để tổ chức các BigQuery tables/views.

Trong video, mục tiêu đơn giản là tạo một dataset bằng Terraform.

### Important field

```hcl
dataset_id = "demo_data_set"
```

`dataset_id` là identifier của dataset.

### Location

Dataset có thể có location.

Ví dụ:

```hcl
location = "US"
```

Hoặc các location phù hợp khác.

Video nhấn mạnh rằng location nên phù hợp với nơi bạn/project đang hoạt động.

---

# ⭐ 5. `terraform fmt`

### What?

```bash
terraform fmt
```

Dùng để **format Terraform code** theo format chuẩn của Terraform.

Ví dụ:

```bash
terraform fmt
```

Sau khi chỉnh sửa `.tf` files, nên chạy command này.

### Remember

> `terraform fmt` = làm code Terraform gọn và đúng format.

---

# ⭐ 6. Variables

Khi configuration lớn hơn, hard-code mọi giá trị sẽ gây khó khăn.

Ví dụ:

```hcl
location = "US"
```

Nếu có nhiều nơi sử dụng `"US"` thì khi chuyển sang `"EU"` bạn phải sửa nhiều chỗ.

Variables giải quyết vấn đề này.

---

## `variables.tf`

Theo convention trong video, tạo:

```text
variables.tf
```

để khai báo variables.

Ví dụ:

```hcl
variable "location" {
  description = "Project location"
  default     = "US"
}
```

Sau đó trong file khác:

```hcl
location = var.location
```

Mental model:

```text
variables.tf
     │
     │ defines
     ▼
 location
     │
     │ used by
     ▼
 main.tf
```

---

# ⭐ 7. `var.<name>`

Để sử dụng variable:

```hcl
var.location
```

Ví dụ:

```hcl
resource "google_bigquery_dataset" "demo_dataset" {
  dataset_id = var.bq_dataset_name
  location   = var.location
}
```

Terraform sẽ tìm variable tương ứng:

```hcl
variable "bq_dataset_name" {
  ...
}
```

---

# ⭐ 8. Variable `default`

Ví dụ:

```hcl
variable "location" {
  description = "Project location"
  default     = "US"
}
```

`default` cung cấp giá trị mặc định cho variable.

Có thể hình dung:

```text
variable "location"
        │
        ▼
default = "US"
        │
        ▼
var.location
        │
        ▼
"US"
```

---

# ⭐ 9. Variable `description`

Ví dụ:

```hcl
variable "location" {
  description = "Project location"
}
```

`description` giúp mô tả variable dùng để làm gì.

Điều này đặc biệt hữu ích khi project có nhiều variables.

---

# 💻 Hands-on

## Goal

Tạo một Terraform configuration có:

```text
GCP Project
    │
    ├── Storage Bucket
    │
    └── BigQuery Dataset
```

và sử dụng variables để cấu hình chúng.

---

## Step 1 — `variables.tf`

Tạo:

```text
variables.tf
```

Ví dụ:

```hcl
variable "bq_dataset_name" {
  description = "My BigQuery dataset name"
  default     = "demo_data_set"
}

variable "bucket_name" {
  description = "My storage bucket name"
  default     = "my-demo-bucket"
}

variable "location" {
  description = "Project location"
  default     = "US"
}
```

---

## Step 2 — Sử dụng variables

Trong `main.tf`:

```hcl
resource "google_bigquery_dataset" "demo_dataset" {
  dataset_id = var.bq_dataset_name
  location   = var.location
}

resource "google_storage_bucket" "demo_bucket" {
  name     = var.bucket_name
  location = var.location
}
```

Điểm quan trọng:

```text
var.bq_dataset_name
        ↓
variable "bq_dataset_name"

var.bucket_name
        ↓
variable "bucket_name"

var.location
        ↓
variable "location"
```

---

## Step 3 — Format

```bash
terraform fmt
```

---

## Step 4 — Preview

```bash
terraform plan
```

Terraform sẽ cho biết resources nào sẽ được tạo/thay đổi.

Mental model:

```text
terraform plan
      ↓
Không tạo resource
      ↓
Chỉ preview changes
```

---

## Step 5 — Apply

```bash
terraform apply
```

Terraform thực hiện configuration.

Ví dụ:

```text
Plan:
2 to add

Apply:
Create bucket
Create BigQuery dataset
```

> ⚠️ Output thực tế có thể khác tùy configuration và environment.

---

## Step 6 — Verify

Kiểm tra trên GCP:

```text
Cloud Storage
    ↓
Bucket

BigQuery
    ↓
Dataset
```

Đồng thời kiểm tra Terraform state:

```text
terraform.tfstate
```

---

## Step 7 — Cleanup

Sau khi thực hành:

```bash
terraform destroy
```

Terraform sẽ xóa resources mà configuration đang quản lý.

> ⚠️ `terraform destroy` có thể xóa infrastructure thật. Chỉ chạy khi bạn chắc chắn resources đó có thể bị xóa.

---

# ⭐ Function `file()`

Video giới thiệu Terraform function:

```hcl
file(...)
```

### What?

`file()` dùng để **đọc nội dung của một file** và đưa nội dung đó vào configuration.

Ví dụ trong video:

```hcl
file("keys/my_cred.json")
```

Mental model:

```text
keys/my_cred.json
        │
        ▼
      file()
        │
        ▼
Nội dung file
```

Sau đó có thể sử dụng kết quả của function trong configuration.

---

## Ví dụ từ video

Credentials nằm ở:

```text
keys/
└── my_cred.json
```

Có thể dùng:

```hcl
credentials = file("keys/my_cred.json")
```

> ⚠️ **Security:** Service account JSON chứa thông tin nhạy cảm. Không commit file credentials vào Git.

---

# ⚠️ Common Mistakes

| Lỗi                            | Nguyên nhân                           | Cách xử lý                                |
| ------------------------------ | ------------------------------------- | ----------------------------------------- |
| `terraform fmt` chưa chạy      | Code chưa được format                 | Chạy `terraform fmt`                      |
| Thiếu required field           | Resource chưa khai báo field bắt buộc | Kiểm tra Terraform documentation/error    |
| Không có credentials           | Terraform không xác thực được với GCP | Kiểm tra authentication/credentials       |
| Dataset location không phù hợp | Chọn location không đúng nhu cầu      | Kiểm tra location configuration           |
| Xóa Dataset thất bại           | Dataset vẫn còn tables                | Xem tùy chọn `delete_contents_on_destroy` |
| `file()` không tìm thấy file   | Sai path                              | Kiểm tra đường dẫn file                   |

---

# ⚠️ BigQuery `delete_contents_on_destroy`

Video đề cập option:

```hcl
delete_contents_on_destroy = true
```

Ý nghĩa:

```text
Destroy Dataset
      │
      ├── false
      │     ↓
      │   Dataset có tables
      │     ↓
      │   Destroy có thể fail
      │
      └── true
            ↓
          Xóa tables
            ↓
          Xóa Dataset
```

Video không tạo table nên không cần option này trong demo.

---

# 🌎 Data Engineering Context

Terraform nằm ở phần **Infrastructure / Infrastructure as Code**.

Trong một Data Engineering project:

```text
              Data Engineering Platform

                     Terraform
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
         GCS         BigQuery          IAM
          │              │
          └──────┬───────┘
                 ▼
             Data Pipeline
                 │
          ┌──────┴──────┐
          ▼             ▼
       Kestra          dbt
          │             │
          └──────┬──────┘
                 ▼
              Analytics
```

Terraform không trực tiếp transform data.

Nó giúp **tạo và quản lý infrastructure mà data pipeline cần**.

---

# 🔗 Connection

Video này nối tiếp:

```text
Terraform Primer
      ↓
Terraform Basics  ← CURRENT
      ↓
Terraform Variables
      ↓
Infrastructure cho Data Engineering
```

Concept quan trọng cần mang sang bài tiếp theo:

```text
Resource
   +
Variable
   +
State
   +
Provider
   ↓
Reusable Terraform Configuration
```

---

# 🧪 Practice

## 🟢 Basic

Tạo:

```text
1 GCS Bucket
1 BigQuery Dataset
```

dùng Terraform.

Sau đó:

```bash
terraform plan
terraform apply
```

và verify trên GCP.

---

## 🟡 Intermediate

Thay vì hard-code:

```hcl
location = "US"
```

hãy sử dụng:

```hcl
variable "location" {
  default = "US"
}
```

Sau đó sử dụng:

```hcl
location = var.location
```

Thử đổi:

```text
US → EU
```

và chạy:

```bash
terraform plan
```

Quan sát Terraform dự định thay đổi gì.

---

## 🔴 Challenge

Thiết kế configuration có:

```text
variables.tf
main.tf
```

với các variables:

```text
project
location
bucket_name
dataset_name
```

Sau đó tạo:

```text
GCS Bucket
+
BigQuery Dataset
```

và không hard-code các giá trị trên trong resource blocks.

---

# 🧠 Quick Recall

1. Terraform State dùng để làm gì?

2. `terraform plan` khác `terraform apply` thế nào?

3. `terraform destroy` dùng khi nào?

4. Resource trong Terraform là gì?

5. `variables.tf` dùng để làm gì?

6. `var.location` có nghĩa là gì?

7. `default` trong variable dùng để làm gì?

8. `terraform fmt` làm gì?

9. Function `file()` dùng để làm gì?

10. Tại sao không nên hard-code credentials trong Terraform configuration?

---

# ⚡ Cheat Sheet

| Command / Concept   | Ý nghĩa                                 |
| ------------------- | --------------------------------------- |
| `terraform plan`    | Preview infrastructure changes          |
| `terraform apply`   | Apply changes                           |
| `terraform destroy` | Destroy managed resources               |
| `terraform fmt`     | Format Terraform files                  |
| `terraform.tfstate` | Terraform state                         |
| `variables.tf`      | File convention để khai báo variables   |
| `var.name`          | Truy cập variable                       |
| `default`           | Giá trị mặc định của variable           |
| `description`       | Mô tả variable                          |
| `file()`            | Đọc nội dung file                       |
| Resource            | Infrastructure object Terraform quản lý |

---

# ⏱️ 1-Minute Review

Nếu chỉ có 1 phút, hãy nhớ:

```text
Terraform
    ↓
Code mô tả infrastructure
    ↓
plan
    ↓
Preview
    ↓
apply
    ↓
Create / Change
    ↓
State
    ↓
Track resources
```

Và:

```text
variables.tf
      ↓
variable
      ↓
var.xxx
      ↓
main.tf
```

Điểm quan trọng nhất của bài:

> **Terraform giúp bạn mô tả infrastructure bằng code và quản lý infrastructure đó một cách có hệ thống. Variables giúp configuration dễ thay đổi và tái sử dụng hơn.**

---

# 🧠 Final Mental Model

```text
                    Terraform

                 Configuration
                       │
             ┌─────────┴─────────┐
             ▼                   ▼
         variables.tf          main.tf
             │                   │
             │              Resources
             │                   │
             └─────────┬─────────┘
                       ▼
                  terraform plan
                       │
                       ▼
                  terraform apply
                       │
              ┌────────┴────────┐
              ▼                 ▼
             GCS             BigQuery
              │                 │
              └────────┬────────┘
                       ▼
                terraform.tfstate
```

### Nếu chỉ nhớ 3 điều:

1. **`plan` = xem trước, `apply` = thực hiện, `destroy` = xóa.**
2. **State giúp Terraform theo dõi infrastructure mà nó quản lý.**
3. **Variables giúp tránh hard-code và làm Terraform configuration linh hoạt hơn.**
