# M1. IAM: un rol con mínimo privilegio

**Objetivo:** crear un rol para EC2 que solo pueda leer un bucket y comprobar sus permisos sin lanzar instancias.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m01-iam
terraform init -backend-config=../../backend.hcl
terraform plan
terraform apply
```

## Verificar

```bash
ROL=$(terraform output -raw rol_arn)
BUCKET=$(terraform output -raw bucket_arn)
aws iam simulate-principal-policy --policy-source-arn $ROL \
  --action-names s3:GetObject s3:PutObject s3:DeleteObject \
  --resource-arns "$BUCKET/foto.jpg" \
  --query "EvaluationResults[].[EvalActionName,EvalDecision]" --output table
```

Esperado: `s3:GetObject` = `allowed`; `s3:PutObject` y `s3:DeleteObject` = `implicitDeny`.

## Limpiar

```bash
terraform destroy
```

Costo: gratis.
