# Diario de subidas

`Uploads` se agrega mediante la migración idempotente
`database/migrations/003_add_uploads.sql` y el esquema de instalaciones nuevas.
No modifica ni elimina datos existentes.

| Campo | Uso |
|---|---|
| `id` | UUID generado por el cliente para reintentos idempotentes |
| `user_id` | Dueño; todas las consultas HTTP se limitan a ese usuario |
| `cloud_account_id`, `folder_id`, `file_id` | Destino remoto, carpeta virtual y archivo confirmado |
| `name`, `size_bytes`, `checksum` | Identidad del contenido del intento |
| `status`, `error_message` | Estado y diagnóstico público sin secretos |
| `job_id`, `job_execute_id` | Job Rclone y proceso que lo creó; evita confundir IDs tras un reinicio |
| `local_name`, `staging_path`, `remote_path` | Rutas generadas para limpieza y recuperación |
| `remote_file_id` | ID del archivo verificado en staging; permite limpiar una publicación directa sin borrar otros archivos |
| `created_at`, `updated_at` | Auditoría |

El estado `completed` y la creación/actualización de `Files` se guardan en el
mismo commit. Los archivos subidos son `available`, `is_classified=true` y
conservan el `remote_file_id` de Google para futuras reconciliaciones. Solo se
guarda contenido fuera de PostgreSQL y durante la transferencia.

La migración `004_add_upload_remote_identity.sql` agrega `remote_file_id` de
forma nullable e idempotente para conservar los intentos y datos existentes.

Los FK hacia cuenta, carpeta y archivo usan `ON DELETE SET NULL` para conservar
el diario si esas entidades se eliminan; borrar al usuario elimina sus intentos.
Un intento completado cuyo archivo fue eliminado no vuelve a publicar contenido
si se repite el mismo UUID: se devuelve conflicto. El índice `(user_id, status)`
facilita la recuperación y las búsquedas por propietario.

Si se revoca o desvincula una cuenta con limpieza pendiente, no puede garantizarse
el borrado remoto sin recuperar acceso a esa cuenta. El diario conserva el estado
pendiente y la aplicación no declara ese archivo como una subida completada.
