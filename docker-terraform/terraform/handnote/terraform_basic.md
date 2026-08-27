

```
# Terraform -- Hand Note

> Terraform là công cụ **Infrastructure as Code (IaC)** của HashiCorp.
>
> Mục tiêu của Terraform: **dùng code để định nghĩa, tạo, thay đổi và xóa infrastructure** một cách có kiểm soát và có thể lặp lại.

---

# 1. Terraform Concept

## 1.1. Terraform là gì?

**Terraform** là một công cụ **Infrastructure as Code (IaC)** cho phép chúng ta định nghĩa infrastructure bằng các file cấu hình.

Thay vì vào giao diện AWS/GCP/Azure và click từng bước để tạo:

- Virtual Machine
- Storage Bucket
- Database
- Network
- Kubernetes Cluster
- Load Balancer

Ta có thể viết code:

```hcl
resource "google_storage_bucket" "demo_bucket" {
  name     = "my-demo-bucket"
  location = "US"
}
```

Sau đó Terraform sẽ đọc code và tạo resource tương ứng.

### Trực quan

```
Cách truyền thống:

Developer
    │
    ▼
GCP Console
    │
    ├── Click Create Bucket
    ├── Chọn Location
    ├── Chọn Storage Class
    └── Click Create
```

Với Terraform:

```
Developer
    │
    ▼
main.tf
    │
    ▼
Terraform
    │
    ▼
GCP
    │
    ▼
Storage Bucket
```

* * * * *

2\. Infrastructure as Code (IaC)
================================

2.1. IaC là gì?
---------------

**Infrastructure as Code** nghĩa là:

> Quản lý infrastructure bằng code thay vì cấu hình thủ công bằng giao diện.

Ví dụ:

Thay vì nhớ:

```
Project: my-project
Region: US
Bucket: my-bucket
Storage Class: STANDARD
```

Ta lưu tất cả vào code:

```
resource "google_storage_bucket" "demo_bucket" {
  name     = "my-bucket"
  location = "US"
}
```

Code này có thể:

-   Lưu trên GitHub
-   Review
-   Version Control
-   Chia sẻ cho người khác
-   Tái sử dụng
-   Deploy lại

### Ý tưởng quan trọng

```
Infrastructure
      +
     Code
      ↓
 Infrastructure as Code
```

Terraform biến infrastructure thành thứ có thể **đọc, review, version và reproduce giống source code**.

* * * * *

3\. Vì sao sử dụng Terraform?
=============================

3.1. Simplicity -- Đơn giản hóa quản lý infrastructure
-----------------------------------------------------

Infrastructure được mô tả trong file.

Ví dụ:

```
resource "google_storage_bucket" "demo_bucket" {
  name          = "my-bucket"
  location      = "US"
  force_destroy = true
}
```

Chỉ cần nhìn file, chúng ta có thể biết resource:

-   Tên gì
-   Nằm ở đâu
-   Cấu hình như thế nào

Không cần nhớ từng thao tác đã click trên Cloud Console.

* * * * *

3.2. Collaboration -- Làm việc nhóm
----------------------------------

Terraform configuration là code nên có thể đưa lên GitHub.

Ví dụ:

```
Developer A
     │
     ▼
  main.tf
     │
     ▼
   GitHub
     │
 ┌───┴────┐
 ▼        ▼
Dev B    Dev C
```

Team có thể:

-   Review code
-   Comment
-   Pull Request
-   Merge
-   Theo dõi lịch sử thay đổi

Ví dụ:

```
git add .
git commit -m "Add GCP storage bucket"
git push
```

* * * * *

3.3. Reproducibility -- Có thể tạo lại infrastructure
----------------------------------------------------

Giả sử ta đã tạo môi trường Development:

```
Development
├── VM
├── Storage
├── Database
└── Network
```

Sau đó muốn tạo môi trường Production tương tự.

Nếu infrastructure được viết bằng Terraform:

```
Terraform code
      │
 ┌────┴────┐
 ▼         ▼
 DEV      PROD
