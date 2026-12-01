variable "proteccion_borrado" {
  type    = bool
  default = false
}

resource "aws_dynamodb_table" "pedidos" {
  name         = "${local.prefijo}-pedidos"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "PK"
  range_key    = "SK"

  # Solo se declaran los atributos que forman claves o índices
  attribute {
    name = "PK"
    type = "S"
  }
  attribute {
    name = "SK"
    type = "S"
  }
  attribute {
    name = "estado"
    type = "S"
  }
  attribute {
    name = "fecha"
    type = "S"
  }

  # Patrón: pedidos en un estado, ordenados por fecha
  global_secondary_index {
    name            = "por-estado"
    hash_key        = "estado"
    range_key       = "fecha"
    projection_type = "ALL"
  }

  ttl {
    attribute_name = "expira_en"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  stream_enabled              = true
  stream_view_type            = "NEW_AND_OLD_IMAGES"
  deletion_protection_enabled = var.proteccion_borrado

  tags = {
    Backup = "diario" # la selecciona el plan de respaldos del M18
  }
}

output "tabla" {
  value = aws_dynamodb_table.pedidos.name
}
