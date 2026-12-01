# aws-senior-labs

Laboratorios en Terraform de la *Guía AWS de fundamentos a senior*: una carpeta por módulo, lista para ejecutar.

## Requisitos

- Terraform 1.15 o superior y AWS CLI 2.32 o superior.
- La terminal conectada con `aws login` y la región de tu proyecto configurada. Todo usa `us-east-2` por defecto; si tu proyecto está en otra región, cámbiala en `backend.hcl` y en la variable `region` de cada laboratorio (o pásala con `-var="region=..."`).
- Docker Desktop desde el M8 y una cuenta de GitHub para el M16.
- En Windows, ejecuta los comandos de los README en Git Bash.

## Primeros pasos (una sola vez)

```bash
# 1. Crear el bucket de estado (usa estado local)
cd bootstrap
terraform init
terraform apply
terraform output -raw bucket_estado
cd ..

# 2. Configurar el backend compartido
cp backend.hcl.example backend.hcl
#    edita backend.hcl y pon el nombre del bucket que mostró el paso 1
```

## Ejecutar un laboratorio

Cada laboratorio tiene su propio README con requisitos, verificación y limpieza. El ciclo es siempre el mismo:

```bash
cd labs/m01-iam
terraform init -backend-config=../../backend.hcl
terraform plan
terraform apply
# ... verificación del README ...
terraform destroy
```

Cada laboratorio guarda su estado en una clave distinta del bucket (`labs/<laboratorio>/terraform.tfstate`), declarada en su `versions.tf`.

## Estructura

```text
bootstrap/          Bucket del estado remoto (se aplica una vez)
plantilla/          Archivos comunes para crear laboratorios nuevos
modules/
  red/              VPC de tres capas (M2)
  bucket-seguro/    Bucket S3 con buenas prácticas (M3)
app/catalogo/       Aplicación de ejemplo y Dockerfile (M8, M9, M16)
labs/               Un laboratorio por módulo
.github/workflows/  Pipeline del M16
```

## Laboratorios y dependencias

| Laboratorio | Servicios | Necesita aplicado antes | ¿Dejarlo aplicado? |
| --- | --- | --- | --- |
| `m01-iam` | IAM | — | No |
| `m02-vpc` | VPC | — | Sí, sin NAT |
| `m03-s3` | S3 | — | No |
| `m04-ec2` | EC2, ALB, Auto Scaling | m02 | No |
| `m05-rds` | RDS PostgreSQL | m02 | No |
| `m06-dynamodb` | DynamoDB | — | Sí |
| `m07-secretos` | KMS, Secrets Manager, Parameter Store | — | No |
| `m08-ecr` | ECR | — | Sí |
| `m09-ecs` | ECS Fargate, ALB | m02 con NAT, m06, m08 con imagen | No |
| `m10-lambda` | Lambda, S3 | m06 | No |
| `m11-api` | API Gateway, Cognito, Lambda | m06 | No |
| `m12-sqs` | SQS, Lambda | — | Hasta terminar m17 |
| `m13-sns` | SNS, SQS | — | No |
| `m14-eventos` | EventBridge, Step Functions | m06 | No |
| `m15-cloudfront` | CloudFront, S3 | — | No |
| `m16-cicd` | IAM OIDC, GitHub Actions | m08, y lo que pide m09 | Sí (gratis) |
| `m17-observabilidad` | CloudWatch, SNS, CloudTrail | m12 | No |
| `m18-operacion` | WAF, AWS Backup | m09 (o m04), m06 | No |

> M4 y M9 crean un balanceador con el mismo nombre (`andina-dev-web`): no los apliques al mismo tiempo.

## Costos

Destruye cada laboratorio al terminar la sesión y apaga el NAT del M2 (`terraform -chdir=labs/m02-vpc apply`) cuando no lo uses. Lo que más cuesta si se queda encendido: el NAT Gateway, los balanceadores y RDS.
