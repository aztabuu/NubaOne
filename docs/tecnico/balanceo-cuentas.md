# Balanceo automático de cuentas

El selector `AllocationService` implementa la decisión de HU-07: elige la cuenta
activa con menor proporción `espacio usado / capacidad` entre las que pueden
guardar el archivo completo. Si ninguna tiene espacio, informa un error. No suma
espacios de varias cuentas ni fragmenta archivos.

El endpoint `POST /files` obtiene capacidades actuales mediante `StorageService`
y Rclone, limita las cuentas al usuario autenticado y utiliza el selector dentro
de un lock PostgreSQL por usuario. Cada nueva transferencia vuelve a comprobar
las cuotas. Una cuenta que no responde se excluye de esa selección. Un fallo de
transferencia permite probar la siguiente cuenta después de limpiar el intento.

La selección manual es opcional: `account_id` restringe la validación a esa
cuenta propia, sin fallback a otra cuenta. Se conserva el mismo cálculo de cuota
y se vuelve a comprobar el espacio disponible antes de transferir. El selector
móvil obtiene las cuentas y cuotas desde `GET /files/upload-options`.

## Cuota compartida de Google

`RcloneService.about` convierte la respuesta de `operations/about` en la cuota
que consume realmente la cuenta:

```text
uso total = used + other
porcentaje = uso total / total
espacio disponible = total - uso total
```

Para Google Drive, `used` solo contiene el consumo de Drive y `other` contiene
el consumo de los demás servicios que comparten la cuota, como Gmail y Google
Fotos. `trashed` ya forma parte de `used` y no se suma otra vez. La misma cuota
normalizada sirve para ordenar las cuentas y comprobar si cabe el archivo.

Antes se ignoraba `other`, por lo que una cuenta podía parecer menos ocupada o
tener más espacio disponible del real. Ejemplo previo a subir un archivo:

| Cuenta | Drive | Otros servicios | Capacidad | Porcentaje real |
|---|---:|---:|---:|---:|
| A | 1 GB | 12 GB | 15 GB | 86,67 % |
| B | 4 GB | 0 GB | 15 GB | 26,67 % |

Un archivo de 100 MB debe ir a **B**. Mirar solo Drive habría elegido A.

Se mantienen las respuestas sin `other` como consumo adicional cero, dado que
es un campo opcional de Rclone. Si está presente, debe ser un entero no negativo;
una cuota inválida excluye esa cuenta del intento. Un uso superior al límite se
conserva para que el selector detecte la falta de espacio. La ausencia de `total`
sigue indicando una capacidad desconocida.

Referencias: [implementación de cuota de Google Drive en Rclone](https://github.com/rclone/rclone/blob/v1.75.2/backend/drive/drive.go#L2891-L2899)
y [campos de cuota de la API de Google](https://developers.google.com/workspace/drive/api/reference/rest/v3/about#storagequota).

## Decisiones de ingeniería

- Se comparan fracciones exactas con la biblioteca estándar para evitar errores
  de redondeo con capacidades grandes.
- En porcentajes iguales se desempata por ID de cuenta para obtener una decisión
  estable, sin depender del orden de la consulta.
- Las cuentas sin límite informado no reciben un porcentaje inventado. Se usan
  las cuentas con capacidad conocida; si no hay una elegible y alguna carece de
  límite, se informa que no pudo comprobarse la capacidad. Esto es una política
  de ingeniería: HU-07 no define cómo ordenar las cuentas sin cuota o ilimitadas.

## Verificación

```sh
docker compose exec -T backend python -m unittest discover -s tests -p test_allocation_service.py
docker compose exec -T backend python -m unittest discover -s tests -p test_upload_rclone_operations.py
docker compose exec -T -e RUN_UPLOAD_INTEGRATION=1 backend python -m unittest discover -s tests -q
```

Estas pruebas verifican el selector con capacidades simuladas. Las pruebas de
integración adicionales usan PostgreSQL y Rclone reales con destinos locales;
El flujo y sus límites se describen en
[arquitectura](../arquitectura/subida-archivos.md).
