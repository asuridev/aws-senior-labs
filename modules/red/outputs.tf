output "vpc_id" {
  value = aws_vpc.this.id
}

output "subredes" {
  description = "IDs de subred agrupados por capa: publica, app y datos"
  value = {
    for capa in keys(local.capas) : capa => [
      for clave, s in local.subredes : aws_subnet.this[clave].id if s.capa == capa
    ]
  }
}
