# M15. CloudFront con bucket privado

**Objetivo:** servir la tienda desde un bucket privado a través de CloudFront, con HTTPS, Origin Access Control y cabeceras de seguridad.

**Requisitos:** ninguno (usa `modules/bucket-seguro`).

## Ejecutar

```bash
cd labs/m15-cloudfront
terraform init -backend-config=../../backend.hcl
terraform apply            # la distribución tarda unos minutos
```

## Verificar

```bash
URL=$(terraform output -raw url)
curl -sI $URL | grep -iE "x-cache|strict-transport|x-frame"
curl -sI $URL | grep -i x-cache      # la segunda vez: Hit from cloudfront
```

Cambia el texto de `sitio/index.html`, aplica y recarga: verás la versión en caché. Invalídala:

```bash
aws cloudfront create-invalidation --distribution-id $(terraform output -raw distribucion_id) --paths "/index.html"
```

## Limpiar

```bash
terraform destroy          # deshabilitar y borrar la distribución tarda varios minutos
```

Costo: gratis dentro de la capa gratuita de CloudFront.
