terraform {
  required_version = ">= 1.15.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.23"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7" # incluye el recurso efímero random_password
    }
  }

  backend "s3" {
    key = "labs/m07-secretos/terraform.tfstate"
  }
}
