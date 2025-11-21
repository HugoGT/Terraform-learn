# Variable REQUERIDA: ID del proyecto
variable "project_id" {
  description = "terra-project-478917"
  type        = string
  # No tiene default = es obligatorio proporcionarlo
}

# Variable con valor por defecto
variable "region" {
  description = "Región de GCP donde crear los recursos"
  type        = string
  default     = "us-central1"
}

# Variable para ambiente (dev, staging, prod)
variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "dev"

  # VALIDACIÓN: solo acepta ciertos valores
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment debe ser: dev, staging o prod"
  }
}

# Variable booleana para configuración
variable "enable_versioning" {
  description = "¿Habilitar versionado en el bucket?"
  type        = bool
  default     = true
}

# Variable para destrucción del bucket
variable "force_destroy" {
  description = "Permite borrar bucket con archivos (solo dev/staging)"
  type        = bool
  default     = false
}

# Variable para equipo
variable "team" {
  description = "Nombre del equipo responsable"
  type        = string
  default     = "data-engineering"
}
