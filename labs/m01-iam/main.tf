resource "aws_s3_bucket" "imagenes" {
  bucket        = "${local.prefijo}-m01-imagenes-${data.aws_caller_identity.actual.account_id}"
  force_destroy = true
}

# Quién puede asumir el rol: el servicio EC2
data "aws_iam_policy_document" "confianza_ec2" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "${local.prefijo}-app-tienda"
  assume_role_policy = data.aws_iam_policy_document.confianza_ec2.json
}

# Qué puede hacer el rol: listar el bucket y leer sus objetos
data "aws_iam_policy_document" "leer_imagenes" {
  statement {
    sid       = "ListarBucket"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.imagenes.arn] # el bucket
  }
  statement {
    sid       = "LeerObjetos"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.imagenes.arn}/*"] # los objetos
  }
}

resource "aws_iam_role_policy" "leer_imagenes" {
  name   = "leer-imagenes"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.leer_imagenes.json
}

# El "envoltorio" que permite asociar el rol a una instancia EC2
resource "aws_iam_instance_profile" "app" {
  name = "${local.prefijo}-app-tienda"
  role = aws_iam_role.app.name
}

output "rol_arn" {
  value = aws_iam_role.app.arn
}

output "bucket_arn" {
  value = aws_s3_bucket.imagenes.arn
}
