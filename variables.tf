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

# Nueva variable para configurar memoria de la function
variable "function_memory" {
  description = "Memoria asignada a la Cloud Function"
  type        = string
  default     = "256M"

  validation {
    condition     = contains(["128M", "256M", "512M", "1G", "2G", "4G"], var.function_memory)
    error_message = "Memory debe ser: 128M, 256M, 512M, 1G, 2G, o 4G"
  }
}

# Nueva variable para timeout
variable "function_timeout" {
  description = "Timeout de la Cloud Function en segundos"
  type        = number
  default     = 60

  validation {
    condition     = var.function_timeout >= 1 && var.function_timeout <= 540
    error_message = "Timeout debe estar entre 1 y 540 segundos"
  }
}
