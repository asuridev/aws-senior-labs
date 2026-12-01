# M3. S3 con el módulo bucket-seguro

**Objetivo:** crear dos buckets con el módulo `modules/bucket-seguro` (privados, cifrados, versionados, solo TLS) y probar versionado y URL prefirmadas.

**Requisitos:** ninguno.

## Ejecutar

```bash
cd labs/m03-s3
terraform init -backend-config=../../backend.hcl
terraform apply
```

## Verificar

```bash
B=$(terraform output -raw bucket_imagenes)
echo "version 1" > foto.txt && aws s3 cp foto.txt s3://$B/foto.txt
echo "version 2" > foto.txt && aws s3 cp foto.txt s3://$B/foto.txt
aws s3api list-object-versions --bucket $B --prefix foto.txt --query "Versions[].[VersionId,IsLatest]"
aws s3 presign s3://$B/foto.txt --expires-in 300
```

Esperado: dos versiones del objeto; la URL prefirmada abre el archivo durante 5 minutos.

## Limpiar

```bash
terraform destroy
```

Costo: centavos.
