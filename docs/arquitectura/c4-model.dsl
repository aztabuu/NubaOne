workspace "NubaOne" "Modelo C4 (System Context, Container, Component) de NubaOne: aplicación para centralizar y administrar, desde una sola interfaz, archivos de múltiples cuentas de Google Drive." {

    model {

        usuario = person "Usuario" "Persona que utiliza múltiples cuentas de Google Drive y necesita administrarlas desde un único lugar."

        google = softwareSystem "Google (OAuth + Drive API)" "Sistema externo de Google. Provee el consentimiento de autorización (OAuth 2.0 con scope drive) y la API de Google Drive para operar sobre los archivos propios de Mi unidad en cada cuenta vinculada." "External"

        nubaOne = softwareSystem "NubaOne" "Permite centralizar y administrar, desde una sola interfaz, archivos almacenados en múltiples cuentas de Google Drive (versión inicial: proveedor único, Google Drive)." {

            mobileApp = container "Aplicación Móvil" "Permite al usuario ver, subir, descargar, eliminar y organizar los archivos de su nube unificada, vincular cuentas de Google Drive y disparar la sincronización de Mi unidad." "Flutter + Dart" "Mobile App"

            backendApi = container "Backend API" "Expone la API REST con la lógica de negocio: autenticación, gestión de archivos, cuentas conectadas, distribución y sincronización." "Python + FastAPI" {

                authController = component "Auth Controller" "Recibe las peticiones de registro, login, recuperación de cuenta y cambio de contraseña del usuario en NubaOne." "FastAPI router"
                authService = component "Auth Service" "Valida credenciales, genera/verifica el JWT de sesión, y gestiona la recuperación de cuenta y el cambio de contraseña del usuario dentro de NubaOne." "Servicio Python"

                accountController = component "Account Controller" "Recibe el código de autorización de Google y expone endpoints para vincular, listar y desvincular cuentas." "FastAPI router"
                cloudAccountService = component "Cloud Account Service" "Coordina la vinculación de una cuenta: delega el intercambio y renovación de tokens, consulta la identidad y capacidad remotas, y persiste el resultado. No conoce los detalles de ningún proveedor específico." "Servicio Python"
                googleOAuthAdapter = component "Google OAuth Adapter" "Implementa el intercambio del código de autorización por tokens y la renovación de tokens, específicos del protocolo OAuth 2.0 de Google." "Servicio Python"
                googleDriveAdapter = component "Google Drive Adapter" "Consulta directamente Google Drive API para obtener la identidad remota y capacidad de la cuenta durante la vinculación." "Servicio Python"
                accountRepository = component "Account Repository" "Persiste las cuentas de almacenamiento vinculadas por usuario y sus tokens cifrados." "SQLAlchemy"

                fileController = component "File Controller" "Expone los endpoints para subir, descargar, eliminar, renombrar, mover entre carpetas, listar y buscar archivos por nombre." "FastAPI router"
                fileService = component "File Service" "Orquesta el listado, subida, descarga, eliminación, renombrado, movimiento entre carpetas y búsqueda de archivos, coordinando distribución, ejecución remota y persistencia de metadatos." "Servicio Python"
                allocationService = component "Allocation Service" "Decide en qué cuenta conectada guardar un archivo nuevo, según el menor porcentaje de uso." "Servicio Python"
                rcloneServiceComponent = component "Rclone Service" "Traduce las operaciones internas del backend en llamadas a la API del contenedor Rclone." "Servicio Python"
                fileRepository = component "File Repository" "Persiste y consulta el catálogo de archivos: nombre, cuenta, carpeta, ruta remota, tamaño, fecha de subida y estado." "SQLAlchemy"

                folderController = component "Folder Controller" "Expone los endpoints para crear, renombrar, mover, eliminar y listar carpetas de la nube unificada." "FastAPI router"
                folderService = component "Folder Service" "Orquesta la creación, renombrado, movimiento y eliminación de carpetas: valida que no se generen ciclos, recalcula materialized_path en cascada para la carpeta y todas sus descendientes, y coordina con Rclone Service la eliminación de los archivos contenidos." "Servicio Python"
                folderRepository = component "Folder Repository" "Persiste y consulta el árbol de carpetas del usuario, incluyendo la ruta materializada (materialized_path) de cada una." "SQLAlchemy"

                storageController = component "Storage Controller" "Expone el endpoint de consulta de espacio usado y disponible por cuenta conectada." "FastAPI router"
                storageService = component "Storage Service" "Obtiene las cuentas del usuario, prepara sus remotos autenticados renovando tokens cuando corresponde y consulta el espacio usado y disponible." "Servicio Python"

                reconciliationService = component "Reconciliation Service" "Compara los archivos propios de Mi unidad de cada cuenta contra el catálogo registrado, para detectar archivos agregados, eliminados o modificados directamente en Drive (no clasificados). Ignora elementos compartidos, unidades compartidas y accesos directos." "Servicio Python"

                syncController = component "Sync Controller" "Expone el endpoint de sincronización bajo demanda (al abrir la app o presionar un botón), orquestando la actualización de espacio y la detección de cambios." "FastAPI router"
            }

            database = container "Base de Datos" "Almacena usuarios, cuentas de Google Drive conectadas (con sus tokens cifrados) y el catálogo de archivos con su ubicación." "PostgreSQL" "Database"

            rcloneContainer = container "Servicio Rclone" "Lista y opera sobre los archivos propios de Mi unidad en cada cuenta vinculada. Las nuevas subidas se guardan en /NubaOne/. Corre como proceso/daemon independiente (rclone rcd)." "Rclone"
        }

        # Relaciones de nivel Contexto / Contenedor
        usuario -> mobileApp "Usa" "HTTPS"
        mobileApp -> google "Inicia el consentimiento de autorización (OAuth)" "OAuth 2.0 / HTTPS"
        mobileApp -> backendApi "Hace peticiones a" "JSON/HTTPS"
        backendApi -> database "Lee y escribe metadatos en" "SQL/TCP"
        backendApi -> google "Intercambia credenciales y consulta identidad y capacidad" "OAuth 2.0 + Drive API / HTTPS"
        backendApi -> rcloneContainer "Envía comandos de operación sobre archivos" "Rclone RC API / HTTPS"
        rcloneContainer -> google "Lista archivos propios de Mi unidad y sube, descarga, exporta, renombra o elimina archivos en" "Google Drive API / HTTPS"

        # Relaciones de nivel Componente (dentro de Backend API)
        mobileApp -> authController "Registro / login" "JSON/HTTPS"
        mobileApp -> accountController "Vincula / lista / desvincula cuentas" "JSON/HTTPS"
        mobileApp -> fileController "Sube / descarga / elimina / renombra / mueve / lista / busca archivos" "JSON/HTTPS"
        mobileApp -> folderController "Crea / renombra / mueve / elimina / lista carpetas" "JSON/HTTPS"
        mobileApp -> storageController "Consulta espacio usado y disponible" "JSON/HTTPS"
        mobileApp -> syncController "Dispara sincronización" "JSON/HTTPS"

        authController -> authService "Valida credenciales mediante"

        accountController -> cloudAccountService "Procesa la vinculación mediante"
        cloudAccountService -> googleOAuthAdapter "Delega el intercambio y renovación de tokens a"
        cloudAccountService -> googleDriveAdapter "Consulta identidad y capacidad mediante"
        cloudAccountService -> accountRepository "Persiste cuentas y tokens cifrados en"
        cloudAccountService -> rcloneServiceComponent "Crea o reutiliza /NubaOne/ mediante"
        cloudAccountService -> reconciliationService "Dispara la sincronización inicial mediante"
        googleOAuthAdapter -> google "Intercambia código por tokens" "OAuth 2.0 / HTTPS"
        googleDriveAdapter -> google "Consulta identidad y capacidad" "Drive API v3 / HTTPS"

        fileController -> fileService "Gestiona archivos mediante"
        fileService -> allocationService "Solicita cuenta destino a"
        fileService -> storageService "Obtiene cuentas y remotos autenticados mediante"
        fileService -> rcloneServiceComponent "Ejecuta la operación remota mediante"
        fileService -> fileRepository "Persiste y consulta metadatos en"
        allocationService -> storageService "Consulta el uso de cada cuenta a"

        folderController -> folderService "Gestiona carpetas mediante"
        folderService -> folderRepository "Persiste y consulta el árbol de carpetas en"
        folderService -> fileRepository "Consulta los archivos afectados por una eliminación en"
        folderService -> rcloneServiceComponent "Elimina los archivos remotos afectados mediante"

        rcloneServiceComponent -> rcloneContainer "Envía comandos a" "Rclone RC API / HTTPS"

        storageController -> storageService "Consulta capacidad mediante"
        storageService -> rcloneServiceComponent "Consulta el espacio real mediante"
        storageService -> accountRepository "Obtiene las cuentas conectadas de"
        storageService -> googleOAuthAdapter "Renueva tokens cuando corresponde mediante"

        syncController -> reconciliationService "Dispara la detección de cambios en"
        syncController -> storageService "Refresca el espacio usado mediante"
        reconciliationService -> rcloneServiceComponent "Lista el contenido real de Drive mediante"
        reconciliationService -> fileRepository "Compara contra los metadatos registrados en"

        accountRepository -> database "Lee y escribe en" "SQL/TCP"
        fileRepository -> database "Lee y escribe en" "SQL/TCP"
        folderRepository -> database "Lee y escribe en" "SQL/TCP"
    }

    views {

        systemContext nubaOne "01-DiagramaContexto" {
            include *
            autoLayout
            description "System Context diagram: NubaOne, su usuario y el sistema externo Google (OAuth + Drive API)."
        }

        container nubaOne "02-DiagramaContenedores" {
            include *
            autoLayout
            description "Container diagram: Aplicación Móvil (Flutter), Backend API (FastAPI), Base de Datos (PostgreSQL) y Servicio Rclone."
        }

        component backendApi "03-DiagramaComponentes" {
            include *
            autoLayout
            description "Component diagram: componentes internos del Backend API (FastAPI) de NubaOne."
        }

        styles {
            element "Person" {
                shape person
                background #08427b
                color #ffffff
            }
            element "Software System" {
                background #1168bd
                color #ffffff
            }
            element "External" {
                background #999999
                color #ffffff
            }
            element "Container" {
                background #438dd5
                color #ffffff
            }
            element "Database" {
                shape cylinder
            }
            element "Mobile App" {
                shape MobileDeviceLandscape
            }
            element "Component" {
                background #85bbf0
                color #000000
            }
        }
    }
}
