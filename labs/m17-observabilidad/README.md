# M17. Observabilidad: alarmas, panel y auditoría

**Objetivo:** alarmas con instrucciones para el flujo de cobros, un panel, un filtro de métricas sobre los logs y un correo cuando un cobro termine en la DLQ.

**Requisitos:** M12 aplicado.

## Ejecutar

```bash
cd labs/m17-observabilidad
terraform init -backend-config=../../backend.hcl
terraform apply -var="correo_alertas=tu@correo.com"
```

Confirma la suscripción desde el correo que te llega.

## Verificar

1. Envía un mensaje defectuoso como en el M12 (`total` igual a 0). En unos 10 minutos llega el correo de la alarma `dlq-cobros`.
2. En CloudWatch Logs Insights, sobre `/aws/lambda/andina-dev-cobrar`:

```text
fields @timestamp, error, messageId
| filter ispresent(error)
| sort @timestamp desc
| limit 20
```

3. Audita quién borró colas en los últimos días:

```bash
aws cloudtrail lookup-events --max-results 5 \
  --lookup-attributes AttributeKey=EventName,AttributeValue=DeleteQueue \
  --query "Events[].[EventTime,Username,EventName]" --output table
```

## Limpiar

```bash
terraform destroy
```

Costo: las primeras 10 alarmas y 3 paneles son gratuitos.
