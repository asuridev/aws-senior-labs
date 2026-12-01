data "aws_iam_policy_document" "confianza_ecs" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Rol de EJECUCIÓN: lo usa ECS para descargar la imagen y escribir logs
resource "aws_iam_role" "ejecucion" {
  name               = "${local.prefijo}-catalogo-ejecucion"
  assume_role_policy = data.aws_iam_policy_document.confianza_ecs.json
}

resource "aws_iam_role_policy_attachment" "ejecucion" {
  role       = aws_iam_role.ejecucion.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Rol de TAREA: lo usa la aplicación; aquí, solo leer la tabla de pedidos del M6
resource "aws_iam_role" "tarea" {
  name               = "${local.prefijo}-catalogo-tarea"
  assume_role_policy = data.aws_iam_policy_document.confianza_ecs.json
}

data "aws_dynamodb_table" "pedidos" {
  name = "${local.prefijo}-pedidos"
}

data "aws_iam_policy_document" "tarea" {
  statement {
    actions   = ["dynamodb:GetItem", "dynamodb:Query"]
    resources = [data.aws_dynamodb_table.pedidos.arn, "${data.aws_dynamodb_table.pedidos.arn}/index/*"]
  }
}

resource "aws_iam_role_policy" "tarea" {
  name   = "leer-pedidos"
  role   = aws_iam_role.tarea.id
  policy = data.aws_iam_policy_document.tarea.json
}
