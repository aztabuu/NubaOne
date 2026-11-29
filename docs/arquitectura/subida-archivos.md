# Subida y balanceo de archivos

Implementa HU-02 y HU-07 de `docs/producto/historias-usuario.md`. Mantiene
Flutter → FastAPI → Rclone → Google Drive: Flutter nunca recibe credenciales
de Drive. El modo automático sigue siendo el predeterminado;
Flutter puede enviar una cuenta elegida por el usuario y el backend valida su
pertenencia y capacidad. No agrega soporte para otras plataformas.

`FileService` coordina la subida, la validación de la carpeta virtual destino,
el diario `Uploads`, el listado y la reclasificación de archivos. `FolderService`
gestiona creación, listado, renombrado, movimiento y eliminación de carpetas virtuales.
`FileRepository` persiste los metadatos del archivo confirmado.
`StorageService` obtiene cuentas del usuario autenticado, renueva y cifra sus
tokens cuando vencen y consulta `operations/about` en Rclone. `AllocationService`
elige la menor proporción usada entre cuentas que pueden alojar todo el archivo.
`RcloneService.about` normaliza el uso como `used + other`: Drive comparte cuota
con otros servicios de Google. La papelera ya está incluida en `used`. Tanto el
porcentaje como el espacio libre utilizan ese consumo total; véase el
[criterio de balanceo](../tecnico/balanceo-cuentas.md).

## Listado unificado y responsabilidades

`GET /files/unified` delega en `FileService`, no en `FolderService`, manteniendo
el recorrido File Controller → File Service → Rclone Service del modelo C4.
La dependencia existente `get_file_service` proporciona el servicio; no se crean
capas ni dependencias externas nuevas.

`FileService` solicita las cuentas del usuario a `StorageService.list_accounts`
y prepara cada remoto mediante `StorageService.remote_for`, reutilizando el
descifrado y la renovación de credenciales que ya utilizan las subidas.
El listado no consulta cuotas ni selecciona una cuenta de destino.

El endpoint conserva su URL y formato de respuesta en el backend. El cliente
Android usa el catálogo por carpeta y la sincronización manual desde
`FoldersScreen`; ya no consume este listado remoto directamente. El endpoint lista
los archivos propios compatibles de Mi unidad, incluso fuera de `/NubaOne/`,
sin exigir su registro previo en el catálogo local. Se excluyen los archivos
de `NubaOne/.uploads/` y las rutas finales de transferencias `uploading` o
`cleanup_pending` del mismo usuario y cuenta. Un fallo al consultar una cuenta
permite continuar con las demás y se registra sin imprimir la excepción completa.

## Transferencia

1. El cliente envía un archivo multipart, un UUID de subida y, opcionalmente,
   el ID de una carpeta virtual propia y una cuenta de destino propia.
   Omitir la cuenta conserva el balanceo automático.
2. El backend comprueba nombre, carpeta y tamaño real; calcula MD5 durante la
   copia a un archivo temporal. El límite predeterminado es 512 MiB.
3. Un advisory lock PostgreSQL por usuario serializa selección y transferencia,
   incluso entre procesos. Vincular y desvincular cuentas usa el mismo lock.
4. Se consultan cuotas actuales y se registra el intento antes de subir.
5. Rclone copia del volumen temporal compartido a
   `NubaOne/.uploads/<upload_id>/<nombre>` en un job asíncrono.
6. Se verifica tamaño y MD5 y se conserva el ID remoto en el diario antes de
   mover el archivo a `NubaOne/<ruta virtual>/<nombre>`, creando sus directorios.
   En la raíz se conserva `NubaOne/<nombre>`. Si ya existe ese nombre,
   se elige `<nombre> (1).<extensión>`, incrementando el sufijo si hace falta.
   El movimiento usa `IgnoreExisting` y se vuelve a comprobar contenido e ID.
7. Se registra el archivo disponible con su nombre final, se elimina el temporal
   local y la carpeta de staging. La ruta física refleja la carpeta virtual
   en el momento de la subida; los movimientos virtuales posteriores no la cambian.
   No se crean carpetas permanentes con el UUID del archivo o del intento.

El volumen `upload_tmp`, montado en `/uploads` en ambos contenedores, sirve como
intermedio temporal, no como repositorio de archivos. Se usa `copyfile` con JSON
porque `uploadfile` requiere parámetros en la URL: los tokens de remotos
efímeros deben permanecer fuera de URLs y logs. No se persiste `rclone.conf`.

