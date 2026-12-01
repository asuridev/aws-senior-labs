# Encuentra la red del M2 y sus subredes de datos (sin ruta a Internet)

data "aws_vpc" "red" {
  tags = {
    Name = local.prefijo
  }
}

data "aws_subnets" "datos" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.red.id]
  }
  tags = {
    Capa = "datos"
  }
}
