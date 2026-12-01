# M2. VPC de tres capas

**Objetivo:** desplegar la red de dev (subredes pública, de aplicación y de datos en dos zonas) con el módulo `modules/red`.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m02-vpc
terraform init -backend-config=../../backend.hcl
terraform apply
```

Para los laboratorios que necesitan salida a Internet desde subredes privadas (M9 y algunos retos):

```bash
terraform apply -var="crear_nat=true"    # encender el NAT
terraform apply                          # apagarlo al terminar
```

## Verificar

- El output `subredes` muestra dos subredes por capa.
- En la consola de VPC, *Resource map*: la tabla de rutas `andina-dev-datos` no tiene ruta a `0.0.0.0/0`.

## Limpiar

**Déjala aplicada sin NAT**: es gratuita y la usan M4, M5 y M9. Al terminar la guía, `terraform destroy`.

Costo: gratis sin NAT; alrededor de USD 0,045 por hora con NAT.