```

Ta có thể reuse configuration và thay đổi những parameter cần thiết.

* * * * *

3.4. Dễ dàng xóa resource
-------------------------

Đây là một trong những điểm rất hữu ích của Terraform.

Nếu đã tạo:

```
Terraform
    │
    ├── VM
    ├── Bucket
    ├── Database
    └── Network
```

Sau khi test xong:

```
terraform destroy
```

Terraform sẽ xác định các resource mà nó quản lý và xóa chúng.

Điều này đặc biệt hữu ích khi dùng Cloud vì resource có thể phát sinh chi phí.

* * * * *

4\. Terraform KHÔNG phải là gì?
===============================

4.1. Terraform không phải công cụ deploy application code
---------------------------------------------------------

Terraform chủ yếu quản lý **infrastructure**.

Ví dụ:

```
Terraform
    │
    ├── VM
    ├── Network
    ├── Database
    └── Storage
```

Terraform không phải công cụ chính để:

```
Deploy source code
Install application
Run CI/CD pipeline
Update application version
```

Các công cụ khác thường được sử dụng cho những việc này.

* * * * *

4.2. Terraform không thay đổi được mọi resource trực tiếp
---------------------------------------------------------

Một số resource có thuộc tính **immutable**.

Ví dụ:

```
VM loại A
    │
    │ muốn đổi sang
    ▼
VM loại B
```

Nếu platform không cho phép thay đổi trực tiếp loại VM, Terraform có thể cần:

```
Destroy VM A
       ↓
Create VM B
```

Vì vậy cần hiểu Terraform không phải lúc nào cũng "modify in-place".

* * * * *

4.3. Terraform không quản lý resource nằm ngoài Terraform
---------------------------------------------------------

Ví dụ Terraform chỉ định nghĩa:

```
main.tf

Bucket A
```

Nhưng bạn vào GCP Console và tạo:

```
Bucket B
```

Terraform không tự động quản lý Bucket B chỉ vì Bucket B tồn tại trong GCP.

Muốn Terraform quản lý resource đó, cần đưa resource vào Terraform configuration/state theo cách phù hợp.

### Nguyên tắc

```
Terraform Configuration
        │
        ▼
Resources Terraform quản lý
```

Không phải:

```
Tất cả resources tồn tại trên Cloud
```

* * * * *

5\. Phạm vi của bài học
=======================

Phần này chỉ là **introduction**, không phải khóa học Terraform đầy đủ.

Mục tiêu:

-   Hiểu Terraform là gì
-   Hiểu IaC
-   Hiểu Provider
-   Hiểu Credentials
-   Tạo resource đơn giản
-   Biết Terraform workflow
-   Biết `plan`
-   Biết `apply`
-   Biết `destroy`

Sau khi hiểu các phần này, có thể học tiếp:

-   Variables
-   Outputs
-   Modules
-   State management
-   Remote State
-   Workspaces
-   Dependencies
-   Terraform Cloud
-   CI/CD

* * * * *

6\. Terraform hoạt động như thế nào?
====================================

Terraform chạy trên máy local hoặc môi trường như GitHub Codespaces.

Ví dụ:

```
                    ┌──────────────┐
                    │    GitHub    │
                    │  main.tf     │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │   Terraform  │
                    │     CLI      │
                    └──────┬───────┘
                           │
                    Provider
                           │
                           ▼
                    ┌──────────────┐
                    │     GCP      │
                    └──────┬───────┘
                           │
                           ▼
                    Storage Bucket
```

Terraform CLI đọc configuration.

Provider giúp Terraform giao tiếp với cloud platform.

Credentials giúp Terraform xác thực quyền truy cập.

* * * * *

7\. Provider
============

7.1. Provider là gì?
--------------------

**Provider** là thành phần cho phép Terraform giao tiếp với một platform/API cụ thể.

Ví dụ:

```
Terraform
    │
    ├── AWS Provider ──────► AWS
    │
    ├── Google Provider ───► GCP
    │
    ├── Azure Provider ────► Azure
    │
    └── Kubernetes Provider ► Kubernetes
