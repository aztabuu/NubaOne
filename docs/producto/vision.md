# Documento de Visión del Proyecto — NubaOne

---

## 1. Resumen ejecutivo

Por motivos de estudio, trabajo o uso personal, muchas personas terminan utilizando múltiples servicios y cuentas de almacenamiento en la nube, lo que hace que sus archivos queden dispersos, sean difíciles de encontrar y de administrar. NubaOne reúne todo ese almacenamiento en un solo lugar, permitiendo guardar, buscar, descargar y organizar documentos como si pertenecieran a una única nube, sin que el usuario deba recordar dónde está almacenado cada archivo.

## 2. Descripción del problema

Los usuarios que combinan distintos servicios de almacenamiento en la nube (por ejemplo, Google Drive, OneDrive o Dropbox) pierden la visión de conjunto de su información: no siempre recuerdan en qué cuenta guardaron cada archivo, deben abrir varias aplicaciones para buscar un mismo documento y con frecuencia terminan usando solo una de sus cuentas hasta que se queda sin espacio, aunque otras cuentas conectadas todavía tengan capacidad disponible. Esta fragmentación genera pérdida de tiempo, duplicidad de esfuerzo y una experiencia de usuario poco eficiente.

## 3. Propuesta de solución

NubaOne es una aplicación móvil que centraliza la administración de archivos almacenados en múltiples cuentas de un mismo servicio de almacenamiento en la nube, presentándolos al usuario como un único espacio organizado y fácil de utilizar. El sistema actúa como intermediario durante las transferencias de archivos y distribuye automáticamente el contenido entre las cuentas conectadas según el espacio disponible en cada una, sin conservar copias permanentes en el servidor.

## 4. Objetivos

### 4.1 Objetivo general

Desarrollar una aplicación móvil que permita centralizar y administrar archivos almacenados en múltiples cuentas de almacenamiento en la nube, presentándolos al usuario como un único espacio organizado y fácil de utilizar.

### 4.2 Objetivos específicos

- Permitir al usuario visualizar sus archivos desde una interfaz unificada.
- Facilitar la subida, descarga y eliminación de archivos.
- Distribuir automáticamente los archivos entre los almacenamientos disponibles.
- Mostrar el espacio utilizado y disponible en cada almacenamiento conectado.
- Registrar la ubicación de cada archivo para permitir su recuperación.
- Reducir el tiempo y la dificultad de buscar documentos dispersos entre distintas nubes.
- Ofrecer una experiencia simple para personas que utilizan múltiples almacenamientos.
- Garantizar que los archivos sean transferidos hacia la nube seleccionada sin quedar almacenados permanentemente en el servidor.

## 5. Usuarios objetivo

El producto está dirigido a personas que utilizan múltiples cuentas de almacenamiento en la nube —ya sea por motivos de estudio, trabajo o uso personal— y que necesitan una forma más simple de encontrar y administrar sus archivos sin tener que recordar en qué servicio guardaron cada documento.

## 6. Alcance del proyecto

La aplicación permitirá reunir y administrar, desde una sola interfaz, los archivos propios ubicados en "Mi unidad" de cada cuenta de Google Drive vinculada. El usuario no deberá mover ni preparar sus archivos antes de conectar una cuenta. Podrá subir, visualizar, descargar y eliminar archivos, mientras el sistema decidirá automáticamente en qué cuenta guardar las nuevas subidas según el espacio disponible. El servidor actuará únicamente como intermediario durante las transferencias y no conservará copias permanentes de los archivos.

### 6.1 Dentro y fuera del alcance

| Incluido en el alcance | Fuera del alcance |
|---|---|
| Visualización unificada de los archivos propios de "Mi unidad" en cada cuenta conectada | Elementos de "Compartido conmigo" |
| Subida, descarga y eliminación de archivos | Sincronización automática en segundo plano (la sincronización es bajo demanda, ver HU-09) |
| Distribución automática de archivos entre cuentas de Google Drive según espacio disponible | Uso sin conexión a internet |
| Registro de la ubicación real de cada archivo | Recuperación de archivos eliminados |
| Visualización del espacio usado y disponible por cuenta | Fragmentación de un mismo archivo entre varias cuentas |
| Vinculación de múltiples cuentas de Google Drive por usuario | Soporte para proveedores distintos a Google Drive (OneDrive, Dropbox, etc.) |
| El servidor solo como intermediario, sin almacenamiento permanente | Conexión libre de proveedores no soportados desde la aplicación |
| Detección de archivos agregados manualmente en "Mi unidad" | Unidades compartidas, accesos directos y archivos que no pertenecen al usuario autenticado |
| Uso de `/NubaOne/` como destino remoto para los archivos subidos desde la aplicación | Secciones especiales de Drive como "Computadoras" y datos privados de aplicaciones |
| Descarga de documentos Google mediante formatos de exportación predeterminados | Tipos de Google Workspace que no admiten exportación mediante Rclone |
| | Edición de documentos dentro de la aplicación |
| | Compartir archivos o generar enlaces públicos de acceso |

### 6.2 Integración con Google Drive

- NubaOne solicitará el scope OAuth `https://www.googleapis.com/auth/drive` para detectar y administrar los archivos propios de "Mi unidad" de cada cuenta vinculada.
- Al vincular una cuenta, sus archivos existentes se incorporarán al catálogo sin que el usuario tenga que moverlos. Los archivos que todavía no tengan una organización virtual en NubaOne aparecerán como "no clasificados".
- Las nuevas subidas realizadas desde NubaOne se almacenarán dentro de una carpeta `/NubaOne/` en la cuenta seleccionada. Esta carpeta será un destino de subida, no el límite de la sincronización.
- Las unidades compartidas, los elementos de "Compartido conmigo", los accesos directos y los archivos que no pertenezcan al usuario autenticado no formarán parte de la nube unificada.
- Los documentos nativos de Google se descargarán utilizando los formatos predeterminados de Rclone: DOCX para Documentos, XLSX para Hojas de cálculo, PPTX para Presentaciones y SVG para Dibujos.

El detalle técnico de esta integración se encuentra en [Integración con Google Drive](../arquitectura/integracion-google-drive.md).
