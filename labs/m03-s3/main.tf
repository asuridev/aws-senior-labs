resource "random_id" "sufijo" {
  byte_length = 3
}

module "imagenes" {
  source         = "../../modules/bucket-seguro"
  nombre         = "${local.prefijo}-imagenes-${random_id.sufijo.hex}"
  forzar_borrado = true # solo en laboratorio
}

module "facturas" {
  source         = "../../modules/bucket-seguro"
  nombre         = "${local.prefijo}-facturas-${random_id.sufijo.hex}"
  forzar_borrado = true
  reglas_ciclo_vida = [{
    id = "archivar-facturas"
    transiciones = [
      { dias = 30, clase = "STANDARD_IA" },
      { dias = 90, clase = "GLACIER_IR" },
    ]
  }]
}

output "bucket_imagenes" {
  value = module.imagenes.nombre
}

output "bucket_facturas" {
  value = module.facturas.nombre
}