```

Một số provider phổ biến:

-   AWS
-   Google Cloud
-   Azure
-   Kubernetes
-   VMware vSphere
-   Alibaba Cloud
-   Oracle Cloud

* * * * *

7.2. Ví dụ Google Provider
--------------------------

Trong `main.tf`:

```
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "YOUR_PROJECT_ID"
  region  = "us-central1"
}
```

Terraform biết:

```
google
   ↓
Google Cloud Provider
   ↓
GCP API
```

* * * * *

8\. Credentials
===============

8.1. Credentials là gì?
-----------------------

Provider cho Terraform biết **cách giao tiếp với GCP**.

Nhưng Terraform vẫn cần biết:

> "Tôi là ai và tôi có quyền gì?"

Đó là nhiệm vụ của **credentials**.

Trực quan:

```
Provider
   │
   │ "Tôi biết đường đến GCP"
   ▼
GCP

Credentials
   │
   │ "Tôi có quyền truy cập"
   ▼
GCP
```

Có thể hình dung:

```
Provider   = Cánh cửa
Credential = Chìa khóa
```

* * * * *

9\. Service Account trên GCP
============================

9.1. Service Account là gì?
---------------------------

**Service Account** là một identity dành cho application/service thay vì người dùng thông thường.

User account:

```
Người
  │
  ▼
Google Account
  │
  ▼
GCP
```

Service account:

```
Application / Terraform
          │
          ▼
   Service Account
          │
          ▼
         GCP
```

Service account thường được dùng để software tự động thực hiện các task.

* * * * *

9.2. Permissions / Roles
------------------------

Service Account cần được cấp quyền.

Ví dụ:

```
Terraform Service Account
        │
        ├── Storage Admin
        ├── BigQuery Admin
        └── Compute Admin
```

Trong môi trường production, nên cấp **quyền tối thiểu cần thiết**.

Đây gọi là:

> Principle of Least Privilege

Nghĩa là:

```
Chỉ cấp đúng quyền cần dùng
```

Không nên cấp quyền quá rộng nếu không cần thiết.

* * * * *

10\. Managing Service Account Keys
==================================

Service Account có thể sử dụng JSON key để xác thực.

Ví dụ:

```
keys/
└── credentials.json
```

Terraform có thể sử dụng file này để authenticate với GCP.

⚠️ CỰC KỲ QUAN TRỌNG
--------------------

File credentials chứa thông tin nhạy cảm.

KHÔNG được:

```
git add credentials.json
git commit
git push
```

Không đưa credentials lên:

-   GitHub public repository
-   Chat
-   Email không an toàn
-   Website
-   Source code

* * * * *

11\. `.gitignore`
=================

Để tránh commit credentials:

Tạo:

```
.gitignore
```

Ví dụ:

```
*.json
.terraform/
*.tfstate
*.tfstate.*
```

Tuy nhiên cần cẩn thận với:

```
*.json
```

vì nó sẽ ignore **tất cả JSON files**.

Trong project thật, nên ignore đúng file chứa secret thay vì ignore quá rộng.

Ví dụ:

```
keys/
credentials.json
```

* * * * *

12\. Terraform Files
====================

Terraform configuration thường sử dụng file:

```
*.tf
```

Ví dụ:

```
terra-demo/
├── main.tf
├── variables.tf
├── outputs.tf
└── .gitignore
```

* * * * *

13\. `main.tf`
==============

`main.tf` thường chứa Terraform configuration chính.

Ví dụ:

```
resource "google_storage_bucket" "demo_bucket" {
  name     = "my-demo-bucket"
  location = "US"
}
```

Có hai tên quan trọng:

```
google_storage_bucket
        │
        └── Resource type

demo_bucket
        │
        └── Local resource name
```

Cú pháp:

```
resource "RESOURCE_TYPE" "LOCAL_NAME" {
  ...
}
```

* * * * *

14\. Resource
=============

14.1. Resource là gì?
---------------------

**Resource** là infrastructure object mà Terraform quản lý.

Ví dụ:

```
resource
├── VM
├── Bucket
├── Database
├── Network
└── Load Balancer
```

Ví dụ:

```
resource "google_storage_bucket" "demo_bucket" {
  name     = "my-demo-bucket"
  location = "US"
}
```

Ở đây:

```
google_storage_bucket
        ↓