## Fallos, concurrencia y recuperación

`Uploads` conserva metadatos, checksum, destino, ID remoto, job y `executeId`; nunca contenido
ni credenciales. Un UUID repetido con mismo contenido/carpeta devuelve el archivo
existente. Un UUID usado para otro contenido produce 409. Cada usuario consulta
únicamente sus intentos, cuentas y carpetas.

Ante un error se detiene el grupo único del job, se espera su terminación y se
elimina su staging y, si ya se movió, solo el archivo cuyo ID coincide con el
registrado, sin papelera para no retener cuota. Se conserva la recuperación de
directorios UUID de intentos antiguos. Nunca se purga la carpeta `/NubaOne/`.
Si la limpieza funciona, el modo automático intenta otra cuenta elegible.
En modo manual se informa el fallo sin cambiar la cuenta elegida.
Si no puede confirmarse, se conserva `cleanup_pending` y se evita reutilizar ese
destino hasta recuperar el intento. No se publica como disponible un archivo
que falla la verificación.

Un barrido cada 60 segundos recupera intentos huérfanos tras una caída. También
se recuperan al consultar estado o reintentar. El lock permite distinguir una
transferencia activa de una interrumpida. Los temporales sin diario que deja una
caída durante la recepción se eliminan al superar una hora o dos veces el timeout
(el mayor). La reconciliación ignora `NubaOne/.uploads/`.
Los temporales activos o esperando turno mantienen un lock de archivo Linux,
de modo que el barrido no los elimina aunque superen esa edad.

PostgreSQL y Google Drive no comparten una transacción distribuida: esta solución
usa un diario durable y compensación. Mientras Drive o sus credenciales estén
inaccesibles, la limpieza remota puede quedar pendiente. Las cuotas del proveedor
pueden propagarse con demora y otros clientes de Drive pueden consumir espacio
entre la consulta y la copia; se trata ese rechazo como un fallo de transferencia.
Estas son limitaciones reales, no una garantía de atomicidad entre ambos sistemas.

La [ADR-002](../decisiones/ADR-002-subidas-sin-carpetas-id.md) reemplaza la
decisión inicial de crear una carpeta final por intento. Los archivos existentes
conservan sus rutas. La [ADR-003](../decisiones/ADR-003-rutas-virtuales-en-nuevas-subidas.md)
amplía el directorio final de las subidas nuevas y define su relación con los
movimientos y la eliminación virtual. La carpeta raíz `.uploads` está reservada
para staging; subir a esa carpeta virtual o a sus descendientes devuelve 400.

## API

| Endpoint autenticado | Función |
|---|---|
| `GET /files/unified` | Archivos de las cuentas del usuario, con cuenta de origen y filtros de transferencias pendientes |
| `GET /files/upload-options` | Límite, carpetas propias y cuentas con `account_id`, `label`, `available`, `used_bytes`, `total_bytes` y `available_bytes` |
| `POST /files` | Multipart `file`, `upload_id` UUID, `folder_id` y `account_id` opcionales; omitir cuenta activa el balanceo automático |
| `GET /files/uploads/{upload_id}` | Estado, bytes transferidos y resultado; recupera intentos huérfanos |

Estados: `uploading`, `completed`, `failed`, `cleanup_pending`. Errores relevantes:
400 nombre inválido, 401 sesión inválida, 404 recurso ajeno/inexistente, 409 UUID
en conflicto, 413 tamaño, 422 formulario inválido, 502 transferencia, 503 capacidad
no verificable/limpieza pendiente y 507 ningún destino con espacio suficiente.

El selector muestra cuentas reales del usuario, con porcentaje `used_bytes /
total_bytes × 100` y espacio libre; no inventa porcentajes para cuotas desconocidas.
Las cuentas inaccesibles, sin límite verificable o sin espacio para el archivo se
muestran deshabilitadas. Las cuotas se consultan al preparar la subida y se
revalidan bajo el lock al transferir. La selección queda fija después del primer
envío para conservar el destino al comprobar estado o reintentar el mismo UUID.

Las bibliotecas nuevas tienen una función concreta: `python-multipart` permite
recibir multipart en FastAPI; `file_picker` abre el selector nativo de Android y
lee por stream. No se solicitan permisos generales de almacenamiento.

Referencias del proveedor: [API RC de Rclone](https://rclone.org/rc/) y
[selector de archivos Flutter](https://pub.dev/packages/file_picker).
