# Inventario Tecnológico

Aplicación móvil Flutter para consultar y gestionar el inventario tecnológico de una bodega. Proyecto integrado de Aplicaciones Móviles y Frameworks de AITEC.

## API REST y configuración

- API de producción: [https://api-inventarios-m86m.onrender.com](https://api-inventarios-m86m.onrender.com)
- Comprobación de disponibilidad: [GET /health](https://api-inventarios-m86m.onrender.com/health)
- Repositorio backend: [Franjen/api-inventarios](https://github.com/Franjen/api-inventarios)
- Diseño de referencia: [Figma — Inventarios](https://www.figma.com/design/NmG80iFb5aw9kRSdPnOOV0/Inventarios-%C2%B7-Dise%C3%B1o-del-examen--copia-) · [29 vistas de referencia](https://www.figma.com/design/NmG80iFb5aw9kRSdPnOOV0/Inventarios-%C2%B7-Dise%C3%B1o-del-examen--copia-?node-id=1-105)

El archivo público [config/api.json](config/api.json) contiene exclusivamente la URL de producción. Flutter la recibe mediante `--dart-define-from-file` y `ApiConfig` la obtiene con `String.fromEnvironment('API_BASE_URL')`. No es necesario escribir la URL cuando se inicia sesión. Sin una configuración de API, el proyecto utiliza el modo simulado para las pruebas y el prototipo.

## Requisitos y ejecución

- Flutter estable y Dart compatibles con [pubspec.yaml](pubspec.yaml).
- Android Studio, SDK Android y emulador o teléfono; para desarrollo web, Chrome.
- Internet para acceder a Render y Supabase a través de NestJS.

Instalar dependencias:

```powershell
flutter pub get
```

Ejecutar en Chrome (abrir http://127.0.0.1:8765):

```powershell
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765 --dart-define-from-file=config/api.json
```

En Windows también puede utilizarse el lanzador público del proyecto:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/iniciar-web.ps1
```

Para ejecutar en un dispositivo Android conectado, consultar primero `flutter devices` y sustituir el identificador del dispositivo:

```powershell
flutter run -d <ID_DISPOSITIVO> --dart-define-from-file=config/api.json
```

La URL de Render puede estar incluida en la aplicación compilada: es un dato público, no una contraseña. No incluir tokens JWT, claves de Supabase, credenciales de base de datos ni contraseñas reales mediante dart-define.

## Arquitectura

```text
lib/
├── core/
│   ├── theme/              # ColorScheme, tema claro y oscuro
│   ├── network/            # ApiConfig, ApiClient, traducción de errores
│   ├── security/           # TokenSesion, AlmacenSesion, AlmacenSeguro
│   ├── errors/             # AppException
│   └── router/             # Navegación con GoRouter
├── data/
│   ├── models/             # Modelos y respuesta paginada
│   ├── mock/               # Datos simulados para prototipo y tests
│   └── repositories/       # Contratos e implementaciones REST y mock
├── state/                  # ChangeNotifier, estados de carga, MultiProvider
└── ui/
    ├── atoms/
    ├── molecules/
    ├── organisms/
    ├── templates/
    └── pages/
```

Flujo: UI → Provider → contrato de repositorio → implementación con Dio → API NestJS en Render → Prisma → Supabase PostgreSQL.

La aplicación utiliza un cliente Dio compartido, inyección de dependencias mediante Provider, navegación con GoRouter y archivos de exportación (barrel files). Los repositorios traducen errores HTTP a español y mantienen los widgets independientes del transporte HTTP. La sesión centralizada en `SesionProvider` controla la identidad y renueva los proveedores de inventario al cambiar de usuario.

## Funcionalidades y roles

- Categorías: CRUD conectado a la API; protección de categorías con productos relacionados.
- Productos: implementación REST, consulta de detalle, búsqueda por nombre/SKU/marca, filtros, paginación mediante `data` y `meta`, validación de formularios y mensajes de error. El stock inicial es cero y no se envía en la actualización de productos. CRUD, búsqueda, filtro, consulta de detalle, edición y eliminación verificados desde Chrome contra Render y Supabase. La paginación y los errores HTTP se verificaron mediante pruebas automatizadas locales.
- ADMIN: administración de tablas maestras y acceso a operaciones de inventario. BODEGUERO: consulta de tablas maestras y operaciones de inventario según permisos del backend.
- Movimientos: prototipo y pruebas simuladas disponibles; integración de escritura REST pendiente. El modo real bloquea las operaciones simuladas para evitar existencias ficticias y muestra un aviso al solicitar un movimiento desde el detalle de un producto.
- Autenticación (T07): acceso y registro definitivos con JWT mediante `AuthRepository` y `AuthApiRepository`. NestJS asigna el rol BODEGUERO al registrarse; el usuario no puede escoger ADMIN desde Flutter. Se persiste solo el token mediante `flutter_secure_storage` y se verifica la identidad con `GET /auth/me` al restaurar la sesión. Se distingue expiración (401) de errores de conectividad; al cerrar sesión se elimina el token y se protegen las rutas. El modo simulado permanece separado para regresión.
- Roles y navegación: se verificaron en Chrome el acceso de ADMIN y BODEGUERO, sus perfiles y controles de administración, la protección de rutas privadas y el retorno a Productos al restaurar una sesión. El backend conserva la responsabilidad de autorizar las operaciones REST.

## Desarrollo por tareas

| Tarea | Rama | Estado y alcance |
| --- | --- | --- |
| 01 | tarea-01-tema | Tema Material 3; modo claro y oscuro |
| 02 | tarea-02-atomos | Componentes Atomic Design y galería |
| 03 | tarea-03-prototipo | Prototipo, formularios, roles y GoRouter |
| 04 | tarea-04-provider | Provider, repositorios simulados, estados y validaciones |
| 05 | tarea-05-dio-categorias | Dio, categorías REST, sesión provisional y evidencia en producción |
| 06 | tarea-06-productos | Productos REST, paginación, correcciones de interfaz y navegación; 85 pruebas aprobadas y CRUD real verificado. |
| 07 | tarea-07-autenticacion | Autenticación REST definitiva, JWT, almacenamiento de sesión y roles; 111 pruebas aprobadas; integración visual documentada. |
| 08 | Por desarrollar | Movimientos transaccionales reales |
| 09 | Por desarrollar | Pruebas finales, nombre, icono y APK Release |

Cada tarea se desarrolla en su rama con commits descriptivos, pruebas, evidencias y Pull Request hacia `main`. Antes del commit de cierre se actualiza este README con las funcionalidades implementadas, el estado de las tareas, los resultados de pruebas realmente ejecutadas, las rutas de evidencias, instrucciones de ejecución vigentes y los pendientes conocidos. El historial de las ramas anteriores conserva su documentación original.

## Pruebas y evidencias

Ejecutar las pruebas sin proporcionar la URL de producción, para que las pruebas de prototipo usen sus datos simulados y las pruebas HTTP utilicen servidores locales controlados:

```powershell
flutter analyze
flutter test
flutter test test/data/repositories/productos_api_repository_test.dart
flutter test test/data/repositories/auth_api_repository_test.dart
flutter test test/state/sesion_provider_test.dart
flutter test test/router/sesion_navegacion_test.dart
```

Resultados registrados durante el desarrollo:

- Tarea 04: 40 pruebas generales y 18 pruebas de Provider y repositorios reportadas durante el desarrollo; no se conserva carpeta de evidencias específica de esta tarea.
- Tarea 05: 57 pruebas generales aprobadas; análisis estático sin incidencias; auditoría Gitleaks sin hallazgos.
- Tarea 06: 23 pruebas HTTP locales de productos y Provider aprobadas. Regresión final: **85 de 85 pruebas aprobadas** y `flutter analyze` sin incidencias. Se verificaron manualmente creación, búsqueda por nombre y SKU, filtro por categoría, consulta de detalle, edición de precio y stock mínimo, rechazo de SKU duplicado y eliminación del registro temporal `TEST-T06-001` en la API real. La base de datos conservó los cinco productos originales.
- Tarea 07: **111 de 111 pruebas aprobadas** y `flutter analyze` sin incidencias, tras corregir una observación de estilo en `AppProviders`. Evidencia manual: 31 capturas, acceso y registro definitivos, validaciones y correo duplicado, persistencia en Supabase, perfiles de ambos roles, restauración de sesión, cierre y restricciones de rutas. El resultado al cancelar el cierre se distingue en la matriz de pruebas; los resultados reportados de navegación se identifican como tales. El usuario de prueba se conserva por ahora en Supabase.
- Correcciones verificadas: limpieza de búsqueda mediante la X, arrastre horizontal de filtros con el mouse, conservación del contenido durante la carga y navegación CRUD. La acción de movimientos muestra un aviso provisional para no abrir el módulo aún no integrado.

Las pruebas HTTP locales no equivalen a una prueba contra la API de producción. Las evidencias manuales se guardan por separado.

| Tarea | Evidencias |
| --- | --- |
| 01 — Tema | [Capturas](docs/evidencias/testing/tarea-01/visual/) |
| 02 — Atomic Design | [Capturas](docs/evidencias/testing/tarea-02/visual/) |
| 03 — Prototipo | [Capturas](docs/evidencias/testing/tarea-03/visual/) |
| 04 — Provider | Sin carpeta de evidencias propia; se conserva la regresión de tareas posteriores. |
| 05 — Categorías | [Integración](docs/evidencias/testing/tarea-05/resumen-integracion.md) · [Pruebas](docs/evidencias/testing/tarea-05/flutter-test.txt) · [Seguridad](docs/evidencias/testing/tarea-05/seguridad.md) |
| 06 — Productos | [Resumen de integración](docs/evidencias/testing/tarea-06/resumen-integracion.md) · [Plan](docs/evidencias/testing/tarea-06/plan-pruebas.md) · [Pruebas de productos](docs/evidencias/testing/tarea-06/productos-api-test.txt) · [Regresión](docs/evidencias/testing/tarea-06/flutter-test.txt) · [Análisis](docs/evidencias/testing/tarea-06/flutter-analyze.txt) · [Capturas](docs/evidencias/testing/tarea-06/visual/) |
| 07 — Autenticación y sesión | [Resumen y matriz](docs/evidencias/testing/tarea-07/resumen-integracion.md) · [Regresión](docs/evidencias/testing/tarea-07/flutter-test.txt) · [Análisis](docs/evidencias/testing/tarea-07/flutter-analyze.txt) · [Capturas](docs/evidencias/testing/tarea-07/visual/) |

### Capturas de la aplicación

| Prototipo de productos (T03) | Categorías reales (T05) |
| --- | --- |
| ![Prototipo en modo oscuro](docs/evidencias/testing/tarea-03/visual/tarea-03-acceso-admin-oscuro.png) | ![Categorías conectadas a Render](docs/evidencias/testing/tarea-05/visual/01-listado-categorias.webp) |

| Productos reales (T06) | Detalle real (T06) | Validación de SKU duplicado (T06) |
| --- | --- | --- |
| ![Listado de productos desde Render](docs/evidencias/testing/tarea-06/visual/01-listado-productos-reales.webp) | ![Detalle del producto de prueba](docs/evidencias/testing/tarea-06/visual/09-detalle-producto.webp) | ![Validación del código duplicado](docs/evidencias/testing/tarea-06/visual/17-validacion-sku-duplicado.webp) |

Las capturas de integración de T06 corresponden a Chrome en modo oscuro. La evidencia de la incidencia de navegación y su corrección se documenta en el resumen de integración.

| Perfil ADMIN (T07) | Perfil BODEGUERO (T07) | Registro exitoso (T07) |
| --- | --- | --- |
| ![Perfil administrador](docs/evidencias/testing/tarea-07/visual/05-perfil-admin.webp) | ![Perfil bodeguero](docs/evidencias/testing/tarea-07/visual/24-perfil-bodeguero.webp) | ![Cuenta creada](docs/evidencias/testing/tarea-07/visual/14-registro-exitoso.webp) |

Se han implementado las diez pantallas principales del diseño de Figma, algunas aún en modo prototipo. Pendientes para completar las 29 vistas: cinco estados de movimientos con integración real y la confirmación de descarte de cambios de producto; la coincidencia visual completa se comprobará en la etapa final.

## Compilación del APK (tarea 09)

Una vez terminadas y verificadas las tareas 07 y 08, configurar la firma Android de release sin almacenar claves privadas en Git, verificar el nombre e icono propios y compilar:

```powershell
flutter build apk --release --dart-define-from-file=config/api.json
```

El archivo se genera en `build/app/outputs/flutter-apk/app-release.apk`. Al instalarlo en el teléfono, la URL de Render queda incorporada como configuración de compilación y el usuario no debe escribirla. Se necesita Internet y un usuario válido de la API.

Publicar el APK comprobado como un Release de GitHub, no como un archivo del repositorio. El enlace del Release se añadirá cuando se haya generado y verificado el APK definitivo. **Aún no existe un APK final validado.** La autenticación REST definitiva ya está implementada; falta comprobarla en Android y verificar las pruebas de release.

## Seguridad

- HTTPS para producción. HTTP únicamente en pruebas locales.
- El cliente HTTP agrega la autorización desde la sesión y no guarda el JWT dentro del código. El JWT se almacena mediante el servicio de almacenamiento seguro de la plataforma, no se guardan contraseñas y al cerrar sesión se elimina el token local.
- Los archivos de configuración privada, llaves y firmas Android están excluidos por .gitignore.
- Los valores de `config/api.json` son públicos y se pueden versionar, pero nunca deben contener secretos.
- Las autorizaciones y reglas de stock se verifican también en NestJS.
- Auditar con Gitleaks y revisar las capturas antes de publicar cada rama. La revisión preliminar de archivos versionados y preparados para el commit de T06 mediante patrones de posibles secretos no devolvió coincidencias; no sustituye una auditoría completa del historial. En T07, las capturas de validación y Supabase no muestran contraseñas, hashes ni tokens; realizar una nueva revisión de secretos antes de publicar la rama.