Loại resource

demo_bucket
        ↓
Tên local Terraform dùng để tham chiếu
```

* * * * *

15\. Global Unique Name
=======================

Một số resource yêu cầu tên **globally unique**.

Ví dụ GCS bucket:

```
name = "my-demo-bucket"
```

Tên bucket không chỉ unique trong project.

Nó có thể phải unique trên toàn hệ thống Google Cloud Storage.

Vì vậy:

```
demo-bucket
```

có thể đã được người khác sử dụng.

Có thể dùng tên có tính unique hơn:

```
my-project-123456-terra-bucket
```

* * * * *

16\. Terraform Workflow
=======================

Workflow cơ bản:

```
Write Code
    ↓
terraform fmt
    ↓
terraform init
    ↓
terraform validate
    ↓
terraform plan
    ↓
terraform apply
    ↓
Infrastructure
    ↓
terraform destroy
```

Đây là workflow rất quan trọng cần nhớ.

* * * * *

17\. `terraform fmt`
====================

Định nghĩa
----------

```
terraform fmt
```

`fmt` = **format**.

Dùng để tự động format Terraform code theo chuẩn.

Ví dụ trước:

```
resource "google_storage_bucket" "demo" {
name="bucket"
location =   "US"
force_destroy=true
}
```

Sau:

```
resource "google_storage_bucket" "demo" {
  name          = "bucket"
  location      = "US"
  force_destroy = true
}
```

### Quan trọng

`terraform fmt`:

-   Chỉ format code
-   Không tạo resource
-   Không xóa resource
-   Không gọi GCP để deploy infrastructure

Có thể chạy an toàn.

* * * * *

18\. `terraform init`
=====================

Định nghĩa
----------

```
terraform init
```

Dùng để **khởi tạo Terraform project**.

Terraform sẽ tải các provider cần thiết.

Ví dụ:

```
main.tf
   │
   ▼
terraform init
   │
   ▼
Download Google Provider
   │
   ▼
.terraform/
```

Sau khi chạy thường xuất hiện:

```
.terraform/
.terraform.lock.hcl
```

* * * * *

19\. `.terraform/`
==================

Thư mục:

```
.terraform/
```

chứa các thành phần Terraform cần để làm việc với provider.

Ví dụ:

```
.terraform/
└── providers/
    └── registry.terraform.io/
```

Thông thường **không cần chỉnh sửa thủ công**.

* * * * *

20\. `.terraform.lock.hcl`
==========================

File:

```
.terraform.lock.hcl
```

giúp Terraform ghi nhận version/checksum của provider.

Mục đích:

> Giúp đảm bảo team sử dụng provider phù hợp và nhất quán.

Thông thường file này **nên được commit vào Git**.

* * * * *

21\. `terraform validate`
=========================

```
terraform validate
```

Dùng để kiểm tra Terraform configuration có hợp lệ hay không.

Ví dụ:

```
main.tf
   │
   ▼
terraform validate
   │
   ├── OK
   │
   └── Error
```

Nó giúp phát hiện lỗi configuration/syntax trước khi plan/apply.

* * * * *

22\. `terraform plan`
=====================

Định nghĩa
----------

```
terraform plan
```

Dùng để xem trước Terraform sẽ thay đổi gì.

Ví dụ:

```
main.tf
   │
   ▼
terraform plan
   │
   ▼
Terraform tính toán
   │
   ▼
+ Create bucket
```

Điểm quan trọng:

> `terraform plan` KHÔNG thực sự tạo resource.

Nó chỉ cho chúng ta xem:

```
Terraform dự định làm gì?
```

### Vì sao rất quan trọng?

Trước khi chạy:

```
terraform apply
```

nên chạy:

```
terraform plan
```

để kiểm tra.

* * * * *

23\. Ký hiệu trong Terraform Plan
=================================

Trong output của `terraform plan`:

```
+ create
```

nghĩa là:

```
Terraform sẽ tạo resource
```

Các thay đổi khác có thể được biểu diễn bằng những ký hiệu như:

```
~ update
- destroy
-/+ replace
```

Cần đọc plan trước khi apply.

* * * * *

24\. `terraform apply`
======================

Định nghĩa
----------

```
terraform apply
```

Dùng để **thực hiện những thay đổi mà Terraform configuration yêu cầu**.

Workflow:

```
main.tf
   │
   ▼
