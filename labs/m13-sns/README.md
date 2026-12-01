# M13. SNS: fan-out hacia colas

**Objetivo:** publicar el evento "pedido creado" y entregarlo a tres colas; la de notificaciones, con filtro por total.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m13-sns
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
TEMA=$(terraform output -raw tema_arn)
aws sns publish --topic-arn $TEMA --message '{"pedido_id":"D1","total":89000}' \
  --message-attributes file://datos/pequeno.json
aws sns publish --topic-arn $TEMA --message '{"pedido_id":"D2","total":800000}' \
  --message-attributes file://datos/grande.json

terraform output colas     # URL de cada cola
aws sqs receive-message --queue-url <url-de-la-cola> --max-number-of-messages 10 --query "Messages[].Body"
```

Esperado: facturación e inventario reciben `D1` y `D2`; notificaciones solo `D2`.

## Limpiar

```bash
terraform destroy
```

Costo: gratis a este volumen.
