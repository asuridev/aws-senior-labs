locals {
  consumidores = toset(["facturacion", "inventario", "notificaciones"])
}

resource "aws_sns_topic" "pedido_creado" {
  name              = "${local.prefijo}-pedido-creado"
  kms_master_key_id = "alias/aws/sns"
}

resource "aws_sqs_queue" "consumidor" {
  for_each                = local.consumidores
  name                    = "${local.prefijo}-${each.key}"
  sqs_managed_sse_enabled = true
}

# Cada cola acepta mensajes solo de este tema
data "aws_iam_policy_document" "desde_sns" {
  for_each = local.consumidores
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.consumidor[each.key].arn]
    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.pedido_creado.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "consumidor" {
  for_each  = local.consumidores
  queue_url = aws_sqs_queue.consumidor[each.key].id
  policy    = data.aws_iam_policy_document.desde_sns[each.key].json
}

resource "aws_sns_topic_subscription" "consumidor" {
  for_each             = local.consumidores
  topic_arn            = aws_sns_topic.pedido_creado.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.consumidor[each.key].arn
  raw_message_delivery = true
  # Notificaciones solo recibe pedidos de COP 500.000 o más
  filter_policy = each.key == "notificaciones" ? jsonencode({
    total = [{ numeric = [">=", 500000] }]
  }) : null
  depends_on = [aws_sqs_queue_policy.consumidor]
}

output "tema_arn" {
  value = aws_sns_topic.pedido_creado.arn
}

output "colas" {
  value = { for nombre, cola in aws_sqs_queue.consumidor : nombre => cola.url }
}
