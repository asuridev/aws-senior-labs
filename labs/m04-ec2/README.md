# M4. EC2, balanceador y Auto Scaling

**Objetivo:** dos instancias Graviton en subredes privadas, detrás de un ALB, con autoescalado, IMDSv2 y sin SSH.

**Requisitos:** M2 aplicado (sin NAT basta).

> No apliques M4 y M9 al mismo tiempo: ambos crean un balanceador llamado `andina-dev-web`.

## Ejecutar

```bash
cd labs/m04-ec2
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

Espera unos tres minutos y llama al balanceador varias veces:

```bash
URL=$(terraform output -raw url)
for i in 1 2 3 4 5 6; do curl -s $URL; echo; done
```

Esperado: respuestas de dos instancias en zonas distintas. Termina una instancia desde la consola de EC2: el sitio sigue respondiendo y el ASG lanza un reemplazo.

## Limpiar

```bash
terraform destroy
```

Costo: alrededor de USD 0,05 por hora.
