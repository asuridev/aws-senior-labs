# M7. KMS y secretos

**Objetivo:** una llave KMS propia, un secreto generado que nunca toca el estado de Terraform (recurso efímero + atributo de solo escritura) y un parámetro de configuración.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m07-secretos
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
aws secretsmanager get-secret-value --secret-id $(terraform output -raw secreto_arn) --query SecretString
terraform state show aws_secretsmanager_secret_version.api_pagos   # el valor no aparece
```

Rota el secreto: cambia `secret_string_wo_version` a `2` en `main.tf`, aplica y vuelve a leerlo. Debe tener otro valor.

## Limpiar

```bash
terraform destroy
```

Costo: alrededor de USD 1 al mes por la llave y USD 0,40 por el secreto, prorrateados. La llave queda programada para borrarse en 7 días.
