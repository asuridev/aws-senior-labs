variable "nombre" {
  type        = string
  description = "Prefijo de nombres; también es la etiqueta Name de la VPC (otros labs la buscan por ella)"
}

variable "cidr_vpc" {
  type        = string
  description = "Rango de la VPC, siempre /16"
  validation {
    condition     = can(cidrhost(var.cidr_vpc, 0)) && endswith(var.cidr_vpc, "/16")
    error_message = "cidr_vpc debe ser un CIDR /16 válido, por ejemplo 10.10.0.0/16."
  }
}

variable "num_azs" {
  type        = number
  description = "Cantidad de zonas de disponibilidad"
  default     = 2
}

variable "crear_nat" {
  type        = bool
  description = "Crea un NAT Gateway (cuesta por hora): actívalo solo cuando un laboratorio lo pida"
  default     = false
}
