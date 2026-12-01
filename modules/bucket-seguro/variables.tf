variable "nombre" {
  type        = string
  description = "Nombre del bucket (único en el mundo)"
}

variable "forzar_borrado" {
  type        = bool
  description = "Permite destruir el bucket con objetos dentro. Úsalo solo en laboratorios"
  default     = false
}

variable "kms_key_arn" {
  type        = string
  description = "ARN de una llave KMS propia; null = cifrado SSE-S3"
  default     = null
}

variable "politicas_adicionales" {
  type        = list(string)
  description = "Documentos JSON que se suman a la política del bucket"
  default     = []
}

variable "reglas_ciclo_vida" {
  type = list(object({
    id           = string
    prefijo      = optional(string, "")
    transiciones = optional(list(object({ dias = number, clase = string })), [])
    expirar_dias = optional(number)
  }))
  description = "Reglas de ciclo de vida: transiciones entre clases y expiración"
  default     = []
}
