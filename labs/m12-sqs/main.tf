resource "aws_sqs_queue" "cobros_dlq" {
  name                      = "${local.prefijo}-cobros-dlq"
  message_retention_seconds = 1209600 # 14 días para investigar
  sqs_managed_sse_enabled   = true
}

resource "aws_sqs_queue" "cobros" {
  name                       = "${local.prefijo}-cobros"
  visibility_timeout_seconds = 60 # 6 veces el timeout de la función
  receive_wait_time_seconds  = 20 # sondeo largo
  sqs_managed_sse_enabled    = true
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.cobros_dlq.arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue_redrive_allow_policy" "cobros_dlq" {
  queue_url = aws_sqs_queue.cobros_dlq.id
  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.cobros.arn]
  })
}

data "archive_file" "cobrar" {
  type        = "zip"
  source_file = "${path.module}/src/cobrar.py"
  output_path = "${path.module}/build/cobrar.zip"
}

resource "aws_cloudwatch_log_group" "cobrar" {
  name              = "/aws/lambda/${local.prefijo}-cobrar"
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

resource "aws_iam_role" "cobrar" {
  name               = "${local.prefijo}-cobrar"
  assume_role_policy = data.aws_iam_policy_document.confianza_lambda.json
}

# Política administrada para consumidores de SQS: leer, borrar mensajes y escribir logs
resource "aws_iam_role_policy_attachment" "sqs" {
  role       = aws_iam_role.cobrar.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaSQSQueueExecutionRole"
}

resource "aws_lambda_function" "cobrar" {
  function_name    = "${local.prefijo}-cobrar"
  role             = aws_iam_role.cobrar.arn
  runtime          = "python3.13"
  handler          = "cobrar.main"
  architectures    = ["arm64"]
  filename         = data.archive_file.cobrar.output_path
  source_code_hash = data.archive_file.cobrar.output_base64sha256
  timeout          = 10
  depends_on       = [aws_cloudwatch_log_group.cobrar]
}

resource "aws_lambda_event_source_mapping" "cobros" {
  event_source_arn                   = aws_sqs_queue.cobros.arn
  function_name                      = aws_lambda_function.cobrar.arn
  batch_size                         = 10
  maximum_batching_window_in_seconds = 5
  function_response_types            = ["ReportBatchItemFailures"]
  scaling_config {
    maximum_concurrency = 5 # protege la pasarela de pagos
  }
  depends_on = [aws_iam_role_policy_attachment.sqs]
}

output "cola_url" {
  value = aws_sqs_queue.cobros.url
}

output "dlq_url" {
  value = aws_sqs_queue.cobros_dlq.url
}

output "dlq_arn" {
  value = aws_sqs_queue.cobros_dlq.arn
}
