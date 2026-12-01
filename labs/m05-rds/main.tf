variable "multi_az" {
  type    = bool
  default = false
}

variable "proteccion_borrado" {
  type    = bool
  default = false
}

# Grupo de "membresía": lo lleva quien necesite hablar con la base de datos
resource "aws_security_group" "clientes_db" {
  name        = "${local.prefijo}-clientes-db"
  description = "Asociar a quien necesite acceso a la base de datos"
  vpc_id      = data.aws_vpc.red.id
}

resource "aws_security_group" "db" {
  name        = "${local.prefijo}-db"
  description = "Base de datos de pedidos"
  vpc_id      = data.aws_vpc.red.id
}

resource "aws_vpc_security_group_ingress_rule" "db_desde_clientes" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.clientes_db.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_db_subnet_group" "this" {
  name       = "${local.prefijo}-db"
  subnet_ids = data.aws_subnets.datos.ids
}

resource "aws_db_parameter_group" "pg16" {
  name   = "${local.prefijo}-pg16"
  family = "postgres16"

  parameter {
    name  = "rds.force_ssl"
    value = "1" # rechaza conexiones sin TLS
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "500" # registra consultas de más de 500 ms
  }
}

resource "aws_db_instance" "pedidos" {
  identifier                  = "${local.prefijo}-pedidos"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  max_allocated_storage       = 50
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = "pedidos"
  username                    = "andina_admin"
  manage_master_user_password = true # la contraseña vive en Secrets Manager, nunca en el estado
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  parameter_group_name        = aws_db_parameter_group.pg16.name
  publicly_accessible         = false
  multi_az                    = var.multi_az
  backup_retention_period     = 7
  auto_minor_version_upgrade  = true
  deletion_protection         = var.proteccion_borrado
  skip_final_snapshot         = !var.proteccion_borrado
  final_snapshot_identifier   = var.proteccion_borrado ? "${local.prefijo}-pedidos-final" : null
}

output "endpoint" {
  value = aws_db_instance.pedidos.address
}

output "secreto_arn" {
  value = aws_db_instance.pedidos.master_user_secret[0].secret_arn
}

output "grupo_clientes_db" {
  description = "Asocia este grupo a una instancia para que pueda conectarse"
  value       = aws_security_group.clientes_db.id
}
