# Modelo de datos

## Diagrama

![Modelo de datos](./diagramas/modelo-datos.png)

## Fuente editable

El modelo editable en DrawDB está disponible aquí:

[Abrir modelo en DrawDB](https://www.drawdb.app/editor?shareId=360131a79a704fba119a320eddddb02a)

## Fuente técnica

El esquema SQL versionado está en:

[database/schema.sql](../../database/schema.sql)

## Descripción general

Este modelo almacena usuarios, cuentas de Google Drive vinculadas, carpetas virtuales y metadatos de archivos.

## Entidades principales

### users

Representa a los usuarios registrados en NubaOne.

### cloud_accounts

Representa las cuentas de Google Drive vinculadas por cada usuario.

### folders

Representa la estructura virtual de carpetas dentro de NubaOne.

### files

Representa los archivos visibles en la nube unificada y su ubicación real en el proveedor externo.

### FileOrganization

Recuerdo de clasificación de archivos al desvincular una cuenta. Su clave es
usuario, proveedor, cuenta remota y archivo remoto. Conserva la carpeta virtual
y el indicador de clasificación, sin credenciales ni contenido. Sobrevive a la
baja de `Clouds` y se consume al vincular y sincronizar correctamente la misma
cuenta para el mismo usuario. El borrado del usuario o de la carpeta referenciada
elimina el recuerdo por cascada. Véase la migración 006.
