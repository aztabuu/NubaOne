# NubaOne — Contexto de Diseño UI

> **Documento normativo de diseño**
>
> Este archivo debe utilizarse como contexto obligatorio para cualquier tarea de diseño o implementación de interfaz de NubaOne.
> Las especificaciones aquí definidas deben seguirse **estrictamente**. No se deben sustituir colores, tipografías, sistema de diseño ni criterios visuales sin una decisión explícita del equipo.

---

## 1. Sistema de diseño

NubaOne utiliza **Material Design 3 (Material 3)** como sistema de diseño principal.

Toda la interfaz debe respetar los patrones, componentes, jerarquías visuales, estados y criterios de interacción propios de Material Design 3.

### Reglas obligatorias

- Utilizar componentes compatibles con **Material Design 3**.
- Mantener una interfaz limpia, moderna y consistente.
- Priorizar legibilidad, jerarquía visual y claridad de interacción.
- Evitar estilos visuales que contradigan Material 3.
- Evitar introducir componentes visuales personalizados si existe un componente equivalente en Material 3.
- Mantener consistencia entre pantallas, estados y componentes.
- Los componentes deben contemplar, cuando corresponda:
  - estado normal;
  - hover;
  - focus;
  - pressed;
  - disabled;
  - selected;
  - loading;
  - error.

---

## 2. Paleta de colores

La identidad visual de NubaOne se basa en los siguientes colores.

| Rol | Color | Hex |
|---|---|---|
| Primario oscuro | Índigo oscuro | `#303F9F` |
| Primario | Índigo | `#3F51B5` |
| Acento | Azul | `#448AFF` |

### 2.1. Primario oscuro — `#303F9F`

Debe utilizarse principalmente para:

- elementos estructurales con mayor peso visual;
- AppBar o encabezados cuando sea necesario;
- estados seleccionados oscuros;
- variantes oscuras de elementos de identidad;
- superficies o elementos donde se requiera reforzar jerarquía.

No debe utilizarse indiscriminadamente en toda la interfaz para evitar una apariencia visual excesivamente pesada.

### 2.2. Primario — `#3F51B5`

Es el color principal de identidad de NubaOne.

Debe utilizarse principalmente para:

- botones principales;
- acciones primarias;
- elementos de identidad;
- elementos seleccionados;
- íconos destacados;
- componentes interactivos principales;
- elementos predominantes del logo.

### 2.3. Acento — `#448AFF`

Debe utilizarse de forma controlada para destacar elementos específicos.

Usos recomendados:

- Floating Action Button;
- indicadores activos;
- detalles del logo;
- íconos de énfasis;
- enlaces;
- pequeños elementos de atención;
- acciones secundarias destacadas.

No debe utilizarse como color predominante de toda la interfaz.

---

## 5. Tipografía

NubaOne utiliza dos familias tipográficas con funciones claramente diferenciadas.

### 5.1. Poppins

**Uso obligatorio para titulares y elementos de jerarquía visual.**

Debe utilizarse en:

- títulos de pantalla;
- encabezados;
- títulos de secciones;
- nombres de módulos;
- textos destacados;
- elementos principales de navegación cuando corresponda.

Objetivo visual:

- identidad;
- claridad;
- jerarquía;
- modernidad.

### 5.2. Lato

**Uso obligatorio para información técnica y datos asociados a archivos.**

Debe utilizarse en:

- tamaño de archivo;
- fecha de modificación;
- tipo de archivo;
- metadatos;
- información técnica;
- datos secundarios asociados a documentos;
- listados donde se priorice lectura rápida de información.

Objetivo visual:

- legibilidad;
- claridad;
- lectura eficiente de datos.

### 5.3. Regla de uso

No intercambiar arbitrariamente ambas tipografías.

- **Poppins = títulos y jerarquía**
- **Lato = datos técnicos e información de archivos**

---

## 6. Integración con las barras de Android

La aplicación utiliza presentación de borde a borde (`edge-to-edge`), con
iconos oscuros del sistema sobre el tema claro. La navegación por gestos es
transparente y se conserva la protección nativa de contraste para la navegación
de tres botones, que puede añadir una capa translúcida.

Los listados de archivos y cuentas se dibujan detrás de la barra inferior.
El espacio de seguridad se incorpora al final del contenido desplazable para
que la última fila y sus acciones puedan quedar completamente visibles.
Los botones flotantes permanecen por encima de los controles del sistema;
los estados vacíos, errores y formularios conservan el espacio necesario para
su lectura e interacción.

Referencias oficiales:

