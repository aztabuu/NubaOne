# Diagrama de flujo — NubaOne

Archivo editable: [nubaone-diagrama-flujo.drawio](./nubaone-diagrama-flujo.drawio).

## Cómo abrirlo

Abre la aplicación de escritorio de draw.io o https://app.diagrams.net/ y abre/importa el archivo `.drawio` desde tu dispositivo. Las tres páginas se seleccionan con las pestañas inferiores. Puedes exportar cada página como PDF, PNG o SVG desde draw.io para incluirla en la entrega.

## Contenido

1. **Flujo general:** apertura, conexión a internet, vinculación de Google Drive, sincronización bajo demanda, vista unificada y selección de operaciones.
2. **Subida y distribución automática:** consulta de capacidad, elección de la cuenta elegible con menor porcentaje de uso, transferencia y registro de ubicación.
3. **Descarga y eliminación:** recuperación del archivo desde su cuenta real, exportación de documentos Google y eliminación hacia la papelera de Drive.

Los conectores **A** representan un retorno a la vista unificada de la primera página. Los rectángulos con doble borde representan subflujos; los rombos, decisiones; los óvalos, inicio o final. Cada operación puede ejecutarse nuevamente desde la vista unificada.

## Fuentes y decisiones de modelado

Se utilizaron la [visión del repositorio](../producto/vision.md) y las [historias de usuario](../producto/historias-usuario.md), especialmente HU-01 a HU-09 y HU-14. Estas fuentes detallan aspectos que no aparecen en el texto resumido de la visión: selección por menor porcentaje de uso, destino `/NubaOne/`, archivos propios de “Mi unidad”, exportación y uso de la papelera.

- Es un flujo funcional propuesto, no una certificación del comportamiento implementado.
- La confirmación antes de eliminar y los caminos generales de error/reintento son propuestas de interacción; no nuevos requisitos aprobados.
- No se inventa un flujo de registro o inicio de sesión de NubaOne: las fuentes consultadas describen autorización de cuentas de Google Drive, no la autenticación propia de la app.
- La sincronización ocurre al abrir, vincular o actualizar; no es un proceso automático en segundo plano. Los fallos de cuenta deben informarse y no tratarse como una actualización exitosa.
- Para mantenerlo legible, no se desarrollan los flujos auxiliares de carpetas, renombrado, movimiento virtual, desvinculación y eliminación de carpetas (HU-10 a HU-13 y HU-16). El diagrama no pretende sustituir el conjunto completo de historias.
- No se define desempate entre cuentas con igual porcentaje de uso ni una política detallada de reintentos o recuperación de transferencias parciales. Son decisiones pendientes.
- Se almacena la ubicación y los metadatos, no una copia permanente del contenido en el servidor. No hay fragmentación de un archivo entre cuentas.

## Guion breve para presentar

“El usuario abre NubaOne y conecta sus cuentas de Google Drive. La aplicación consulta sus archivos y capacidad y los muestra en una vista unificada. Al subir un archivo, el sistema elige automáticamente la cuenta con menor porcentaje de uso entre las que pueden alojarlo completo. El servidor intermedia la transferencia y registra dónde quedó el archivo, sin conservar una copia permanente. Para descargarlo o eliminarlo, utiliza esa ubicación real. La información se actualiza al abrir la aplicación o cuando el usuario lo solicita.”
