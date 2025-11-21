# Bucket para el código fuente de la Cloud Function
resource "google_storage_bucket" "function_source" {
  name          = "${var.project_id}-function-source"
  location      = var.region
  force_destroy = true

  # Depende de que la API esté habilitada
  depends_on = [google_project_service.cloudfunctions]

  labels = {
    purpose     = "cloud-function-source"
    environment = var.environment
    managed_by  = "terraform"
  }
}

# Archivo ZIP con el código de la function
data "archive_file" "function_source" {
  type        = "zip"
  output_path = "${path.module}/function-source.zip"
  source_dir  = "${path.module}/function-code"
}

# Subir el ZIP al bucket
resource "google_storage_bucket_object" "function_source" {
  name   = "function-source-${data.archive_file.function_source.output_md5}.zip"
  bucket = google_storage_bucket.function_source.name
  source = data.archive_file.function_source.output_path
}

# Service Account para la Cloud Function
resource "google_service_account" "function_sa" {
  account_id   = "cf-filename-normalizer"
  display_name = "Cloud Function - Filename Normalizer"
  project      = var.project_id
}

# La Cloud Function Gen 2
resource "google_cloudfunctions2_function" "filename_normalizer" {
  name        = "filename-normalizer-${var.environment}"
  location    = var.region
  description = "Normaliza nombres de archivos: minúsculas y espacios a guiones bajos"
  project     = var.project_id

  # Configuración de compilación
  build_config {
    runtime     = "python311"
    entry_point = "normalize_filename"

    source {
      storage_source {
        bucket = google_storage_bucket.function_source.name
        object = google_storage_bucket_object.function_source.name
      }
    }
  }

  # Configuración del servicio
  service_config {
    max_instance_count = 20
    min_instance_count = 0
    available_memory   = "256M"
    timeout_seconds    = 60

    environment_variables = {
      ENVIRONMENT     = var.environment
      GCS_BUCKET_NAME = google_storage_bucket.function_source.name
      BQ_DATASET_ID   = google_bigquery_dataset.analytics.dataset_id
      BQ_TABLE_ID     = google_bigquery_table.uploaded_files.table_id
    }
    service_account_email = google_service_account.function_sa.email
  }

  # Depende de las APIs habilitadas
  depends_on = [
    google_project_service.cloudfunctions,
    google_project_service.cloudbuild,
    google_project_service.cloudrun,
    google_project_service.artifactregistry
  ]
}

# Hacer la function pública (accesible sin autenticación)
resource "google_cloud_run_service_iam_member" "invoker" {
  project  = google_cloudfunctions2_function.filename_normalizer.project
  location = google_cloudfunctions2_function.filename_normalizer.location
  service  = google_cloudfunctions2_function.filename_normalizer.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Permisos para que la Cloud Function pueda escribir en el bucket
resource "google_storage_bucket_iam_member" "function_storage_admin" {
  bucket = google_storage_bucket.function_source.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.function_sa.email}"
}

# Permisos para que la Cloud Function pueda escribir en BigQuery
resource "google_project_iam_member" "function_bigquery_data_editor" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${google_service_account.function_sa.email}"
}

resource "google_project_iam_member" "function_bigquery_user" {
  project = var.project_id
  role    = "roles/bigquery.user"
  member  = "serviceAccount:${google_service_account.function_sa.email}"
}
