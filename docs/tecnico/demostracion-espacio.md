# Probar el uso de espacio sin Google

Esta demostración permite revisar HU-05 mientras se completa el registro OAuth
del equipo. **No acredita la vinculación ni la consulta de cuentas reales.**

La APK **NubaOne Demo**, con identificador `cl.usm.nubaone.storage_demo`, puede
instalarse junto a NubaOne. Muestra siempre **DEMO · DATOS SIMULADOS**, no lee la
sesión real y permite seleccionar escenarios en la parte superior. Utiliza las
mismas pantallas, `AccountService`, modelos y componentes del fix.

El servidor de prueba escucha en `localhost:8001`, separado del backend normal
en el puerto 8000. Reutiliza `GET /storage`, `StorageService.usage` y
`RcloneService.about`. Solo sustituye la identidad, las cuentas y las respuestas
del transporte hacia Rclone. Usa datos en memoria, sin consultas ni escrituras
en PostgreSQL y sin conexiones a Google. El marcador `storage-demo` es exclusivo
de esta API de prueba y no es una credencial de la API normal. La demostración
no ofrece operaciones reales de vinculación, desvinculación o archivos.

## Casos comprobables

| Escenario | Resultado esperado |
|---|---|
| Uso normal | 17 GB usados de 30 GB; 13 GB libres. Personal: 13/15 GB; trabajo: 4/15 GB. |
| Uso actualizado | 19 GB usados de 30 GB; 11 GB libres. |
| Cuenta inaccesible | Uso de trabajo no disponible; total parcial de 13/15 GB que incluye 1 de 2 cuentas. |
| Límite desconocido | Trabajo muestra 4 GB usados sin porcentaje; total parcial. |
| Cuota superada | Personal muestra 16/15 GB y 106,67 %; barra completa y 0 B libres. |
| Capacidad cero | Personal muestra 0 B de 0 B, sin dividir por cero. |
| Fallo temporal y reintento | Primera consulta falla; **Reintentar** obtiene el uso normal. |
| Sin cuentas | Se muestra el estado vacío. |

El caso normal entrega a Rclone 1 GB de Drive y 12 GB de otros servicios para la
cuenta personal: los 13 GB prueban que se incluye la cuota compartida. También
incluye un campo `trashed`, que no debe sumarse nuevamente. Las cifras se
expresan en unidades decimales, como la interfaz del fix.

## Ejecutar en Windows y el emulador x86-64

Desde la raíz, con Docker Desktop iniciado:

```powershell
docker compose run --rm -d --no-deps --name nubaone-storage-demo --publish 127.0.0.1:8001:8001 backend uvicorn tools.storage_demo:app --host 0.0.0.0 --port 8001
cd mobile
flutter pub get
cd android
.\gradlew.bat --init-script '..\tool\storage_demo.init.gradle' '-Ptarget=tool/storage_demo.dart' '-Ptarget-platform=android-x64' '-Pbuild-mode=debug' assembleDebug
cd ../..
adb -s emulator-5554 install -r mobile/build/app/outputs/apk/debug/app-debug.apk
adb -s emulator-5554 shell am start -n cl.usm.nubaone.storage_demo/cl.usm.nubaone.MainActivity
```

El script de inicio de Gradle cambia el identificador y la etiqueta solamente
durante esa invocación. Una compilación normal de `lib/main.dart` mantiene su
configuración y acceso habitual. La demo usa `http://10.0.2.2:8001`, dirección del
host desde Android Emulator.

Para cerrar únicamente esta demostración:

```powershell
adb -s emulator-5554 shell am force-stop cl.usm.nubaone.storage_demo
docker stop nubaone-storage-demo
```

El contenedor temporal se elimina al detenerlo. Las pruebas del servidor de
demostración se ejecutan con:

```powershell
docker compose exec -T backend python -m unittest discover -s tests -p 'test_storage*.py' -q
```
