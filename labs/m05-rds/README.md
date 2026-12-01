# M5. RDS PostgreSQL privado

**Objetivo:** un PostgreSQL privado, cifrado, con TLS obligatorio, contraseña administrada por Secrets Manager y respaldos de 7 días.

**Requisitos:** M2 aplicado.

## Ejecutar

```bash
cd labs/m05-rds
terraform init -backend-config=../../backend.hcl
terraform apply            # tarda unos 10 minutos
```

## Verificar

```bash
aws rds describe-db-instances --db-instance-identifier andina-dev-pedidos \
  --query "DBInstances[0].[DBInstanceStatus,StorageEncrypted,PubliclyAccessible,BackupRetentionPeriod]"
aws secretsmanager describe-secret --secret-id $(terraform output -raw secreto_arn) --query "[Name,RotationEnabled]"
terraform state show aws_db_instance.pedidos    # no debe mostrar ninguna contraseña
```

Esperado: `available`, cifrada, no pública, 7 días de respaldo, secreto con rotación.

## Reto: conectarte sin abrir el puerto

Con el M4 aplicado y el NAT del M2 encendido, agrega el grupo del output `grupo_clientes_db` a la plantilla de lanzamiento del M4 y abre un túnel:

```bash
aws ssm start-session --target <id-instancia> \
  --document-name AWS-StartPortForwardingSessionToRemoteHost \
  --parameters '{"host":["<endpoint>"],"portNumber":["5432"],"localPortNumber":["15432"]}'
psql -h localhost -p 15432 -U andina_admin pedidos
```

## Limpiar

```bash
terraform destroy
```

Costo: alrededor de USD 0,02 por hora (el doble con `-var="multi_az=true"`).
