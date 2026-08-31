terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "5.6.0"
    }
  }
}

provider "google" {
  credentials = file("${path.module}/${var.credentials_file}")
  project     = var.project_id
  region      = var.region
}

# --------------------------------------------------
# Google Cloud Storage Bucket - Auto Expire
# --------------------------------------------------

resource "google_storage_bucket" "auto_expire" {
  name          = var.auto_expire_bucket_name
  location      = var.location
  force_destroy = true

  lifecycle_rule {
    condition {
      age = 1
    }

    action {
      type = "AbortIncompleteMultipartUpload"
    }
  }
}

# --------------------------------------------------
# BigQuery Dataset
# --------------------------------------------------

resource "google_bigquery_dataset" "demo_dataset" {
  dataset_id = var.bq_dataset_name
  location   = var.location
}

# --------------------------------------------------
# Google Cloud Storage Demo Bucket
# --------------------------------------------------

resource "google_storage_bucket" "demo_bucket" {
  name     = var.bucket_name
  location = var.location
}