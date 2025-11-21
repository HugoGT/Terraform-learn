terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_storage_bucket" "data_bucket" {
  name          = "${var.project_id}-${var.environment}-data"
  location      = var.region
  force_destroy = var.force_destroy

  versioning {
    enabled = var.enable_versioning
  }

  labels = {
    environment = var.environment
    managed_by  = "terraform"
    team        = var.team
  }
}

resource "google_bigquery_dataset" "analytics" {
  dataset_id    = "${var.environment}_analytics"
  friendly_name = "Analytics Dataset - ${var.environment}"
  description   = "Dataset para análisis de datos"
  location      = var.region

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}
