terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "5.6.0"
    }
  }
}

provider "google" {
    credentials = file("${path.module}/key/my-cred.json")
  project = "dtc-de-course-500609"
  region  = "us-central1"
}

resource "google_storage_bucket" "auto-expire" {
  name          = "dtc-de-course-500609-bucket"
  location      = "US"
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