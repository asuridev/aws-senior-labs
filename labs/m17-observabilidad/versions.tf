terraform {
  required_version = ">= 1.15.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.23"
    }
  }

  # Configuración parcial: bucket, región y bloqueo vienen de ../../backend.hcl
  # Inicializa con: terraform init -backend-config=../../backend.hcl
  backend "s3" {
    key = "labs/m17-observabilidad/terraform.tfstate"
  }
}
