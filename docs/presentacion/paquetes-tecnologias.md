# Tecnologías y componentes requeridos

- WI-FI: Necesaria para autenticar cuentas y transferir, consultar o sincronizar archivos en Google Drive.
- Flutter + Dart: Framework y lenguaje para desarrollar la aplicación móvil.
- FastAPI: Framework de Python para implementar la API REST y la lógica de negocio del backend.
- PostgreSQL: Base de datos que almacena usuarios, cuentas vinculadas, carpetas y metadatos de archivos.
- SQLAlchemy: ORM que permite al backend Python consultar y persistir datos en PostgreSQL.
- Rclone: Servicio que ejecuta operaciones remotas sobre los archivos de Google Drive.
- Google OAuth 2.0: Protocolo de autorización para vincular las cuentas de Google Drive sin almacenar sus contraseñas.
- JWT: Estándar de token firmado usado para mantener la sesión autenticada del usuario.
- HTTPS + JSON: Protocolo y formato de datos para la comunicación entre la aplicación móvil y el backend.