data "aws_dynamodb_table" "pedidos" {
  name = "${local.prefijo}-pedidos"
}

data "archive_file" "api" {
  type        = "zip"
  source_file = "${path.module}/src/api.py"
  output_path = "${path.module}/build/api.zip"
}

resource "aws_cloudwatch_log_group" "lambda_api" {
  name              = "/aws/lambda/${local.prefijo}-api-pedidos"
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

resource "aws_iam_role" "api" {
  name               = "${local.prefijo}-api-pedidos"
  assume_role_policy = data.aws_iam_policy_document.confianza_lambda.json
}

data "aws_iam_policy_document" "api" {
  statement {
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.lambda_api.arn}:*"]
  }
  statement {
    actions   = ["dynamodb:Query", "dynamodb:PutItem"]
    resources = [data.aws_dynamodb_table.pedidos.arn]
  }
}

resource "aws_iam_role_policy" "api" {
  name   = "api-pedidos"
  role   = aws_iam_role.api.id
  policy = data.aws_iam_policy_document.api.json
}

resource "aws_lambda_function" "api" {
  function_name    = "${local.prefijo}-api-pedidos"
  role             = aws_iam_role.api.arn
  runtime          = "python3.13"
  handler          = "api.main"
  architectures    = ["arm64"]
  filename         = data.archive_file.api.output_path
  source_code_hash = data.archive_file.api.output_base64sha256
  memory_size      = 256
  timeout          = 10

  environment {
    variables = {
      TABLA = data.aws_dynamodb_table.pedidos.name
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda_api]
}