terraform plan
   │
   ▼
Review
   │
   ▼
terraform apply
   │
   ▼
GCP
   │
   ▼
Resource được tạo
```

Ví dụ:

```
main.tf
   │
   ▼
Google Storage Bucket
   │
   ▼
terraform apply
   │
   ▼
Bucket được tạo trên GCP
```

⚠️ Khác với `terraform plan`, `apply` thực sự thay đổi infrastructure.

* * * * *

25\. Terraform State
====================

Một phần rất quan trọng của Terraform là **State**.

File mặc định:

```
terraform.tfstate
```

Terraform dùng state để biết:

```
Terraform đang quản lý resource nào?
Resource hiện tại có trạng thái gì?
```

Ví dụ:

```
terraform.tfstate

Terraform
   │
   ├── Bucket A
   ├── VM B
   └── Database C
```

Terraform sử dụng state để so sánh:

```
Configuration
      VS
Current State
```

Sau đó quyết định cần:

```
Create
Update
Destroy
```

* * * * *

26\. Vì sao State quan trọng?
=============================

Ví dụ:

```
main.tf
   │
   │ muốn có Bucket A
   ▼
Terraform State
   │
   │ Bucket A đã tồn tại
   ▼
GCP
   │
   └── Bucket A
```

Nếu configuration thay đổi:

```
location = "US"
```

thành:

```
location = "EU"
```

Terraform sẽ dùng state + configuration để xác định cần thay đổi gì.

* * * * *

27\. Không commit State một cách tùy tiện
=========================================

`terraform.tfstate` có thể chứa thông tin nhạy cảm tùy resource/configuration.

Với project cá nhân/demo:

```
*.tfstate
*.tfstate.*
```

Trong project/team thực tế, thường nên tìm hiểu **remote state** thay vì quản lý state local thủ công.

* * * * *

28\. `terraform destroy`
========================

Định nghĩa
----------

```
terraform destroy
```

Dùng để xóa các infrastructure resources mà Terraform đang quản lý.

Ví dụ:

```
Terraform
   │
   ├── Bucket
   ├── VM
   └── Database
        │
        ▼
terraform destroy
        │
        ▼
Resources bị xóa
```

Terraform sẽ hỏi xác nhận trước khi thực hiện.

```
Do you really want to destroy all resources?
yes/no
```

Nhập:

```
yes
```

để xác nhận.

* * * * *

29\. `terraform destroy` rất quan trọng
=======================================

Cloud resources có thể phát sinh chi phí.

Ví dụ:

```
Bạn tạo VM
      ↓
VM đang chạy
      ↓
Cloud tính phí
```

Sau khi test:

```
terraform destroy
```

Có thể giúp dọn các resources Terraform đã tạo.

### Nhưng phải cẩn thận!

Không chạy:

```
terraform destroy
```

nếu chưa chắc resource nào sẽ bị xóa.

Luôn đọc output trước khi nhập:

```
yes
```

* * * * *

30\. GCP Storage Bucket Example
===============================

Ví dụ resource:

```
resource "google_storage_bucket" "demo_bucket" {
  name          = "my-demo-bucket"
  location      = "US"
  force_destroy = true
}
```

Giải thích:

### `resource`

Cho Terraform biết:

> Tôi muốn Terraform quản lý một resource.

### `google_storage_bucket`

Loại resource:

> Google Cloud Storage Bucket.

### `demo_bucket`

Tên local Terraform dùng để tham chiếu resource.

### `name`

Tên bucket thực tế trên GCP.

### `location`

Region/location của bucket.

### `force_destroy`

Cho phép bucket được destroy cùng với các object bên trong tùy cấu hình.

⚠️ Cẩn thận khi dùng `force_destroy = true` vì có thể dẫn đến mất dữ liệu khi destroy.

* * * * *

31\. Lifecycle Rule
===================

Terraform/GCP có thể cấu hình lifecycle rules cho bucket.

Ví dụ ý tưởng:

```
Object
  │
  ├── Age = 1 day
  │
  ▼
