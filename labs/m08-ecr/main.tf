resource "aws_ecr_repository" "catalogo" {
  name                 = "${var.proyecto}/catalogo" # sin entorno: el mismo para dev y prod
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true # solo en laboratorio

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "catalogo" {
  repository = aws_ecr_repository.catalogo.name
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Borrar imagenes sin etiqueta despues de 1 dia"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Conservar solo las 10 imagenes mas recientes"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = { type = "expire" }
      },
    ]
  })
}

output "repositorio_url" {
  value = aws_ecr_repository.catalogo.repository_url
}
