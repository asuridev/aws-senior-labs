# M9. ECS Fargate

**Objetivo:** desplegar el catálogo en Fargate detrás de un ALB, con autoescalado, y comprobar un despliegue sin cortes y una reversión automática.

**Requisitos:**

1. M2 aplicado **con NAT**: `terraform -chdir=labs/m02-vpc apply -var="crear_nat=true"`.
2. M6 aplicado (la tabla de pedidos).
3. M8 aplicado y la imagen `1.0.0` subida (también `1.1.0` para el paso de despliegue).

> No apliques M4 y M9 al mismo tiempo: ambos crean un balanceador llamado `andina-dev-web`.

## Ejecutar

```bash
cd labs/m09-ecs
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
URL=$(terraform output -raw url)
for i in $(seq 1 6); do curl -s $URL; echo; done            # dos tareas distintas
```

Despliegue sin cortes (deja un bucle de `curl` corriendo en otra terminal):

```bash
terraform apply -var="version_imagen=1.1.0"
```

Despliegue roto, revertido por el circuit breaker (tarda varios minutos; síguelo en la pestaña *Deployments* del servicio):

```bash
terraform apply -var="version_imagen=9.9.9"
terraform plan     # muestra la deriva: AWS corre 1.1.0 y Terraform cree que 9.9.9
```

## Limpiar

```bash
terraform destroy
terraform -chdir=../m02-vpc apply      # apaga el NAT
```

Costo: alrededor de USD 0,10 por hora con NAT, balanceador y dos tareas.
