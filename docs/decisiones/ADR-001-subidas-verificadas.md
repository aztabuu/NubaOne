# ADR-001: Subidas verificadas mediante staging y diario persistente

**Tareas relacionadas:** 4 (subida de archivos) y 5 (balanceo equitativo),
solicitadas por Nikolaj. No se recibió un enlace a una issue.

## Contexto

HU-02 exige que el usuario no elija una cuenta y HU-07 ordena por porcentaje usado
y espacio suficiente para el archivo completo. RNF-02 evita almacenamiento
permanente en el servidor y RNF-08 pide protegerse de transferencias incompletas.
Rclone y PostgreSQL no ofrecen una transacción distribuida conjunta.

Los remotos de Drive contienen credenciales efímeras. El endpoint RC
`operations/uploadfile` recibe `fs` por query string, lo que expondría esos tokens
en URLs. No se puede sustituir simplemente por campos del formulario multipart.

## Decisión

Utilizar un volumen temporal compartido entre backend y Rclone, `copyfile` con
parámetros JSON, staging privado de la aplicación, verificación de tamaño/MD5,
movimiento remoto y commit de metadatos. Un diario `Uploads` permite compensar
fallos y repetir una petición sin duplicar archivos. Un lock PostgreSQL por
usuario coordina transferencias y cambios de cuentas entre procesos.

## Reglas resultantes

- Comparar porcentajes con fracciones exactas, sin fragmentar archivos.
- Consultar cuota actual antes de cada selección y excluir cuentas inaccesibles.
- No inventar un porcentaje para cuotas desconocidas: usar destinos conocidos o
  informar 503. Es una política de ingeniería porque HU-07 no define ese caso.
- Guardar cada archivo en un directorio UUID propio para no sobrescribir nombres.
- Publicar metadatos únicamente después de verificar contenido y destino.
- Limpiar temporales al terminar y recuperar intentos huérfanos periódicamente.
- Confirmar limpieza antes de intentar otra cuenta; si el proveedor no responde,
  conservar el intento pendiente y excluir ese destino.
- No exponer tokens en URLs, respuestas ni logs.

El coste es una copia temporal adicional y una sola transferencia por usuario a
la vez. Usuarios diferentes pueden subir simultáneamente. Las restricciones de
cuota del proveedor y su demora de propagación se manejan como fallos externos;
no se promete atomicidad instantánea entre Drive y PostgreSQL.
