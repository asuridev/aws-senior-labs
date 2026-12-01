# La política de la llave siempre permite a la cuenta (:root).
# Sin esta declaración, podrías perder el acceso a la llave para siempre.
data "aws_iam_policy_document" "llave" {
  statement {
    sid       = "AdministracionDeLaCuenta"
    actions   = ["kms:*"]
    resources = ["*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.actual.account_id}:root"]
    }
  }
}

resource "aws_kms_key" "datos" {
  description             = "Andina - datos sensibles de aplicaciones"
  enable_key_rotation     = true
  deletion_window_in_days = 7
  policy                  = data.aws_iam_policy_document.llave.json
}

resource "aws_kms_alias" "datos" {
  name          = "alias/${local.prefijo}-datos"
  target_key_id = aws_kms_key.datos.key_id
}

# Se genera en cada ejecución y nunca se guarda en el estado
ephemeral "random_password" "api_pagos" {
  length  = 40
  special = false
}

resource "aws_secretsmanager_secret" "api_pagos" {
  name                    = "${local.prefijo}/pagos/api-key"
  kms_key_id              = aws_kms_key.datos.arn
  recovery_window_in_days = 0 # solo en laboratorio: permite borrar y recrear de inmediato
}

resource "aws_secretsmanager_secret_version" "api_pagos" {
  secret_id                = aws_secretsmanager_secret.api_pagos.id
  secret_string_wo         = ephemeral.random_password.api_pagos.result # solo escritura
  secret_string_wo_version = 1                                          # súbelo para rotar el valor
}

resource "aws_ssm_parameter" "url_pasarela" {
  name  = "/${var.proyecto}/${var.entorno}/pagos/url"
  type  = "String"
  value = "https://sandbox.pasarela.example"
}

output "secreto_arn" {
  value = aws_secretsmanager_secret.api_pagos.arn
}

output "llave_arn" {
  value = aws_kms_key.datos.arn
}