Cleanup
```

Lifecycle rule có thể được sử dụng để tự động xử lý object dựa trên điều kiện.

Ví dụ:

```
Object tồn tại > 30 ngày
        ↓
Delete
```

Hoặc xử lý incomplete multipart upload.

Mục tiêu:

-   Giảm dữ liệu rác
-   Giảm chi phí
-   Tự động cleanup

* * * * *

32\. Terraform vs Cloud Console
===============================

Cloud Console
-------------

```
Login
  ↓
Click
  ↓
Choose
  ↓
Create
  ↓
Repeat
```

Khó hơn khi:

-   Tạo nhiều môi trường
-   Làm việc nhóm
-   Audit thay đổi
-   Recreate infrastructure

Terraform
---------

```
Code
 ↓
Review
 ↓
Plan
 ↓
Apply
 ↓
Infrastructure
```

Dễ:

-   Version control
-   Review
-   Reproduce
-   Automate

* * * * *

33\. Terraform và GitHub
========================

Terraform configuration có thể lưu trên GitHub:

```
GitHub Repository
│
├── main.tf
├── variables.tf
├── outputs.tf
├── .gitignore
└── README.md
```

Team có thể:

```
Developer
    ↓
Git commit
    ↓
Pull Request
    ↓
Code Review
    ↓
Merge
    ↓
Terraform
```

* * * * *

34\. ⚠️ Security -- Những thứ KHÔNG được commit
==============================================

Đặc biệt chú ý:

```
Service Account JSON
Private Key
API Token
Password
SSH Private Key
Credentials
```

Ví dụ nguy hiểm:

```
git add .
git commit -m "add credentials"
git push
```

Nếu credentials bị push lên public GitHub:

```
Attacker
   │
   ▼
Credentials
   │
   ▼
GCP
   │
   ├── Create VM
   ├── Upload data
   ├── Consume resources
   └── Generate huge bill
```

Vì vậy:

> **Secret không được đưa vào Git repository.**

Nếu secret đã bị lộ, chỉ xóa file khỏi repository là chưa đủ. Cần **revoke/rotate credential**.

* * * * *

35\. GitHub Codespaces
======================

Terraform có thể chạy trực tiếp trong GitHub Codespaces.

Ví dụ terminal:

```
@user ➜ /workspaces/docker-workshop $
```

Kiểm tra Terraform:

```
terraform version
```

Nếu:

```
terraform: command not found
```

nghĩa là Terraform CLI chưa được cài hoặc chưa nằm trong PATH.

* * * * *

36\. Một số lệnh Linux hữu ích
==============================

Xem thư mục hiện tại
--------------------

```
pwd
```

Ví dụ:

```
/workspaces/docker-workshop/docker-terraform/terraform/terra-demo
```

* * * * *

Xem file
--------

```
ls -la
```

* * * * *

Di chuyển vào thư mục
---------------------

```
cd terraform
```

* * * * *

Đi vào thư mục con
------------------

```
cd docker-terraform/terraform/terra-demo
```

* * * * *

Quay lại thư mục cha
--------------------

```
cd ..
```

* * * * *

Về home directory
-----------------

```
cd ~
```

* * * * *

37\. Làm gọn Path trên Terminal
===============================

Nếu terminal hiện:

```
@user ➜ /workspaces/docker-workshop/docker-terraform/terraform/terra-demo (main) $
```

Có thể cấu hình Bash prompt để chỉ hiển thị thư mục hiện tại.

Ví dụ:

```
export PS1='\W $ '
```

Kết quả:

```
terra-demo $
```

Nếu muốn username:

```
export PS1='\u ➜ \W $ '
```

Kết quả:

```
username ➜ terra-demo $
```

* * * * *

38\. Terraform Command Cheat Sheet
==================================

| Command | Ý nghĩa | Thay đổi Cloud? |
| --- | --- | --- |
| `terraform fmt` | Format code | ❌ |
| `terraform init` | Khởi tạo project + tải provider | ❌ |
| `terraform validate` | Kiểm tra configuration | ❌ |
| `terraform plan` | Xem trước thay đổi | ❌ |
| `terraform apply` | Thực hiện thay đổi | ✅ |
| `terraform destroy` | Xóa resources | ✅ |
| `terraform version` | Xem version Terraform | ❌ |

* * * * *

39\. Workflow cần nhớ
=====================

```
                ┌─────────────┐
                │   main.tf   │
                └──────┬──────┘
                       │
                       ▼
              terraform fmt
                       │
                       ▼
              terraform init
                       │
                       ▼
            terraform validate
                       │
                       ▼
              terraform plan
                       │
                  Review
                       │
                       ▼
             terraform apply
                       │
                       ▼
               ☁️ GCP Resource
                       │
                       │
                 Test / Use
                       │
                       ▼
             terraform destroy
