# ADR-002: Guardar nuevas subidas sin carpetas por ID

**Origen:** solicitud de Nikolaj del 18 de octubre de 2026, revisada sobre
`main` en `5bd75b7`. No se recibió un enlace a una issue.

## Contexto

El backend guardaba cada archivo en `NubaOne/<upload_id>/<nombre>`. Era una
decisión de la [ADR-001](./ADR-001-subidas-verificadas.md) para evitar
sobrescrituras, pero el usuario solicita eliminar esas carpetas en nuevas
subidas. HU-02 mantiene `/NubaOne/` como carpeta remota raíz.

## Decisión

Publicar directamente en `NubaOne/<nombre>`. Si el nombre ya está ocupado por un
archivo o carpeta, agregar un sufijo numérico antes de la extensión, por ejemplo
`informe (1).pdf`. El cliente muestra el nombre final que confirma el backend.

Mantener staging, checksums, locks e idempotencia. Agregar al diario `Uploads`
el ID remoto del archivo verificado antes del movimiento para que la recuperación
pueda comprobar a qué archivo pertenece el intento.

## Reglas resultantes

- Esta decisión reemplaza únicamente el directorio final UUID de la ADR-001.
- Las subidas nuevas no crean una carpeta permanente por archivo o intento.
- Rclone usa `IgnoreExisting` para evitar reemplazar un destino existente; se
  comprueba el ID después del movimiento, además del contenido.
- La compensación elimina solo el archivo con la identidad registrada y su
  staging; no purga `/NubaOne/` ni elimina un archivo ajeno con el mismo nombre.
- Los intentos anteriores con rutas UUID mantienen su recuperación compatible.
- Los archivos ya subidos no se reubican automáticamente.
- La carpeta virtual y el balanceo entre cuentas mantienen su comportamiento.

El coste es consultar nombres ocupados y añadir una columna nullable mediante
una migración aditiva. Se evita una migración masiva de archivos existentes.
