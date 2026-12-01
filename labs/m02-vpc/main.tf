variable "crear_nat" {
  type        = bool
  description = "Activa el NAT Gateway (cuesta por hora). Lo piden el M9 y algunos retos"
  default     = false
}

module "red" {
  source    = "../../modules/red"
  nombre    = local.prefijo # la VPC se llamará andina-dev; otros labs la buscan por ese nombre
  cidr_vpc  = "10.10.0.0/16"
  num_azs   = 2
  crear_nat = var.crear_nat
}

output "vpc_id" {
  value = module.red.vpc_id
}

output "subredes" {
  value = module.red.subredes
}
