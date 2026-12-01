# Módulo bucket-seguro

Bucket S3 con las prácticas de la industria: Block Public Access, ACL desactivadas, versionado, cifrado (SSE-S3 o KMS), política que niega acceso sin TLS y reglas de ciclo de vida opcionales.

| Variable | Tipo | Por defecto | Descripción |
| --- | --- | --- | --- |
| `nombre` | string | — | Nombre del bucket |
| `forzar_borrado` | bool | `false` | Permite destruirlo con objetos dentro (solo laboratorios) |
| `kms_key_arn` | string | `null` | Llave KMS propia; `null` usa SSE-S3 |
| `politicas_adicionales` | list(string) | `[]` | Documentos JSON que se suman a la política del bucket |
| `reglas_ciclo_vida` | list(object) | `[]` | Transiciones entre clases y expiración |

| Output | Descripción |
| --- | --- |
| `id`, `arn`, `nombre` | Identificadores del bucket |
| `dominio_regional` | Dominio regional, usado como origen de CloudFront |
