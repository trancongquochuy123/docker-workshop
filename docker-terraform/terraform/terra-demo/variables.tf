variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
  default     = "dtc-de-course-500609"
}

variable "credentials_file" {
  description = "Path to the Google Cloud service account credentials JSON file"
  type        = string
  default     = "key/my-cred.json"
}

variable "region" {
  description = "Default Google Cloud region"
  type        = string
  default     = "us-central1"
}

variable "location" {
  description = "Google Cloud location for resources"
  type        = string
  default     = "US"
}

variable "bq_dataset_name" {
  description = "BigQuery dataset ID"
  type        = string
  default     = "demo_dataset"
}

variable "bucket_name" {
  description = "Google Cloud Storage bucket name"
  type        = string
  default     = "dtc-de-course-500609-demo-bucket"
}

variable "auto_expire_bucket_name" {
  description = "Name of the GCS bucket with lifecycle rule"
  type        = string
  default     = "dtc-de-course-500609-bucket"
}