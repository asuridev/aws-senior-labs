# M8. ECR: el registro de imágenes

**Objetivo:** crear el repositorio del catálogo (etiquetas inmutables, escaneo al subir, ciclo de vida) y subir la versión `1.0.0` de `app/catalogo`.

**Requisitos:** Docker Desktop. En Windows, ejecuta los comandos en Git Bash.

## Ejecutar

```bash
cd labs/m08-ecr
terraform init -backend-config=../../backend.hcl
terraform apply
cd ../..
```

Desde la raíz del repositorio, construye y sube la imagen:

```bash
REPO=$(terraform -chdir=labs/m08-ecr output -raw repositorio_url)
aws ecr get-login-password | docker login --username AWS --password-stdin ${REPO%%/*}
docker build --platform linux/amd64 --build-arg VERSION=1.0.0 -t $REPO:1.0.0 app/catalogo
docker push $REPO:1.0.0
```

`--platform linux/amd64` asegura que la imagen corra en Fargate x86, aunque tu equipo sea un Mac con chip Apple.

## Verificar

```bash
docker push $REPO:1.0.0      # debe fallar: la etiqueta es inmutable
aws ecr describe-image-scan-findings --repository-name andina/catalogo \
  --image-id imageTag=1.0.0 --query "imageScanFindings.findingSeverityCounts"
```

Para el despliegue del M9, sube también la `1.1.0` con el mismo comando, cambiando la versión.

## Limpiar

**Déjalo aplicado**: lo usan M9 y M16. Costo: centavos al mes.