- [Diseño de borde a borde en Android](https://developer.android.com/design/ui/mobile/guides/layout-and-content/edge-to-edge).
- [Protección de las barras y contenido desplazable](https://developer.android.com/develop/ui/views/layout/edge-to-edge#system-bar-protection).

---

## 7. Alcance actual de la interfaz

`make mobile-run` ejecuta la app normal desde `lib/main.dart` en el teléfono
Android conectado. Se retiran `MOBILE_TARGET`, `MOBILE_VIEW`, la entrada
`design_preview.dart` y el catálogo de revisión independiente. La app utiliza sus
flujos reales de acceso, registro, vinculación, exploración, creación,
eliminación y transferencia; se retiran sus copias de demostración y los modos
de ejemplo de esas pantallas.

Las vistas **19, 30, 43, 33, 35, 38, 39, 40, 41, 56, 66, 71, 81, 82, 83 y 84**
se retiran de Figma y sus representaciones locales quedan eliminadas. Se
posponen recuperación/cambio de contraseña (RNF-04) y los casos simulados de
diagnóstico y errores de cuenta o subida. El diagnóstico móvil también pierde
su pantalla, modelo y servicio exclusivos. La comprobación `/health` del
backend y el manejo de errores de las operaciones reales se conservan.

En Cuentas, tanto vacías como vinculadas, los tres puntos abren una hoja inferior
con la única acción **Cerrar sesión**, conectada al cierre existente. Volver o
cerrar la hoja conserva la sesión. La recuperación de contraseña deja de tener
un acceso en el inicio de sesión.

En [Figma](https://www.figma.com/design/eHZEGXs7UOv7vOvHyjJuGg?node-id=2-5171)
quedan **68 vistas y estados**, con la nueva
[86 · Opciones de cuenta](https://www.figma.com/design/eHZEGXs7UOv7vOvHyjJuGg?node-id=268-7713).
Los identificadores existentes se conservan. Los enlaces a los selectores
retirados continúan en el estado contextual de subida; la vista 61 sigue como
referencia externa del selector Android en Semestre 2. En la app, todas las
subidas utilizan el selector nativo del teléfono. Los enlaces a los demás
estados retirados se eliminan o vuelven al contexto vigente. La guía de Figma
refleja el alcance actualizado.

### Funciones integradas

Los flujos descritos a continuación utilizan las operaciones reales de la app.
La cancelación de descargas deja de mostrarse como prototipo. La validación
conjunta en el teléfono Android físico sigue pendiente; los requisitos
funcionales conservan su estado de entrega en
[requerimientos.md](../producto/requerimientos.md).

La búsqueda por nombre consulta el catálogo del usuario y comparte las opciones
de ordenación con el explorador: nombre A–Z, Z–A, recientes y antiguos, con
carpetas antes que archivos y fechas desconocidas al final. El renombrado de
archivos y carpetas utiliza la hoja compartida y guarda mediante el backend.
Los resultados de búsqueda y el explorador comparten la fila de archivo,
los metadatos y el menú de acciones. Tocar el archivo inicia su descarga;
el detalle se abre desde el menú. La descarga conserva su progreso al volver
de búsqueda al explorador. Renombrar, eliminar o mover desde búsqueda actualiza
la consulta y el listado de origen después de confirmar la operación.
El detalle muestra `S/I` como ubicación virtual de un resultado global cuando
la búsqueda no proporciona esa ruta; la ruta remota no se presenta como si
fuera una ubicación virtual. El renombrado conserva abierto el detalle y
actualiza el nombre y la ruta utilizados por sus acciones posteriores.

El movimiento permite recorrer y filtrar destinos reales, navegar por sus
migas y elegir una carpeta o la raíz. Deshabilita la propia carpeta que se mueve;
el backend valida también los ciclos y la pertenencia del destino.
El selector manual de cuenta de subida muestra
cuentas y capacidades reales; el backend valida la elección y conserva el
balanceo automático cuando no se elige una cuenta.

La descarga puede cancelarse desde su fila, tanto en búsqueda como en el
explorador, incluso antes del primer progreso. Al solicitarlo se muestra
«Cancelando descarga…» y se mantienen bloqueadas las otras operaciones hasta
terminar la limpieza del parcial. Después se muestra «Descarga cancelada.» y
se permite reintentar. Un resultado tardío de una descarga cancelada no abre
el archivo. Volver de búsqueda al explorador conserva la descarga; desmontar
la pantalla que posee la operación la cancela. La cancelación deja de estar
disponible cuando el archivo ya se entregó para abrirlo en otra aplicación.

### Cuotas de almacenamiento conectadas

Las tarjetas, el resumen de espacio unificado y el detalle de cuenta usan las
cuotas actuales de `GET /storage` (HU-05) y ya no se identifican como prototipo.
Conservan los componentes Material 3 y la identidad visual existente. Distinguen
carga, consulta fallida, cuota desconocida y total parcial; ofrecen actualización
manual y no muestran cifras locales como si fueran datos reales. El contrato y
las unidades se describen en [uso de espacio](../tecnico/uso-espacio.md).
