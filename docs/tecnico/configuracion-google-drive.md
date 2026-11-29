# Configuración de Google Drive

NubaOne utiliza un único proyecto de Google Cloud para todo el equipo. Cada
integrante accede con su propia cuenta mediante IAM; no se comparte la contraseña
de la cuenta propietaria.

## Nuevo integrante

### 1. Solicitar estos datos

El responsable del proyecto debe entregarte:

- acceso IAM al proyecto de Google Cloud;
- `GOOGLE_CLIENT_ID` del cliente OAuth web;
- `GOOGLE_CLIENT_SECRET` del mismo cliente;
- autorización como usuario de prueba para las cuentas Drive que utilizarás.

El Client Secret debe enviarse mediante un canal privado. No necesitas una API
key, una cuenta de servicio ni otro proyecto de Google Cloud.

### 2. Registrar tu SHA-1

Desde la raíz del repositorio:

```bash
cd mobile
flutter pub get
flutter build apk --debug
cd android
./gradlew signingReport
cd ../..
```

Crea en **Google Auth Platform → Clients** un cliente de tipo **Android**:

```text
Paquete: cl.usm.nubaone
SHA-1: valor SHA1 de la variante debug
```

Cada clave de desarrollo con un SHA-1 distinto necesita su propio cliente
Android dentro del mismo proyecto.

### 3. Completar `.env`

Usa las credenciales del cliente web compartido:

```dotenv
GOOGLE_CLIENT_ID=cliente-web.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=secreto-del-cliente-web
```

No uses el Client ID Android en `GOOGLE_CLIENT_ID` y no agregues comillas.

### 4. Comprobar el acceso

```bash
make up
curl --fail http://localhost:8000/health
make mobile-run
```

Si Google falla después de seleccionar una cuenta, revisa:

- que la cuenta esté autorizada como usuario de prueba;
- que el paquete sea `cl.usm.nubaone`;
- que el SHA-1 registrado sea el de tu compilación;
- que `GOOGLE_CLIENT_ID` corresponda al cliente web.

## Configuración inicial del proyecto

Esta sección solo corresponde a la primera persona que prepara Google Cloud:

1. Crear el proyecto y habilitar **Google Drive API**.
2. Agregar a los integrantes desde **IAM y administración → IAM**.
3. Configurar **Google Auth Platform**:
   - Branding;
   - audiencia External;
   - usuarios de prueba;
   - scope `https://www.googleapis.com/auth/drive`.
4. Crear un cliente OAuth de tipo **Web application**.
5. Compartir de forma privada su Client ID y Client Secret.

Aunque todos tengan el mismo nivel de permisos, deben usar cuentas individuales
de Google para conservar trazabilidad y poder revocar un acceso sin afectar al
resto.

## Qué se comparte

| Compartido por el equipo | Generado por cada integrante |
|---|---|
| Proyecto de Google Cloud | SHA-1 y cliente OAuth Android |
| Cliente ID y secreto OAuth web | `POSTGRES_PASSWORD` |
| Configuración de consentimiento | `SECRET_KEY` |
| Paquete `cl.usm.nubaone` | `TOKEN_ENCRYPTION_KEY` |
| | `RCLONE_RC_PASSWORD` |

Nunca se comparten contraseñas de cuentas Google, archivos `.env` completos ni
tokens de las cuentas Drive vinculadas.

## Configuración de Rclone

El backend construye un remoto temporal por cuenta con:

| Opción | Valor |
|---|---|
| `scope` | `drive` |
| `root_folder_id` | Sin configurar |
| `team_drive` | Sin configurar |
| `shared_with_me` | `false` |
| `auth_owner_only` | `true` |
| `skip_shortcuts` | `true` |
| `use_trash` | `true` |
| `export_formats` | `docx,xlsx,pptx,svg` |

No se mantiene un archivo `rclone.conf` con tokens de usuario. La sincronización
recorre los archivos propios y compatibles de toda “Mi unidad”. La carpeta
`/NubaOne/` es el destino de las nuevas subidas.

## Referencias

- [Administrar acceso mediante IAM](https://cloud.google.com/iam/docs/granting-changing-revoking-access)
- [Configurar el consentimiento OAuth](https://developers.google.com/workspace/guides/configure-oauth-consent)
- [Autenticación Android y SHA-1](https://developers.google.com/android/guides/client-auth)
- [Integración Android de `google_sign_in`](https://pub.dev/packages/google_sign_in_android)
- [Configuración de Google Drive en Rclone](https://rclone.org/drive/)
