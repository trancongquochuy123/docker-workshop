# Terraform Fundamentals

> Introduction to Terraform, Infrastructure as Code (IaC), Providers, Workflow, and Essential Commands.

---

## 📚 Table of Contents

* [Terraform Concept](#terraform-concept)
* [Why Use Terraform](#why-use-terraform)
* [What Terraform Is Not](#what-terraform-is-not)
* [What Is / Isn't Covered in These Videos](#what-is--isnt-covered-in-these-videos)
* [How Terraform Works](#how-terraform-works)
* [Providers](#providers)
* [Key Commands](#key-commands)
* [Terraform Workflow](#terraform-workflow)
* [Quick Summary](#quick-summary)
* [Important Notes](#important-notes)

---

# 1. Terraform Concept

⏱️ **00:00 – Terraform Concept**

## What is Terraform?

**Terraform** is an **Infrastructure as Code (IaC)** tool developed by **HashiCorp**.

Terraform allows us to define infrastructure using **human-readable configuration files** instead of manually creating resources through a cloud provider's web interface.

According to HashiCorp, Terraform allows you to:

* Define cloud and on-premises resources.
* Describe infrastructure using configuration files.
* Version infrastructure using Git.
* Reuse infrastructure configurations.
* Share configurations with other developers.
* Provision and manage infrastructure through a consistent workflow.

### Infrastructure as Code

Instead of manually creating infrastructure:

```text
AWS Console
    ↓
Create VPC
    ↓
Create EC2
    ↓
Create Storage
    ↓
Configure Network
```

Terraform allows us to describe the infrastructure using code:

```text
Terraform Configuration
        ↓
terraform plan
        ↓
terraform apply
        ↓
Infrastructure
```

The core idea is:

> **Infrastructure can be managed in the same way as source code.**

---

# 2. Why Use Terraform

⏱️ **01:44 – Why Use Terraform**

There are several important reasons to use Terraform.

## 2.1 Simplicity

Infrastructure is defined in configuration files.

For example, instead of remembering every resource manually, we can keep the configuration in files such as:

```text
main.tf
variables.tf
outputs.tf
```

These files allow us to clearly see:

* What resources will be created.
* Resource parameters.
* Storage types.
* Disk sizes.
* Network configuration.
* Other infrastructure settings.

Everything is defined in one place.

---

## 2.2 Easier Collaboration

Terraform configuration files can be stored in Git repositories such as GitHub.

A team can:

```text
Developer A
     ↓
Modify Terraform
     ↓
Git Commit
     ↓
Pull Request
     ↓
Code Review
     ↓
Developer B
     ↓
Approve
     ↓
terraform apply
```

This makes infrastructure changes easier to:

* Review
* Track
* Share
* Collaborate on
* Roll back

Terraform therefore fits naturally into modern **DevOps** and **Git-based workflows**.

---

## 2.3 Reproducibility

Terraform allows us to recreate the same infrastructure consistently.

For example:

```text
Development Environment
        ↓
Terraform Configuration
        ↓
Production Environment
```

We can use the same Terraform configuration while changing parameters for different environments.

Example:

```text
Development
- Small VM
- Small storage
- Low-cost resources

Production
- Larger VM
- Larger storage
- Production resources
```

Another developer can also receive the Terraform configuration and recreate the infrastructure.

This makes infrastructure much more reproducible.

---

## 2.4 Easily Remove Resources

One of the most useful features of Terraform is the ability to remove infrastructure using:

```bash
terraform destroy
```

This is especially useful when working with cloud providers because unused resources may continue to generate costs.

Instead of manually remembering every resource that was created:

```text
VPC
EC2
Security Group
Storage
Network
...
```

Terraform can destroy the infrastructure managed by the configuration.

---

# 3. What Terraform Is Not

⏱️ **03:46 – What Terraform is Not**

Understanding what Terraform **does not do** is important.

## 3.1 Terraform Is Not a Software Deployment Tool

Terraform is primarily designed to manage **infrastructure**, not application code.

Terraform can create:

```text
VM
Network
Database
Storage
Kubernetes Cluster
```

But it is not primarily intended to:

```text
Deploy application updates
Update source code
Manage application releases
```

Other tools are generally used for software deployment and application lifecycle management.

---

## 3.2 Terraform Does Not Modify Immutable Resources In-Place

Some infrastructure resources cannot simply be modified.

For example, suppose a VM has:

```text
Machine Type = Small
```

and you want:

```text
Machine Type = Large
```

Depending on the provider/resource, this may require:

```text
Destroy old resource
        ↓
Create new resource
```

The same concept can apply to certain storage resources.

For example, changing the location of a storage bucket may require:

```text
Old Bucket
    ↓
Copy data
    ↓
Create new Bucket
    ↓
Move data
    ↓
Destroy old Bucket
```

Therefore, Terraform does not magically change every infrastructure property in-place.

---

## 3.3 Terraform Does Not Manage Resources Outside Its Configuration

Terraform manages resources that are defined and tracked within its Terraform configuration/state.

For example:

```text
Terraform
    ├── EC2
    ├── VPC
    └── S3
```

If you manually create another resource outside the Terraform workflow, Terraform will not automatically treat every aspect of that resource as part of the configuration you intended to manage.

The recommended approach is to define the infrastructure you want Terraform to manage in Terraform configuration files.

---

# 4. What Is / Isn't Covered in These Videos

⏱️ **05:39 – What is / isn't covered in these videos**

These videos are **not intended to be a complete Terraform course**.

There are many comprehensive Terraform courses available that cover:

* Advanced Terraform concepts.
* Complex infrastructure.
* Large-scale configurations.
* Advanced modules.
* Production architectures.
* More advanced cloud provider features.

Instead, this section provides a **basic introduction to Terraform**.

## What You Will Learn

The goal is to learn enough Terraform to:

* Understand the core Terraform concept.
* Understand Infrastructure as Code.
* Create basic infrastructure.
* Work with Terraform providers.
* Understand the Terraform workflow.
* Run essential Terraform commands.
* Create resources needed for projects.

The objective is essentially:

> Learn enough Terraform to start provisioning infrastructure safely and understand what Terraform is doing.

---

## ⚠️ Cost Warning

Terraform itself may be free to use, but the **cloud infrastructure created by Terraform may cost money**.

For example:

```text
Terraform
   ↓
Create Cloud Resources
   ↓
Cloud Provider
   ↓
Potential Charges
```

Always check what resources will be created before running:

```bash
terraform apply
```

A good habit is:

```bash
terraform plan
```

before:

```bash
terraform apply
```

---

# 5. How Terraform Works

⏱️ **07:05 – How Terraform Works**

Terraform typically runs from your local machine or development environment.

For example:

```text
┌──────────────────────┐
│   Local Machine      │
│                      │
│      Terraform       │
│          │           │
└──────────┼───────────┘
           │
           ▼
      Terraform Provider
           │
           ▼
┌──────────────────────┐
│    Cloud Platform    │
│                      │
│ AWS / GCP / Azure    │
│ VMware / Kubernetes  │
│ etc.                 │
└──────────────────────┘
```

The general process is:

```text
Terraform Configuration
          ↓
Terraform
          ↓
Provider
          ↓
Cloud / Infrastructure Platform
          ↓
Resources
```

---

## Authentication

Terraform needs authorization to communicate with the target infrastructure platform.

Depending on the provider, authentication may use:

* Service accounts
* Access tokens
* Credentials
* Environment variables
* Cloud authentication mechanisms

For example:

```text
Terraform
    ↓
Provider
    ↓
Authentication
    ↓
AWS / GCP / Azure
```

Authentication allows Terraform to perform operations on your infrastructure.

---

# 6. Providers

⏱️ **08:15 – Providers**

A **Terraform Provider** is the component that allows Terraform to communicate with an external platform or service.

In simple terms:

> **Provider = bridge between Terraform and an external service.**

For example:

```text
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

## Examples of Providers

Terraform supports many providers, including:

* AWS
* Microsoft Azure
* Google Cloud Platform (GCP)
* Kubernetes
* VMware vSphere
* Alibaba Cloud
* Oracle Cloud Infrastructure
* Active Directory

There are many more providers available.

---

## Provider Responsibilities

A provider contains the code necessary for Terraform to communicate with a specific platform.

For example:

```text
Terraform
    ↓
AWS Provider
    ↓
AWS API
    ↓
EC2 / S3 / VPC / RDS
```

Without the appropriate provider, Terraform would not know how to communicate with that platform.

---

# 7. Key Commands

⏱️ **09:10 – Key Commands**

There are several Terraform commands that are essential to know.

---

## 7.1 `terraform init`

Initializes a Terraform working directory.

```bash
terraform init
```

Terraform downloads and initializes the required providers and prepares the working directory.

Typical workflow:

```text
Terraform Configuration
        ↓
terraform init
        ↓
Download Providers
        ↓
Ready to use Terraform
```

Use it when starting a Terraform project or when dependencies/configuration change.

---

## 7.2 `terraform plan`

Shows what Terraform intends to change.

```bash
terraform plan
```

It allows you to preview infrastructure changes before applying them.

For example:

```text
Terraform Plan

+ Create VM
+ Create Network
+ Create Storage
```

The `+` generally indicates a resource that Terraform plans to create.

This command is extremely useful for avoiding unexpected changes and costs.

---

## 7.3 `terraform apply`

Applies the Terraform configuration.

```bash
terraform apply
```

It tells Terraform to create or modify infrastructure according to the configuration.

Typical workflow:

```text
.tf files
   ↓
terraform plan
   ↓
Review changes
   ↓
terraform apply
   ↓
Infrastructure created/updated
```

---

## 7.4 `terraform destroy`

Destroys infrastructure managed by the Terraform configuration.

```bash
terraform destroy
```

Example:

```text
Terraform Resources
        ↓
terraform destroy
        ↓
Resources Removed
```

This is especially useful when testing temporary infrastructure and wanting to prevent unnecessary cloud charges.

⚠️ **Always review what will be destroyed before confirming.**

---

# 8. Terraform Workflow

The basic Terraform workflow can be summarized as:

```text
        Write Configuration
                │
                ▼
        ┌─────────────────┐
        │     .tf files   │
        └────────┬────────┘
                 │
                 ▼
        terraform init
                 │
                 ▼
        Download Providers
                 │
                 ▼
        terraform plan
                 │
                 ▼
        Review Changes
                 │
                 ▼
        terraform apply
                 │
                 ▼
        Infrastructure
                 │
                 ▼
        terraform destroy
                 │
                 ▼
        Infrastructure Removed
```

The four most important commands are:

| Command             | Purpose                                   |
| ------------------- | ----------------------------------------- |
| `terraform init`    | Initialize project and download providers |
| `terraform plan`    | Preview infrastructure changes            |
| `terraform apply`   | Create/update infrastructure              |
| `terraform destroy` | Remove managed infrastructure             |

---

# 9. Quick Summary

## Terraform in One Sentence

> **Terraform is an Infrastructure as Code tool that allows you to define, provision, and manage infrastructure using configuration files.**

## Key Concepts

```text
Terraform
   │
   ├── Infrastructure as Code
   │
   ├── Configuration Files
   │
   ├── Providers
   │
   ├── Cloud / On-Prem Infrastructure
   │
   ├── Reproducibility
   │
   └── Infrastructure Lifecycle
```

## Remember

| Concept       | Meaning                          |
| ------------- | -------------------------------- |
| **Terraform** | IaC tool                         |
| **IaC**       | Manage infrastructure using code |
| **Provider**  | Connects Terraform to a platform |
| **`.tf`**     | Terraform configuration file     |
| **init**      | Initialize project/providers     |
| **plan**      | Preview changes                  |
| **apply**     | Apply changes                    |
| **destroy**   | Remove managed infrastructure    |

---

# 10. Important Notes

### 1. Always run `terraform plan`

Before applying infrastructure changes:

```bash
terraform plan
```

Review what Terraform is going to create, modify, or destroy.

### 2. Be careful with cloud resources

Terraform makes infrastructure creation easy, but cloud resources can incur costs.

```text
Easy to create
      ↓
Easy to forget
      ↓
Unexpected cloud bill
```

### 3. Use Git

Terraform files can be version-controlled:

```bash
git add .
git commit -m "Add Terraform infrastructure"
git push
```

This allows infrastructure changes to be reviewed and tracked.

### 4. Understand what Terraform manages

Terraform should be used intentionally to manage the infrastructure defined by your configuration and state.

---

# 🎯 Final Takeaway

Terraform brings the principles of software development to infrastructure.

Instead of manually configuring infrastructure:

```text
Click → Configure → Click → Configure → Remember
```

you can describe the desired infrastructure as code:

```text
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

The most important concepts from this lesson are:

1. **Terraform = Infrastructure as Code**
2. **Terraform manages infrastructure, not application code**
3. **Providers connect Terraform to platforms such as AWS, GCP, and Azure**
4. **`terraform init` initializes the project**
5. **`terraform plan` previews changes**
6. **`terraform apply` creates/updates infrastructure**
7. **`terraform destroy` removes managed infrastructure**
8. **Always review infrastructure changes because cloud resources can cost money**
