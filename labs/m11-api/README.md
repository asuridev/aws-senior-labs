# M11. API Gateway y Cognito

**Objetivo:** publicar `GET /pedidos` y `POST /pedidos` protegidos con Cognito, sobre la tabla del M6.

**Requisitos:** M6 aplicado. En Windows, ejecuta los comandos en Git Bash.

## Ejecutar

```bash
cd labs/m11-api
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
API=$(terraform output -raw api_url)
POOL=$(terraform output -raw pool_id)
CLIENTE=$(terraform output -raw cliente_id)

aws cognito-idp admin-create-user --user-pool-id $POOL --username ana@example.com --message-action SUPPRESS
aws cognito-idp admin-set-user-password --user-pool-id $POOL --username ana@example.com \
  --password 'Andina2026Lab' --permanent

TOKEN=$(aws cognito-idp initiate-auth --client-id $CLIENTE --auth-flow USER_PASSWORD_AUTH \
  --auth-parameters USERNAME=ana@example.com,PASSWORD=Andina2026Lab \
  --query AuthenticationResult.IdToken --output text)

curl -i $API/pedidos                                   # 401: sin token
curl -s -X POST -H "Authorization: $TOKEN" -H "Content-Type: application/json" \
  -d '{"pedido_id":"W1","fecha":"2026-12-01","total":89000}' $API/pedidos   # 201
curl -s -H "Authorization: $TOKEN" $API/pedidos        # solo los pedidos de Ana
```

Repetir el mismo `POST` devuelve `409`.

## Limpiar

```bash
terraform destroy
```

Costo: prácticamente gratis.
