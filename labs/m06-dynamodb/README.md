# M6. DynamoDB: tabla de pedidos

**Objetivo:** crear la tabla de pedidos con un índice por estado, TTL, Streams y PITR, y probar los patrones de acceso.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m06-dynamodb
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
T=andina-dev-pedidos
for f in datos/pedido1.json datos/pedido2.json datos/pedido3.json; do
  aws dynamodb put-item --table-name $T --item file://$f
done

# Pedidos de un cliente, del más reciente al más antiguo
aws dynamodb query --table-name $T --key-condition-expression "PK = :c" \
  --expression-attribute-values file://datos/valores-cliente.json --no-scan-index-forward

# Pedidos en estado PAGADO, usando el índice
aws dynamodb query --table-name $T --index-name por-estado --key-condition-expression "estado = :e" \
  --expression-attribute-values file://datos/valores-estado.json

# Escritura condicional: debe fallar con ConditionalCheckFailedException
aws dynamodb put-item --table-name $T --item file://datos/pedido1.json \
  --condition-expression "attribute_not_exists(PK)"
```

## Limpiar

**Déjala aplicada**: la usan M9, M10, M11, M14 y M18. Costo: prácticamente gratis.
