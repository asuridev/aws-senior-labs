terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.23"
    }
  }
}

data "aws_availability_zones" "disponibles" {
  state = "available"
}

data "aws_region" "actual" {}

locals {
  azs   = slice(data.aws_availability_zones.disponibles.names, 0, var.num_azs)
  capas = { publica = 0, app = 10, datos = 20 } # base del tercer octeto

  # { "app-us-east-2a" = { capa = "app", az = "us-east-2a", cidr = "10.10.10.0/24" }, ... }
  subredes = merge([
    for capa, base in local.capas : {
      for i, az in local.azs : "${capa}-${az}" => {
        capa = capa
        az   = az
        cidr = cidrsubnet(var.cidr_vpc, 8, base + i)
      }
    }
  ]...)
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_vpc
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = var.nombre
  }
}

resource "aws_subnet" "this" {
  for_each                = local.subredes
  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.capa == "publica"
  tags = {
    Name = "${var.nombre}-${each.key}"
    Capa = each.value.capa
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = var.nombre
  }
}

resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = {
    Name = "${var.nombre}-publica"
  }
}

resource "aws_route_table" "app" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = "${var.nombre}-app"
  }
}

resource "aws_route_table" "datos" {
  vpc_id = aws_vpc.this.id # sin ruta a Internet, a propósito
  tags = {
    Name = "${var.nombre}-datos"
  }
}

resource "aws_route_table_association" "this" {
  for_each  = local.subredes
  subnet_id = aws_subnet.this[each.key].id
  route_table_id = lookup({
    publica = aws_route_table.publica.id
    app     = aws_route_table.app.id
    datos   = aws_route_table.datos.id
  }, each.value.capa)
}

resource "aws_eip" "nat" {
  count  = var.crear_nat ? 1 : 0
  domain = "vpc"
  tags = {
    Name = "${var.nombre}-nat"
  }
}

resource "aws_nat_gateway" "this" {
  count         = var.crear_nat ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.this["publica-${local.azs[0]}"].id
  depends_on    = [aws_internet_gateway.this]
  tags = {
    Name = var.nombre
  }
}

resource "aws_route" "app_salida" {
  count                  = var.crear_nat ? 1 : 0
  route_table_id         = aws_route_table.app.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[0].id
}

# Endpoint gateway de S3: gratuito, saca ese tráfico del NAT
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.actual.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.app.id, aws_route_table.datos.id]
  tags = {
    Name = "${var.nombre}-s3"
  }
}
