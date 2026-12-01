# Módulo red

VPC de tres capas (`publica`, `app`, `datos`) en N zonas, con Internet Gateway, NAT opcional y endpoint gateway de S3. La capa `datos` no tiene ruta a Internet.

| Variable | Tipo | Por defecto | Descripción |
| --- | --- | --- | --- |
| `nombre` | string | — | Prefijo de nombres y etiqueta `Name` de la VPC |
| `cidr_vpc` | string | — | Rango /16 de la VPC |
| `num_azs` | number | `2` | Cantidad de zonas |
| `crear_nat` | bool | `false` | Crea un NAT Gateway (cuesta por hora) |

| Output | Descripción |
| --- | --- |
| `vpc_id` | ID de la VPC |
| `subredes` | Mapa `capa => [IDs de subred]` |

Cada subred lleva la etiqueta `Capa`, que los demás laboratorios usan para encontrarlas con data sources.
