# Integración con Google Drive

## Responsabilidades

Google Drive es el primer proveedor soportado por NubaOne. Google OAuth 2.0 autoriza el acceso de cada cuenta y Rclone ejecuta las operaciones remotas mediante Google Drive API. El backend coordina ambos procesos, conserva los tokens cifrados y mantiene el catálogo unificado en PostgreSQL.

Rclone simplifica el uso de Google Drive API, pero no la reemplaza. Los requisitos de Google Cloud y los parámetros concretos de Rclone se describen en [Configuración de Google Drive](../tecnico/configuracion-google-drive.md).

## Alcance por cuenta

La sincronización considera los archivos compatibles y propios que se encuentren en "Mi unidad" de cada cuenta vinculada. El usuario no necesita mover sus archivos existentes para incorporarlos a NubaOne.

Este alcance implementa lo establecido por el [RNF-13](../producto/requerimientos-no-funcionales.md#seguridad).

Quedan excluidos:

- Los elementos de "Compartido conmigo".
- Las unidades compartidas.
- Los archivos que no pertenezcan al usuario autenticado.
- Los accesos directos y su contenido de destino.
- Las secciones especiales de Drive, como "Computadoras", la papelera y los datos privados de aplicaciones.
- Los tipos de Google Workspace que Rclone no pueda exportar.

## Nuevas subidas

Los archivos subidos desde NubaOne se almacenan dentro de una carpeta `/NubaOne/` en la cuenta elegida por Allocation Service. Esta carpeta permite distinguir las nuevas subidas y evitar que se acumulen directamente en la raíz de "Mi unidad", pero no limita la sincronización.

Si el usuario mueve posteriormente uno de estos archivos a otra ubicación dentro de "Mi unidad", el archivo continúa perteneciendo a la nube unificada. La reconciliación debe identificarlo mediante su identificador remoto estable y actualizar su ruta remota.

## Vinculación de cuentas

Cada cuenta de Google Drive se autoriza por separado y mantiene sus propios tokens OAuth, estado de conexión y datos de capacidad.

El flujo de vinculación es:

1. La aplicación móvil inicia el consentimiento de Google.
2. El usuario selecciona una cuenta y autoriza el scope `https://www.googleapis.com/auth/drive`.
3. El backend intercambia el código de autorización y almacena los tokens cifrados.
4. El backend obtiene la identidad y capacidad de la cuenta para evitar vinculaciones duplicadas.
5. El sistema crea o reutiliza la carpeta `/NubaOne/` como destino de nuevas subidas.
6. Se ejecuta la sincronización inicial de los archivos propios de "Mi unidad".

Durante la vinculación, el backend consulta directamente el recurso `about` de Google Drive API para obtener la identidad remota y comprobar el acceso a la capacidad de almacenamiento. Rclone continúa siendo el responsable de las operaciones sobre archivos y carpetas.

Al desvincular una cuenta, NubaOne revoca o descarta sus tokens y elimina su contenido del catálogo unificado. Los archivos y la carpeta `/NubaOne/` permanecen en Google Drive.

### Conservar organización al volver a vincular

Antes de eliminar la cuenta, `CloudAccountService` guarda en `FileOrganization`
la clasificación de sus archivos disponibles. Se identifica por usuario de
NubaOne, proveedor, identidad estable de la cuenta remota e ID remoto del archivo;
no depende del UUID local de la cuenta, del correo, del nombre ni de la ruta.
Este recuerdo solo contiene identidades, `folder_id` e `is_classified`: no conserva
tokens ni mantiene los archivos visibles en el catálogo de cuentas vinculadas.

Después de una sincronización inicial exitosa, la vinculación restaura las
asignaciones en archivos importados sin clasificar y consume el recuerdo de esa
cuenta. No reemplaza clasificaciones actuales ni crea archivos que ya no existen
en Drive. Se preserva también la clasificación explícita en la raíz. Si se
eliminó la carpeta virtual durante la desvinculación, su recuerdo desaparece por
cascada y el archivo se importa sin clasificar; no se recrea la carpeta.

Guardar el recuerdo y desvincular comparten una transacción. Sincronizar,
restaurar y consumir el recuerdo comparten otra. Ambas operaciones usan el
bloqueo existente por usuario: un fallo revierte la operación completa y permite
reintentar. El recuerdo se elimina también al borrar al usuario de NubaOne.

Las asignaciones perdidas por desvinculaciones anteriores a esta corrección no
se reconstruyen por nombres o rutas: esas coincidencias no identifican de forma
segura una carpeta virtual. Requieren reclasificación manual o un respaldo.

En instalaciones existentes se debe aplicar
`database/migrations/006_preserve_file_organization.sql` antes de usar estos flujos.


## Sincronización y clasificación

### Movimientos virtuales

`POST /files/move` cambia la carpeta del archivo del usuario y lo marca como
clasificado; `folder_id: null` representa la raíz. Conserva cuenta, ID y ruta
remotos. `POST /folders/{folder_id}/move` cambia el padre y las rutas del subárbol,
rechazando destinos ajenos, ciclos y nombres ocupados. El destino debe enviarse
explícitamente, incluso para la raíz. Ambas operaciones usan el bloqueo por
usuario y una transacción de PostgreSQL.

Las nuevas subidas reflejan su ruta virtual en Drive, pero mover o renombrar
carpetas virtuales no reubica archivos existentes. El borrado sigue la pertenencia
actual al subárbol y la identidad de cada archivo; deja los directorios físicos
vacíos para no afectar archivos reclasificados. Véase la
[ADR-003](../decisiones/ADR-003-rutas-virtuales-en-nuevas-subidas.md).

### Alcance del catálogo

La primera sincronización recorre "Mi unidad" y registra en PostgreSQL los archivos encontrados. Los archivos preexistentes y los agregados manualmente en otras ubicaciones de "Mi unidad" aparecen como "no clasificados", pero pueden visualizarse, buscarse y descargarse sin que el usuario deba organizarlos previamente.

Las sincronizaciones posteriores comparan el estado remoto contra el catálogo local para detectar archivos nuevos, modificados, movidos o eliminados. Para que abrir la aplicación no bloquee al usuario, la interfaz puede mostrar primero el catálogo disponible mientras la actualización continúa y presenta su estado de progreso.

Para el alcance académico, con un usuario y pocas cuentas, es aceptable recorrer cada "Mi unidad" mediante Rclone.

### Estado incremental y condiciones de seguridad

Actualmente `ReconciliationService.run_initial_sync` incorpora archivos nuevos y
actualiza los metadatos de los existentes y retira del catálogo los ausentes en
el listado remoto válido, salvo los registros protegidos. `POST /sync` permite
ejecutar este recorrido para las cuentas del usuario autenticado. El botón
Actualizar de `FoldersScreen` dispara esa petición y recarga la ubicación
virtual actual desde PostgreSQL. Sincronizar al abrir la app queda fuera del
alcance acordado para este incremento, aunque HU-09 lo contempla.

Antes de escribir metadatos, `RcloneService.list_files` obtiene y valida toda la
respuesta del listado recursivo. Exige HTTP 200, una lista sin un campo de error,
metadatos válidos e identidades remotas sin duplicados. Un error HTTP, de conexión
o de validación se propaga: no se convierte en una lista vacía ni se aprovechan
los elementos válidos de una respuesta inválida. Una lista vacía válida sí es un
resultado exitoso. Archivos con la misma ruta y distintos ID siguen siendo
identidades diferentes.

La reconciliación identifica cada archivo por cuenta e ID remoto y conserva
`folder_id` e `is_classified` al actualizarlo. Excluye `NubaOne/.uploads/` y las
identidades o rutas finales de intentos `uploading` o `cleanup_pending` del mismo
usuario y cuenta. Normaliza las barras iniciales de las rutas; el ID protege
también un archivo pendiente que haya cambiado de ubicación en Drive.

`FileRepository.list_by_account_for_user` consulta el catálogo completo de una
cuenta y comprueba su pertenencia al usuario, sin limitarse a una carpeta virtual.
La reconciliación prepara un diccionario por ID remoto y compara contra todas
las identidades del listado validado, incluidas las excluidas por sus filtros.
Así evita una consulta de identidad por archivo. El coste de comparación y la
memoria necesaria crecen linealmente con el catálogo y el listado de esa cuenta.

Las bajas eliminan exclusivamente registros de `Files`, reutilizando
`FileRepository.delete`: no ejecutan operaciones remotas ni eliminan carpetas
virtuales vacías. Las exclusiones por ruta, identidad o staging se aplican
también a las bajas. Los registros con estado local `uploading` quedan protegidos
tanto de actualizaciones como de bajas, aunque no aparezcan en el diario de
intentos pendientes. Una lista vacía válida puede retirar todos los registros
no protegidos de esa cuenta; una consulta fallida no retira ninguno.

`InitialSyncResult` conserva su nombre y devuelve `created_files`,
`updated_files` y `deleted_files`. El contador de actualizaciones mantiene el
comportamiento existente: cuenta los archivos presentes que se procesaron como
existentes, aunque sus metadatos no hayan cambiado. La relación existente
`Uploads.file_id ON DELETE SET NULL` conserva el diario de una subida completada
cuando su archivo desaparece del catálogo.

El servicio no hace `commit` ni `rollback`: el llamador confirma o revierte la
transacción completa, incluida `last_synced_at`, que solo se asigna al terminar
el procesamiento. La vinculación usa el bloqueo de subidas por usuario;
`POST /sync` intenta adquirir ese mismo bloqueo sin esperar y responde 409 si
está ocupado. El flujo manual delimita sus transacciones teniendo en cuenta
que renovar tokens puede ejecutar un `commit`.
Los filtros de pendientes no sustituyen ese control de concurrencia.

Validar la respuesta completa evita aplicar respuestas que detectamos como
inválidas o parciales; no detecta una omisión silenciosa dentro de una respuesta
válida ni convierte el recorrido de Drive en una instantánea transaccional. Estos
límites se mantienen al comparar ausencias remotas: el resultado describe los
archivos observados durante el recorrido, no el estado de Drive en un instante
único.

### Sincronización manual mediante API

El Sync Controller coordina `StorageService` y `ReconciliationService`, según
el C4. `get_sync_resources` construye ambos servicios con la misma sesión y
cliente HTTP. `SyncResources` agrupa estas dependencias y el acceso al bloqueo;
no agrega reglas de negocio ni un servicio de sincronización adicional.

`POST /sync` usa el JWT de NubaOne y no requiere cuerpo. Obtiene las cuentas del
usuario autenticado dentro del bloqueo y las procesa secuencialmente. También
intenta acceder a las cuentas cuyo estado previo sea `error`: una marca de
conexión anterior no equivale a un fallo de la nueva consulta. Este endpoint no
modifica `connection_status`.

Para cada cuenta, prepara primero el remoto mediante `StorageService.remote_for`.
Si necesita renovar credenciales, conserva su renovación antes de modificar el
catálogo. Después ejecuta la reconciliación y hace `commit` por cuenta. Un fallo
remoto revierte esa cuenta y permite continuar con las demás. Un fallo de
PostgreSQL aborta la petición con 503, revierte la cuenta en curso y conserva
los cambios de las cuentas previamente confirmadas. Las credenciales ya
renovadas también se conservan si el procesamiento posterior del catálogo falla.

Después de confirmar el catálogo, `StorageService.capacity_for` consulta el
espacio usando el remoto ya preparado. Un fallo de capacidad produce una
advertencia y no revierte el catálogo. Las cuotas se devuelven en la respuesta;
no se guardan columnas nuevas ni se implementa `GET /storage` en este incremento.

La respuesta contiene `status` (`success`, `partial`, `failed`) y `accounts`.
Cada cuenta distingue `catalog_status`, `changes`, `last_synced_at`,
`catalog_error`, `storage` y `storage_error`. Los contadores solo se incluyen
para catálogos confirmados. `last_synced_at` describe la última sincronización
exitosa del catálogo, aunque la consulta posterior de capacidad haya fallado.
Un límite de almacenamiento desconocido se devuelve como `null`.

Se responde 200 para éxitos completos o parciales; 502 cuando falla el catálogo
de todas las cuentas; 401 ante sesión inválida; 409 si el bloqueo está ocupado;
y 503 ante errores de PostgreSQL. Si no hay cuentas, se responde 200 con
`status: success` y `accounts: []`. En errores 401, 409 o 503 se usa el formato
habitual `detail: {code, message}`. El caso 503 no incluye resultados por cuenta;
no implica que se hayan revertido las cuentas previamente confirmadas.

El recorrido termina dentro de la petición y no crea tareas en segundo plano.

### Actualización desde la vista de carpetas

`FolderService.synchronize` reutiliza `ApiClient.post` y envía el JWT a
`POST /sync`, sin identificadores de usuario o cuenta. Usa un timeout específico
de diez minutos para no heredar los diez segundos de las consultas normales.
Ese límite es una espera del cliente, no una garantía de duración del recorrido
remoto. No realiza reintentos automáticos.

`SyncResult` valida la respuesta tipada, incluidas sus cuentas, contadores,
fechas y advertencias. Distingue los resultados 200 completos o parciales del
fallo total 502 y rechaza respuestas incoherentes con su código HTTP.

`FoldersScreen` separa la sincronización de la recarga del catálogo. Solo el
botón Actualizar inicia `POST /sync`; abrir carpetas, regresar a una antecesora
y reintentar una lectura consultan el catálogo. Crear o eliminar una carpeta
mantiene sus operaciones existentes y recarga después el catálogo sin iniciar
sincronización. Tras una sincronización, la ruta visible recarga los hijos de su
mismo UUID de carpeta; la raíz mantiene `folder_id = NULL`.

La pantalla conserva el último listado completo en memoria durante las esperas
y cuando falla una recarga. La carga inicial se distingue de las siguientes
para poder mostrar progreso sin ocultar archivos y carpetas. El botón de
reintento de lectura no ejecuta sincronización. Tras 503, timeout o pérdida de
conexión también se intenta recargar PostgreSQL, porque el servidor puede haber
confirmado algunas cuentas. El 401 solicita autenticación y no intenta leer con
la sesión invalidada.

Un `ChangeNotifier` privado, propiedad de la primera pantalla de carpetas, se
comparte con sus descendientes. Conserva el resultado y evita peticiones
simultáneas incluso al volver atrás durante la espera. Al finalizar, la ruta
visible recibe el resultado y recarga; al cerrar toda la vista se descartan las
notificaciones posteriores. Este estado no es global ni persiste al cerrar la
vista o la aplicación. No se agregan bibliotecas de gestión de estado.

Tras un resultado exitoso, la pantalla muestra «Sincronización completa»
centrado durante dos segundos, sin mostrar una fecha permanente. Los fallos
de cuentas se indican como sincronización parcial; una advertencia de capacidad
se muestra por separado. Las advertencias y errores permanecen visibles.

Cada archivo de `FoldersScreen` dispone de descarga y eliminación. La eliminación
reutiliza `DeleteFileDialog` y `FolderService.deleteUnifiedFile`: la pantalla
gestiona confirmación, progreso y errores; el servicio conserva la petición
autenticada a `DELETE /files` con cuenta, identidad y ruta remotas. Mientras se
confirma o ejecuta, se bloquean las acciones de la pantalla que podrían competir.
Solo tras recibir éxito se recarga el catálogo de la misma ubicación, sin iniciar
sincronización. Si falla la eliminación, se conserva la fila y no se reintenta
automáticamente. Si falla la lectura posterior, se muestra el listado anterior
con la advertencia y su reintento habitual.

### Navegación con migas de pan

La entrada habitual a `FoldersScreen` comienza en la raíz. Al abrir una carpeta,
la pantalla descendiente recibe una lista inmutable de sus antecesores: cada
entrada conserva el objeto `Folder` y su `ModalRoute`; la raíz se representa
con una carpeta nula. No se deducen identificadores separando `materializedPath`
ni se realizan peticiones adicionales para construir la barra.

Debajo del título se muestra `Inicio > Trabajo > Informes`, con botones para
los antecesores y una etiqueta para la ubicación actual. La barra se desplaza
horizontalmente y muestra inicialmente el extremo de la carpeta actual. Las
filas de carpetas dejan de mostrar la ruta materializada; el modelo conserva
ese campo para los otros usos existentes.

Al pulsar un antecesor, `Navigator.popUntil` regresa a su ruta existente. El
control de visibilidad evita que las pantallas intermedias recarguen el catálogo
al completar sus esperas de navegación: solo recarga la ruta que queda visible.
El botón Atrás sigue usando la misma pila y el estado compartido de
sincronización conserva su ciclo de vida. Las migas respetan el bloqueo de
acciones existente durante cargas, diálogos, descargas, borrados y
sincronización; permanecen disponibles tras un fallo de lectura.

Esta cadena representa el recorrido iniciado en la raíz. No incorpora apertura
por enlaces directos a carpetas arbitrarias ni resolución de antecesores desde
el backend.

`FoldersScreen` es la única interfaz móvil para explorar carpetas y archivos.
Reúne navegación sobre el catálogo, sincronización manual, descarga y eliminación.
Se retiraron `UnifiedFilesScreen`, su acceso y `FolderService.listUnifiedFiles`.
El cliente Android ya no consulta `GET /files/unified`; ese endpoint permanece
disponible en el backend. Las operaciones `downloadUnifiedFile` y
`deleteUnifiedFile` atienden los archivos del catálogo desde `FoldersScreen`.

`GET /files` incluye `modified_at` en formato ISO 8601, obtenido del campo
existente `Files.uploaded_at`. La reconciliación guarda en ese campo la fecha
de modificación remota (`ModTime`), mientras que una subida nueva conserva
inicialmente la fecha de subida hasta su siguiente sincronización. No se usa
`updated_at`, que indica una actualización del registro local. La interfaz
muestra tamaño y fecha juntos, incluso durante la descarga; presenta la fecha
en la zona horaria del teléfono como `DD/MM/AAAA`, con Lato. Si una respuesta
anterior no incluye la fecha o contiene un valor ilegible, muestra «Fecha no
disponible» y conserva las acciones sobre el archivo. Consultar el listado no
inicia peticiones adicionales a Drive.

### Cancelación de descargas en Android

`FileOperationsController` posee una señal `DownloadCancellation` por descarga.
El explorador y su búsqueda comparten ese controlador: volver de búsqueda no
cancela la operación, mientras que destruir su explorador propietario sí lo
hace. Mientras se cancela, el controlador ignora progresos tardíos y mantiene
el bloqueo hasta que el servicio termina de limpiar el archivo parcial. Antes
de abrir el resultado vuelve a comprobar la señal; cada reintento crea otra.

`FolderService.downloadUnifiedFile` propaga la señal a
`ApiClient.downloadToFile`. El cliente utiliza `http.AbortableRequest`, ya
disponible en la dependencia instalada, para interrumpir solo esa petición,
tanto al esperar cabeceras como al recibir el cuerpo. No cierra el cliente
HTTP compartido ni invalida la sesión al cancelar.

La escritura se realiza por bloques en un subdirectorio temporal junto al
destino. Solo después de completar la transferencia y comprobar la señal se
renombra el parcial a su nombre final. Así, cancelar o perder la conexión
conserva una descarga anterior con ese nombre; el coste es mantener ambos
archivos mientras llega el nuevo. El bloque `finally` limpia el subdirectorio
temporal antes de liberar la operación para reintentar.

Este mecanismo cancela el tramo HTTP entre Android y el backend. El endpoint
actual prepara primero el archivo mediante `prepare_download` y Rclone y luego
lo devuelve con `FileResponse`; desconectar el teléfono no transmite una orden
de cancelación a esa preparación. Interrumpir también la copia de Drive al
servidor requeriría gestionar el trabajo de Rclone y su ciclo de vida en el
backend; ese cambio no forma parte de esta integración móvil.

## Referencias

- [Scopes de Google Drive API](https://developers.google.com/workspace/drive/api/guides/api-specific-auth)
- [Configuración técnica de Google Drive](../tecnico/configuracion-google-drive.md)
