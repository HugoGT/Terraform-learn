# Output: URL del bucket de la Cloud Function (donde se suben los archivos)
output "bucket_name" {
  description = "Nombre del bucket de Cloud Storage donde se suben los archivos"
  value       = google_storage_bucket.function_source.name
}

output "bucket_url" {
  description = "URL del bucket"
  value       = google_storage_bucket.function_source.url
}

# Output: Información del dataset de BigQuery
output "bigquery_dataset_id" {
  description = "ID del dataset de BigQuery"
  value       = google_bigquery_dataset.analytics.dataset_id
}

output "bigquery_dataset_location" {
  description = "Ubicación del dataset"
  value       = google_bigquery_dataset.analytics.location
}

# Output: Resumen de configuración
output "infrastructure_summary" {
  description = "Resumen de la infraestructura creada"
  value = {
    project     = var.project_id
    region      = var.region
    environment = var.environment
    bucket      = google_storage_bucket.function_source.name
    dataset     = google_bigquery_dataset.analytics.dataset_id
  }
}

# Output: URL de la Cloud Function
output "function_url" {
  description = "URL pública de la Cloud Function"
  value       = google_cloudfunctions2_function.filename_normalizer.service_config[0].uri
}

# Output: Nombre de la function
output "function_name" {
  description = "Nombre de la Cloud Function desplegada"
  value       = google_cloudfunctions2_function.filename_normalizer.name
}

# Output: Service Account usado
output "function_service_account" {
  description = "Service Account de la Cloud Function"
  value       = google_service_account.function_sa.email
}

# Output: Comando curl para probar
output "test_command" {
  description = "Comando para probar la Cloud Function"
  value       = <<-EOT
    curl -X POST ${google_cloudfunctions2_function.filename_normalizer.service_config[0].uri} \
      -H "Content-Type: application/json" \
      -d '{"filename": "Mi Archivo De PRUEBA.txt"}'
  EOT
}
