# M10. Lambda disparada por S3

**Objetivo:** procesar automáticamente cada pedido JSON que llegue a un bucket y guardarlo en DynamoDB.

**Requisitos:** M6 aplicado.

## Ejecutar

```bash
cd labs/m10-lambda
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
aws s3 cp datos/mayorista-001.json s3://$(terraform output -raw bucket_entrada)/pedidos/
aws logs tail /aws/lambda/andina-dev-procesar-pedido --since 5m
```

Esperado: el log muestra `pedido guardado` con `M1`. Consulta la tabla por `CLIENTE#900` (como en el M6) y verás el pedido con estado `RECIBIDO`.

## Limpiar

```bash
terraform destroy
```

Costo: gratis dentro de la capa gratuita de Lambda.
