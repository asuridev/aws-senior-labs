data "aws_dynamodb_table" "pedidos" {
  name = "${local.prefijo}-pedidos"
}

locals {
  # "S.$": el $ final indica que el valor se calcula a partir de la entrada
  clave_pedido = {
    PK = { "S.$" = "States.Format('CLIENTE#{}', $.detail.cliente_id)" }
    SK = { "S.$" = "States.Format('PEDIDO#{}#{}', $.detail.fecha, $.detail.pedido_id)" }
  }

  # Los tres pasos de actualización son iguales salvo el estado
  marcar = {
    for estado in ["PROCESANDO", "PAGADO", "RECHAZADO"] : estado => {
      Type     = "Task"
      Resource = "arn:aws:states:::dynamodb:updateItem"
      Parameters = {
        TableName                 = data.aws_dynamodb_table.pedidos.name
        Key                       = local.clave_pedido
        UpdateExpression          = "SET estado = :e"
        ExpressionAttributeValues = { ":e" = { S = estado } }
      }
      Retry      = [{ ErrorEquals = ["States.ALL"], IntervalSeconds = 1, MaxAttempts = 3, BackoffRate = 2 }]
      ResultPath = null
    }
  }

  definicion = {
    Comment = "Flujo de un pedido nuevo"
    StartAt = "MarcarProcesando"
    States = {
      MarcarProcesando = merge(local.marcar["PROCESANDO"], { Next = "ValidarTotal" })
      ValidarTotal = {
        Type    = "Choice"
        Choices = [{ Variable = "$.detail.total", NumericGreaterThan = 0, Next = "MarcarPagado" }]
        Default = "MarcarRechazado"
      }
      MarcarPagado    = merge(local.marcar["PAGADO"], { End = true })
      MarcarRechazado = merge(local.marcar["RECHAZADO"], { End = true })
    }
  }
}

data "aws_iam_policy_document" "confianza_flujo" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["states.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "flujo" {
  name               = "${local.prefijo}-flujo-pedido"
  assume_role_policy = data.aws_iam_policy_document.confianza_flujo.json
}

resource "aws_iam_role_policy" "flujo" {
  name = "actualizar-pedidos"
  role = aws_iam_role.flujo.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "dynamodb:UpdateItem"
      Resource = data.aws_dynamodb_table.pedidos.arn
    }]
  })
}

resource "aws_sfn_state_machine" "pedido" {
  name       = "${local.prefijo}-flujo-pedido"
  role_arn   = aws_iam_role.flujo.arn
  definition = jsonencode(local.definicion)
}

output "maquina_de_estados" {
  value = aws_sfn_state_machine.pedido.arn
}
