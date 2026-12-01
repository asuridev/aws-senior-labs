# Encuentra la red del M2 por sus etiquetas, sin depender de su archivo de estado

data "aws_vpc" "red" {
  tags = {
    Name = local.prefijo
  }
}

data "aws_subnets" "publicas" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.red.id]
  }
  tags = {
    Capa = "publica"
  }
}

data "aws_subnets" "app" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.red.id]
  }
  tags = {
    Capa = "app"
  }
}
