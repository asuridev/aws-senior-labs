# M16. CI/CD con GitHub Actions y OIDC

**Objetivo:** un pipeline que, con cada cambio en `app/catalogo`, construye la imagen, la publica en ECR y despliega el servicio del M9, sin llaves de AWS en GitHub.

**Requisitos:** este repositorio subido a GitHub, M8 aplicado, y lo que pide el M9 (NAT encendido, M6).

## Ejecutar

```bash
cd labs/m16-cicd
terraform init -backend-config=../../backend.hcl
terraform apply -var="repo_github=TU_USUARIO/aws-senior-labs"
terraform output roles
```

Luego:

1. En GitHub, crea el *environment* `dev` (Settings, Environments).
2. Edita `.github/workflows/catalogo.yml` (en la raíz del repositorio): pon tu ID de cuenta en los dos ARN de rol y tu región.
3. Asegúrate de que `backend.hcl` esté en el repositorio: el pipeline lo usa para inicializar Terraform.
4. Cambia algo en `app/catalogo/app.py`, haz *push* a `main` y sigue la ejecución en la pestaña Actions.

## Verificar

- El balanceador del M9 responde con `version` igual a los siete primeros caracteres de tu commit.
- En CloudTrail, las acciones aparecen hechas por los roles `github-publicar` y `github-desplegar`.

## Limpiar

El proveedor OIDC y los roles son gratuitos; puedes dejarlos. El costo es el del M9 mientras esté encendido.
