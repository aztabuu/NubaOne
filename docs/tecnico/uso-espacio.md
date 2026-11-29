# Visualización del uso de espacio (HU-05)

La pantalla **Cuentas vinculadas** y su detalle consultan cuotas actuales mediante
`GET /storage`, autenticado con el JWT de NubaOne. Las cifras de ejemplo del
prototipo se sustituyen por bytes obtenidos con `StorageService` y
`RcloneService.about`, sin cambiar la selección del destino de las subidas.

## Qué se muestra

- Uso, capacidad, porcentaje y espacio disponible por cuenta.
- Total unificado, calculado sumando bytes de las cuentas con uso y límite
  conocidos. El porcentaje global es `suma(uso) / suma(capacidad)`, no el
  promedio de porcentajes individuales.
- Actualización al cargar las cuentas, después de vincular o desvincular y con
  **Actualizar espacio**, tanto en el resumen como en el detalle. Las cuentas
  siguen visibles mientras se consultan sus cuotas.
- El uso es la cuota compartida de Google: Drive más otros servicios como Gmail
  y Google Fotos. Se reutiliza la normalización documentada en
  [balanceo de cuentas](./balanceo-cuentas.md); no se vuelve a sumar la papelera.

## Contrato y casos sin cuota

Cada elemento de `accounts` contiene `account_id`, `storage_used_bytes`,
`storage_limit_bytes` y `storage_available_bytes`.

Si una cuenta requiere atención o falla su consulta, sus valores son `null` y la
app muestra **Uso de espacio no disponible**, sin sustituirlos por cero. Si se
conoce el uso pero el proveedor no informa un límite, se muestra ese uso junto a
**Capacidad no informada**, sin porcentaje ni barra. Las demás cuentas continúan
funcionando.

`totals` devuelve los tres campos en bytes y los contadores `accounts_included`
y `total_accounts`. Solo se suman cuentas con uso y límite conocidos. Cuando
faltan cuentas, el resumen se identifica como **parcial** e indica cuántas
incluye; si ninguna tiene cuota completa, muestra **Espacio no disponible**.
Un fallo general permite reintentar sin ocultar la lista de cuentas. Un 401
invalida la sesión, igual que en las demás consultas autenticadas.

El uso superior al límite se conserva. El espacio libre de cada cuenta se
limita a cero y luego se suma, porque el exceso de una cuenta no consume el
espacio libre de otra. Solo la longitud visual de las barras se limita al 100 %.
Una capacidad de cero no produce divisiones por cero.

La interfaz usa unidades decimales: 1 KB = 1.000 bytes y 1 GB = 1.000.000.000
bytes. La consulta no guarda cuotas antiguas ni cambia el catálogo de archivos;
solo renueva las credenciales cuando el flujo OAuth existente lo requiere.

Los criterios obligatorios de HU-05 son las cifras por cuenta y el total
agregado. El tratamiento explícito de datos parciales, los reintentos y las
unidades indicadas son decisiones de ingeniería para no presentar cifras
engañosas.

## Verificación

```sh
docker compose up --build -d
docker compose exec -T backend python -m unittest discover -s tests -p 'test_storage*.py' -q
curl --fail http://localhost:8000/health
cd mobile
flutter analyze
flutter test
```

Las pruebas cubren autenticación, aislamiento de usuario, fallos por cuenta,
sumas con capacidades distintas, límites desconocidos o cero, exceso de cuota,
actualización y texto grande. Las cuotas simuladas de las pruebas no sustituyen
la comprobación con cuentas reales de Google.

Para probar visualmente los escenarios sin OAuth, usa la
[demostración aislada de espacio](./demostracion-espacio.md).
