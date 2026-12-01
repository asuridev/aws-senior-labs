data "aws_dynamodb_table" "pedidos" {
  name = "${local.prefijo}-pedidos"
}

module "entrada" {
  source         = "../../modules/bucket-seguro"
  nombre         = "${local.prefijo}-entrada-${data.aws_caller_identity.actual.account_id}"
  forzar_borrado = true
}

data "archive_file" "procesar" {
  type        = "zip"
  source_file = "${path.module}/src/procesar.py"
  output_path = "${path.module}/build/procesar.zip"
}

# Creado por Terraform con retención, antes de que la función lo cree sin ella
resource "aws_cloudwatch_log_group" "procesar" {
  name              = "/aws/lambda/${local.prefijo}-procesar-pedido"
  retention_in_days = 7
}

data "aws_iam_policy_document" "confianza_lambda" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "procesar" {
  name               = "${local.prefijo}-procesar-pedido"
  assume_role_policy = data.aws_iam_policy_document.confianza_lambda.json
}

data "aws_iam_policy_document" "procesar" {
  statement {
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.procesar.arn}:*"]
  }
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${module.entrada.arn}/pedidos/*"]
  }
  statement {
    actions   = ["dynamodb:PutItem"]
    resources = [data.aws_dynamodb_table.pedidos.arn]
  }
}

resource "aws_iam_role_policy" "procesar" {
  name   = "procesar-pedido"
  role   = aws_iam_role.procesar.id
  policy = data.aws_iam_policy_document.procesar.json
}

resource "aws_lambda_function" "procesar" {
  function_name    = "${local.prefijo}-procesar-pedido"
  role             = aws_iam_role.procesar.arn
  runtime          = "python3.13"
  handler          = "procesar.main"
  architectures    = ["arm64"]
  filename         = data.archive_file.procesar.output_path
  source_code_hash = data.archive_file.procesar.output_base64sha256 # detecta cambios en el código
  memory_size      = 256
  timeout          = 10

  environment {
    variables = {
      TABLA = data.aws_dynamodb_table.pedidos.name
    }
  }

  depends_on = [aws_cloudwatch_log_group.procesar]
}

# S3 necesita permiso para invocar la función
resource "aws_lambda_permission" "s3" {
  statement_id  = "PermitirS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.procesar.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = module.entrada.arn
}

resource "aws_s3_bucket_notification" "entrada" {
  bucket = module.entrada.id
  lambda_function {
    lambda_function_arn = aws_lambda_function.procesar.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "pedidos/"
    filter_suffix       = ".json"
  }
  depends_on = [aws_lambda_permission.s3]
}

output "bucket_entrada" {
  value = module.entrada.nombre
}
