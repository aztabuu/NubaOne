# ADR-003: Reflejar la ruta virtual al publicar nuevas subidas

**Origen:** integración de `d6ca46e` y requisito funcional 16 de
`docs/producto/requerimientos.md`. No se recibió un enlace a una issue.

## Contexto

La ADR-002 publica los archivos nuevos en `NubaOne/<nombre>`. El requisito 16
pide generar la estructura virtual en Drive al subir un archivo. La misma
integración agrega movimientos virtuales: un archivo puede cambiar de carpeta
en el catálogo sin cambiar de ubicación física en Drive.

## Decisión

Las nuevas subidas se publican en `NubaOne/<ruta virtual>/<nombre>` de la cuenta
elegida. Una subida a la raíz mantiene `NubaOne/<nombre>`. Esta decisión amplía
solo la elección del directorio final de la ADR-002; conserva verificación,
identidad remota, protección contra sobrescrituras, balanceo y recuperación.

La ruta física refleja la organización en el momento de la subida. Mover o
renombrar una carpeta virtual actualiza PostgreSQL y sus rutas descendientes;
no reubica archivos existentes en Drive. Mover un archivo cambia su
clasificación, no su cuenta, identidad ni ruta remota.

## Reglas resultantes

- Los nombres ocupados se resuelven con sufijos dentro del directorio destino.
- `NubaOne/.uploads/` continúa reservado para staging. Se rechazan nuevas
  subidas a una carpeta virtual raíz llamada `.uploads` o a sus descendientes;
  el usuario puede renombrarla o elegir otra ubicación.
- Crear, renombrar, mover y eliminar carpetas utiliza el bloqueo por usuario
  compartido con las subidas, evitando publicar con rutas virtuales intermedias.
- La eliminación de una carpeta virtual procesa únicamente los archivos que
  pertenecen a su subárbol actual, comprobando sus identidades remotas. No se
  purga un directorio físico deducido del nombre de la carpeta virtual: podría
  contener archivos que ya fueron reclasificados fuera de ese subárbol.
- Se conservan los directorios físicos vacíos. Su existencia no reconstruye
  automáticamente carpetas virtuales ni clasificaciones.
- La recuperación elimina por identidad el archivo publicado. Solo los intentos
  antiguos sin identidad remota conservan la limpieza del directorio por UUID.

## Alternativas y costes

Mantener todas las subidas directamente en la raíz simplifica las rutas, pero
no cumple el requisito 16. Reflejar también cada movimiento y renombrado físico
exigiría coordinar operaciones parciales en varias cuentas y su recuperación.
Ese comportamiento queda fuera de esta integración. La solución adoptada
mantiene la organización independiente de la ubicación física, a cambio de que
ambas rutas puedan diferir después de un movimiento o renombrado virtual.
