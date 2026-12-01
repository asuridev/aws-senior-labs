provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Proyecto  = var.proyecto
      Entorno   = var.entorno
      Modulo    = local.modulo
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "actual" {}
data "aws_region" "actual" {}
