# M12. SQS: cola de cobros con DLQ

**Objetivo:** una cola de cobros con DLQ, un consumidor Lambda con límite de concurrencia y reporte de fallos parciales, y ver un mensaje defectuoso terminar en la DLQ.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m12-sqs
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
COLA=$(terraform output -raw cola_url)
aws sqs send-message --queue-url $COLA --message-body '{"pedido_id":"C1","total":150000}'
aws sqs send-message --queue-url $COLA --message-body '{"pedido_id":"C2","total":89000}'
aws sqs send-message --queue-url $COLA --message-body '{"pedido_id":"C3","total":0}'
aws logs tail /aws/lambda/andina-dev-cobrar --follow
```

Espera unos cuatro minutos y revisa la DLQ:

```bash
aws sqs get-queue-attributes --queue-url $(terraform output -raw dlq_url) \
  --attribute-names ApproximateNumberOfMessages
```

Esperado: `C1` y `C2` se cobran; `C3` termina en la DLQ (1 mensaje).

Para devolverlo a la cola original:

```bash
aws sqs start-message-move-task --source-arn $(terraform output -raw dlq_arn)
```

## Limpiar

Si vas a hacer el M17, déjalo aplicado (sus alarmas vigilan estas colas). Después, `terraform destroy`.

Costo: gratis dentro de la capa gratuita.
