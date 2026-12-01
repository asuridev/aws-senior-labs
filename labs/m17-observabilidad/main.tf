variable "correo_alertas" {
  type        = string
  description = "Correo que recibirá las alarmas (debes confirmar la suscripción)"
}

resource "aws_sns_topic" "alertas" {
  name = "${local.prefijo}-alertas"
}

resource "aws_sns_topic_subscription" "correo" {
  topic_arn = aws_sns_topic.alertas.arn
  protocol  = "email"
  endpoint  = var.correo_alertas
}

# Todos los valores tienen el mismo tipo para poder recorrer el mapa con for_each
locals {
  alarmas = {
    dlq-cobros = {
      descripcion = "Hay cobros fallidos en la DLQ. Revisa los logs de andina-dev-cobrar y reprocesa con start-message-move-task."
      namespace   = "AWS/SQS"
      metrica     = "ApproximateNumberOfMessagesVisible"
      dim_nombre  = "QueueName"
      dim_valor   = "${local.prefijo}-cobros-dlq"
      estadistica = "Maximum"
      umbral      = 0
    }
    cola-cobros-atrasada = {
      descripcion = "El mensaje mas antiguo lleva mas de 10 minutos sin procesarse. Revisa si el consumidor esta fallando o limitado."
      namespace   = "AWS/SQS"
      metrica     = "ApproximateAgeOfOldestMessage"
      dim_nombre  = "QueueName"
      dim_valor   = "${local.prefijo}-cobros"
      estadistica = "Maximum"
      umbral      = 600
    }
    errores-cobrar = {
      descripcion = "La funcion de cobro tiene errores de ejecucion. Revisa sus logs."
      namespace   = "AWS/Lambda"
      metrica     = "Errors"
      dim_nombre  = "FunctionName"
      dim_valor   = "${local.prefijo}-cobrar"
      estadistica = "Sum"
      umbral      = 5
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each            = local.alarmas
  alarm_name          = "${local.prefijo}-${each.key}"
  alarm_description   = each.value.descripcion
  namespace           = each.value.namespace
  metric_name         = each.value.metrica
  dimensions          = { (each.value.dim_nombre) = each.value.dim_valor }
  statistic           = each.value.estadistica
  period              = 300
  evaluation_periods  = 1
  threshold           = each.value.umbral
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alertas.arn]
  ok_actions          = [aws_sns_topic.alertas.arn]
}

# Convierte cada línea de log con un campo "error" en una métrica de negocio.
# Requiere que el grupo de logs del M12 exista.
resource "aws_cloudwatch_log_metric_filter" "errores_cobro" {
  name           = "errores-de-cobro"
  log_group_name = "/aws/lambda/${local.prefijo}-cobrar"
  pattern        = "{ $.error = \"*\" }"
  metric_transformation {
    name      = "ErroresDeCobro"
    namespace = "Andina/Pagos"
    value     = "1"
  }
}

resource "aws_cloudwatch_dashboard" "cobros" {
  dashboard_name = "${local.prefijo}-cobros"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Mensajes en las colas de cobro"
          region = data.aws_region.actual.region
          stat   = "Maximum"
          period = 300
          metrics = [
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", "${local.prefijo}-cobros"],
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", "${local.prefijo}-cobros-dlq"],
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "Errores de cobro (desde los logs)"
          region  = data.aws_region.actual.region
          stat    = "Sum"
          period  = 300
          metrics = [["Andina/Pagos", "ErroresDeCobro"]]
        }
      },
    ]
  })
}
