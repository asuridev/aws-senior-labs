# M14. EventBridge y Step Functions

**Objetivo:** publicar `PedidoCreado` en un bus propio y enrutarlo a una máquina de estados que actualiza el pedido en DynamoDB según su total.

**Requisitos:** M6 aplicado.

## Ejecutar

```bash
cd labs/m14-eventos
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
aws events put-events --entries file://datos/evento-e1.json    # total 90000
aws events put-events --entries file://datos/evento-e2.json    # total 0
aws stepfunctions list-executions --state-machine-arn $(terraform output -raw maquina_de_estados) \
  --query "executions[].[name,status]" --output table
```

Esperado: en la consola de Step Functions, `E1` termina en `MarcarPagado` y `E2` en `MarcarRechazado`. En DynamoDB, los pedidos tienen esos estados.

## Limpiar

```bash
terraform destroy
```

Costo: centavos.
