# M18. Seguridad, resiliencia y costos

**Objetivo:** proteger el balanceador con WAF (reglas administradas y límite por IP) y respaldar la tabla de pedidos por etiqueta con AWS Backup.

**Requisitos:** M9 (o M4) aplicado, y M6 aplicado (su tabla ya lleva la etiqueta `Backup = diario`).

## Ejecutar

```bash
cd labs/m18-operacion
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
URL=$(terraform output -raw url_balanceador)
curl -s -o /dev/null -w "%{http_code}\n" "$URL/?q=%3Cscript%3Ealert(1)%3C/script%3E"    # 403
for i in $(seq 1 400); do curl -s -o /dev/null -w "%{http_code}\n" $URL; done | sort | uniq -c
```

Esperado: la petición con `<script>` recibe `403`; tras unas 300 peticiones empiezan los `403` (puede tardar uno o dos minutos).

Respaldo a demanda (no esperes a las 3:00):

```bash
aws backup start-backup-job --backup-vault-name andina-dev-respaldos \
  --resource-arn $(aws dynamodb describe-table --table-name andina-dev-pedidos --query Table.TableArn --output text) \
  --iam-role-arn $(terraform output -raw rol_backup)
aws backup list-backup-jobs --by-backup-vault-name andina-dev-respaldos --query "BackupJobs[].State"
```

Luego restaura el punto de recuperación en una tabla nueva desde la consola de AWS Backup.

## Limpiar

```bash
terraform destroy
```

Costo: el WAF, alrededor de USD 5 al mes más USD 1 por regla, prorrateado por hora; AWS Backup cobra por GB respaldado.