```

### Nhớ 3 câu:

```
fmt    → Làm đẹp code
plan   → Xem trước
apply  → Thực hiện
destroy → Xóa
```

* * * * *

40\. Mental Model -- Cách hiểu Terraform
=======================================

Hãy tưởng tượng Terraform giống như một người quản lý infrastructure.

```
                Terraform
                    │
          ┌─────────┴─────────┐
          │                   │
     Configuration          State
       (main.tf)          (tfstate)
          │                   │
          └─────────┬─────────┘
                    │
                    ▼
                  Plan
                    │
                    ▼
                 Apply
                    │
                    ▼
                   GCP
```

Terraform liên tục cố gắng đưa infrastructure thực tế về đúng trạng thái mà configuration yêu cầu.

Ví dụ:

```
Bạn muốn:

Bucket = US
Storage Class = STANDARD
```

Terraform kiểm tra:

```
Configuration
      VS
Actual Infrastructure
```

Nếu khác nhau:

```
Difference
    ↓
Terraform Plan
    ↓
Apply
```

* * * * *

41\. Ví dụ hoàn chỉnh
=====================

Bước 1 -- Tạo project
--------------------

```
mkdir terra-demo
cd terra-demo
```

* * * * *

Bước 2 -- Tạo `main.tf`
----------------------

```
terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  project = "YOUR_PROJECT_ID"
  region  = "us-central1"
}

resource "google_storage_bucket" "demo_bucket" {
  name          = "YOUR_UNIQUE_BUCKET_NAME"
  location      = "US"
  force_destroy = true
}
```

* * * * *

Bước 3 -- Format
---------------

```
terraform fmt
```

* * * * *

Bước 4 -- Initialize
-------------------

```
terraform init
```

* * * * *

Bước 5 -- Validate
-----------------

```
terraform validate
```

Nếu thành công:

```
Success! The configuration is valid.
```

* * * * *

Bước 6 -- Plan
-------------

```
terraform plan
```

Kiểm tra xem Terraform chuẩn bị:

```
+ create
```

resource nào.

* * * * *

Bước 7 -- Apply
--------------

```
terraform apply
```

Sau khi kiểm tra plan:

```
yes
```

Terraform sẽ tạo resource trên GCP.

* * * * *

Bước 8 -- Kiểm tra GCP
---------------------

Vào:

```
Google Cloud Console
        ↓
Cloud Storage
        ↓
Buckets
```

Bucket đã được tạo.

* * * * *

Bước 9 -- Destroy
----------------

Khi không cần nữa:

```
terraform destroy
```

Kiểm tra resource bị destroy rồi nhập:

```
yes
```

* * * * *

42\. Những lỗi tư duy thường gặp
================================

❌ Nhầm Terraform với Docker
---------------------------

Docker:

```
Container
Image
Application runtime
```

Terraform:

```
Infrastructure
Cloud resources
Network
VM
Database
Storage
```

Hai công cụ có thể được sử dụng cùng nhau nhưng phục vụ mục đích khác nhau.

* * * * *

❌ Nghĩ `terraform plan` sẽ tạo resource
---------------------------------------

Sai.

```
terraform plan
```

chỉ:

```
Preview
```

Còn:

```
terraform apply
```

mới thực hiện thay đổi.

* * * * *

❌ Nghĩ `terraform fmt` deploy code
----------------------------------

Sai.

```
terraform fmt
```

chỉ format configuration.

* * * * *

❌ Commit service account key
----------------------------

Rất nguy hiểm.

Không commit:

```
credentials.json
```

* * * * *

❌ Apply mà không đọc plan
-------------------------

Không nên.

Luôn:

```
plan
 ↓
