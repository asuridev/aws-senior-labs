resource "aws_backup_vault" "this" {
  name          = "${local.prefijo}-respaldos"
  force_destroy = true # solo en laboratorio: permite borrar el almacén con puntos de recuperación
}

resource "aws_backup_plan" "diario" {
  name = "${local.prefijo}-diario"
  rule {
    rule_name         = "diario-7-dias"
    target_vault_name = aws_backup_vault.this.name
    schedule          = "cron(0 8 * * ? *)" # 8:00 UTC = 3:00 en Colombia
    lifecycle {
      delete_after = 7
    }
  }
}

data "aws_iam_policy_document" "confianza_backup" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup" {
  name               = "${local.prefijo}-backup"
  assume_role_policy = data.aws_iam_policy_document.confianza_backup.json
}

resource "aws_iam_role_policy_attachment" "backup" {
  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup",
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores",
  ])
  role       = aws_iam_role.backup.name
  policy_arn = each.value
}

# Todo recurso con la etiqueta Backup = diario queda protegido (la tabla del M6 la tiene)
resource "aws_backup_selection" "por_etiqueta" {
  name         = "etiqueta-backup-diario"
  plan_id      = aws_backup_plan.diario.id
  iam_role_arn = aws_iam_role.backup.arn
  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "diario"
  }
}

output "rol_backup" {
  value = aws_iam_role.backup.arn
}
