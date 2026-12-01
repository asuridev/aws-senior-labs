variable "repo_github" {
  type        = string
  description = "Tu repositorio en GitHub, con el formato usuario/aws-senior-labs"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# Una política de confianza por rol: solo cambia quién puede asumirlo
data "aws_iam_policy_document" "confianza" {
  for_each = {
    publicar  = "repo:${var.repo_github}:ref:refs/heads/main"
    desplegar = "repo:${var.repo_github}:environment:dev"
  }
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "github" {
  for_each           = data.aws_iam_policy_document.confianza
  name               = "github-${each.key}"
  assume_role_policy = each.value.json
}

data "aws_ecr_repository" "catalogo" {
  name = "${var.proyecto}/catalogo"
}

# Publicar: solo subir imágenes a ESE repositorio
resource "aws_iam_role_policy" "publicar" {
  name = "publicar-catalogo"
  role = aws_iam_role.github["publicar"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
        ]
        Resource = data.aws_ecr_repository.catalogo.arn
      },
    ]
  })
}

# Desplegar: ejecuta Terraform. En una empresa se acotaría con un límite de permisos
resource "aws_iam_role_policy_attachment" "desplegar" {
  role       = aws_iam_role.github["desplegar"].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "roles" {
  value = { for nombre, rol in aws_iam_role.github : nombre => rol.arn }
}