Review
 ↓
apply
```

* * * * *

43\. Tóm tắt kiến thức
======================

Terraform
---------

> Tool để quản lý infrastructure bằng code.

IaC
---

> Infrastructure được định nghĩa và quản lý bằng code.

Provider
--------

> Thành phần giúp Terraform giao tiếp với platform/API.

Service Account
---------------

> Identity dành cho application/service trên GCP.

Credentials
-----------

> Thông tin dùng để xác thực và chứng minh quyền truy cập.

Resource
--------

> Infrastructure object được Terraform quản lý.

State
-----

> Thông tin Terraform sử dụng để theo dõi infrastructure đang quản lý.

`terraform fmt`
---------------

> Format code.

`terraform init`
----------------

> Initialize project và tải provider.

`terraform validate`
--------------------

> Kiểm tra configuration.

`terraform plan`
----------------

> Preview thay đổi.

`terraform apply`
-----------------

> Thực hiện thay đổi.

`terraform destroy`
-------------------

> Xóa infrastructure Terraform quản lý.

* * * * *

44\. Câu hỏi tự kiểm tra
========================

### 1\. Terraform là gì?

Terraform là công cụ Infrastructure as Code dùng để định nghĩa và quản lý infrastructure bằng code.

### 2\. IaC là gì?

Là phương pháp quản lý infrastructure bằng code thay vì cấu hình thủ công.

### 3\. Provider dùng để làm gì?

Cho phép Terraform giao tiếp với platform/API như GCP, AWS, Azure hoặc Kubernetes.

### 4\. Credentials dùng để làm gì?

Xác thực Terraform và cung cấp quyền truy cập vào platform.

### 5\. `terraform plan` có tạo resource không?

Không. Nó chỉ preview thay đổi.

### 6\. Command nào thực sự tạo resource?

```
terraform apply
```

### 7\. Command nào xóa resource?

```
terraform destroy
```

### 8\. `terraform fmt` làm gì?

Format Terraform configuration theo chuẩn.

### 9\. Vì sao không được commit Service Account JSON?

Vì file có thể chứa credentials cho phép truy cập vào cloud resources.

### 10\. Terraform State dùng để làm gì?

Theo dõi các resource Terraform đang quản lý và trạng thái của chúng.

* * * * *

45\. One-page Cheat Sheet
=========================

```
Terraform
│
├── IaC
│   └── Infrastructure as Code
│
├── Provider
│   └── Terraform ↔ GCP/AWS/Azure/...
│
├── Credentials
│   └── Authentication / Authorization
│
├── Resource
│   └── VM / Bucket / DB / Network
│
├── State
│   └── Terraform theo dõi resources
│
└── Workflow
    │
    ├── terraform fmt
    │      └── Format
    │
    ├── terraform init
    │      └── Initialize + Provider
    │
    ├── terraform validate
    │      └── Check configuration
    │
    ├── terraform plan
    │      └── Preview
    │
    ├── terraform apply
    │      └── Create / Update
    │
    └── terraform destroy
           └── Delete

⚠️ SECURITY

❌ Không commit credentials
❌ Không commit private keys
❌ Không commit API tokens
❌ Không apply khi chưa đọc plan

✅ Dùng .gitignore
✅ Principle of Least Privilege
✅ Review terraform plan trước apply
```

46\. Key Takeaway
=================

Nếu chỉ nhớ **một workflow**, hãy nhớ:

```
terraform fmt
terraform init
terraform validate
terraform plan
terraform apply
```

Khi hoàn thành và không cần resources nữa:

```
terraform destroy
```

Và nguyên tắc quan trọng nhất:

> **Terraform = Infrastructure as Code.**
>
> **Write → Plan → Apply → Manage → Destroy**
>
> Luôn kiểm tra `plan` trước khi `apply` và tuyệt đối bảo vệ credentials.