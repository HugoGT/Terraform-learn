terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

# Provider can be AWS, Azure, etc
provider "google" {
  project = var.project_id
  region  = var.region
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

  depends_on = [google_project_service.bigquery]
}

resource "google_bigquery_table" "uploaded_files" {
  dataset_id = google_bigquery_dataset.analytics.dataset_id
  table_id   = "uploaded_files"

  deletion_protection = false

  schema = jsonencode([
    {
      name        = "filename"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "Nombre del archivo normalizado"
    },
    {
      name        = "gcs_url"
      type        = "STRING"
      mode        = "REQUIRED"
      description = "URL completa del archivo en Google Cloud Storage"
    },
    {
      name                   = "created_at"
      type                   = "TIMESTAMP"
      mode                   = "REQUIRED"
      description            = "Fecha y hora de creación del registro"
      defaultValueExpression = "CURRENT_TIMESTAMP()"
    }
  ])

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }

  depends_on = [google_bigquery_dataset.analytics]
}
