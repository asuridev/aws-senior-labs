resource "aws_cloudwatch_event_bus" "comercio" {
  name = "${local.prefijo}-comercio"
}

resource "aws_cloudwatch_event_archive" "comercio" {
  name             = "${local.prefijo}-comercio"
  event_source_arn = aws_cloudwatch_event_bus.comercio.arn
  retention_days   = 7
}

resource "aws_cloudwatch_event_rule" "pedido_creado" {
  name           = "pedido-creado"
  event_bus_name = aws_cloudwatch_event_bus.comercio.name
  event_pattern = jsonencode({
    source        = ["andina.pedidos"]
    "detail-type" = ["PedidoCreado"]
  })
}

data "aws_iam_policy_document" "confianza_eventos" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eventos" {
  name               = "${local.prefijo}-eventos-a-flujo"
  assume_role_policy = data.aws_iam_policy_document.confianza_eventos.json
}

resource "aws_iam_role_policy" "eventos" {
  name = "iniciar-flujo"
  role = aws_iam_role.eventos.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "states:StartExecution"
      Resource = aws_sfn_state_machine.pedido.arn
    }]
  })
}

resource "aws_cloudwatch_event_target" "flujo" {
  rule           = aws_cloudwatch_event_rule.pedido_creado.name
  event_bus_name = aws_cloudwatch_event_bus.comercio.name
  arn            = aws_sfn_state_machine.pedido.arn
  role_arn       = aws_iam_role.eventos.arn
}
