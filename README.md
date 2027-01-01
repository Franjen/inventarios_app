# Inventario Tecnológico

Aplicación móvil para la gestión de inventario tecnológico.

## Tecnologías

- Flutter y Dart.
- Material Design 3.
- Git y GitHub.
- Figma como referencia visual.

## Tarea 01 - Fundamentos y tema

- Ejercicio práctico de widgets.
- Configuración centralizada del tema.
- Color semilla #00695C.
- Tema claro y oscuro.
- Configuración tipográfica Roboto.
- Espaciados y radios de esquinas.
- Pantalla provisional de comprobación.
- Pruebas automatizadas.

## Ejecutar el proyecto

    flutter pub get
    flutter run

## Verificar el código

    flutter analyze
    flutter test

## Evidencias

Las capturas se encuentran en docs/evidencias.

## Próximas etapas

Implementación de componentes reutilizables mediante Atomic Design, pantallas de inventario e integración con el backend.

## Verificaciones pendientes

- Renderizado efectivo de Roboto.
- Confirmación de elevaciones según Figma.
- Revisión de los requisitos de la tarea y evidencias visuales.

## Metodología

Desarrollo mediante ramas independientes, commits, Pull Requests y revisión entre compañeros antes de fusionar con main.

## Tarea 02 — Átomos y moléculas

Rama: `tarea-02-atomos`

### Objetivo

Implementar componentes reutilizables mediante Atomic Design, utilizando Material Design 3 y el sistema de diseño del inventario tecnológico establecido en Figma.

### Componentes implementados

**Átomos**

- AppButton: botones filled, tonal, outlined y text.
- AppTextField: campos de texto con validación y mensajes de error.
- StatusBadge: indicadores de disponibilidad y movimientos.
- AppFilterChip: filtros seleccionables.

**Moléculas**

- SearchField: campo de búsqueda.
- FilterChipsRow: conjunto horizontal de filtros.
- AppSnackBar: notificaciones de éxito, error e información.

### Galería de componentes

Se implementó GaleriaPage para visualizar y comprobar los componentes reutilizables en los temas claro y oscuro.

Se separó el widget principal de la aplicación en app.dart, manteniendo main.dart como punto de entrada.

### Validaciones

- Flutter Analyze: sin observaciones.
- Flutter Test: 14 pruebas aprobadas.
- Visualización en Chrome mediante servidor web local.
- Dimensiones de referencia: 360 × 800 px.

### Evidencias

- [Galería clara — Parte 1](docs/evidencias/testing/tarea-02/visual/tarea-02-galeria-claro-01.png)
- [Galería clara — Parte 2](docs/evidencias/testing/tarea-02/visual/tarea-02-galeria-claro-02.png)
- [Galería oscura — Parte 1](docs/evidencias/testing/tarea-02/visual/tarea-02-galeria-oscuro-01.png)
- [Galería oscura — Parte 2](docs/evidencias/testing/tarea-02/visual/tarea-02-galeria-oscuro-02.png)

### Aspectos pendientes de revisión

- Correspondencia visual exacta de los componentes con Figma.
- Comprobación del renderizado efectivo de la tipografía Roboto.
- Revisión y aprobación mediante Pull Request.

### Siguiente etapa

Implementación de organismos, plantillas, modelos, datos simulados, pantallas del inventario y navegación mediante GoRouter.

## Tarea 03 – Prototipo y navegación

### Objetivo

Implementar el prototipo navegable del sistema de Inventario Tecnológico, utilizando los componentes reutilizables de Atomic Design y los diseños de referencia de Figma.

### Funcionalidades implementadas

- Inicio de sesión y registro simulados.
- Navegación mediante GoRouter.
- Diferenciación de interfaces para ADMIN y BODEGUERO.
- Listado, búsqueda y filtrado de productos.
- Detalle y formularios de productos.
- Listado y formularios de categorías.
- Historial y formulario de movimientos de inventario.
- Validación de cantidades y disponibilidad de stock.
- Perfil de usuario y confirmación de cierre de sesión.
- Datos simulados mediante MockData.
- Organización de importaciones mediante Barrel Files.
- Compatibilidad con tema claro y oscuro.

### Seguridad

La configuración local de demostración se mantiene fuera del repositorio mediante `.gitignore`. No se deben almacenar contraseñas reales, tokens de autenticación ni credenciales privadas en el código fuente.

La autenticación definitiva y la comunicación segura con la API se implementarán posteriormente mediante NestJS y Dio.

### Validaciones técnicas

- Dart Format: 53 archivos.
- Flutter Analyze: sin incidencias.
- Flutter Test: 17 pruebas aprobadas.
- Prototipo: 14 de las 29 vistas de referencia de Figma.

### Pendientes

- Gestión de estado mediante Provider y MultiProvider.
- Repositorios y operaciones simuladas.
- Estados de carga, error y contenido vacío.
- Completar los diálogos de confirmación pendientes.
- Verificación integral de navegación, permisos y correspondencia visual con Figma.
- Integración con la API REST.

### Evidencias

Las evidencias visuales se encuentran en el directorio `docs/evidencias/`.

Los cambios se gestionan mediante ramas independientes y Pull Requests sujetos a revisión y aprobación.


## Tarea 04 – Gestión de estado y repositorios simulados

Rama: `tarea-04-provider`

### Objetivo

Implementar la gestión centralizada del estado del inventario tecnológico mediante Provider y MultiProvider, utilizando repositorios simulados como preparación para la integración con la API REST.

### Tecnologías incorporadas

- Provider.
- MultiProvider.
- ChangeNotifier.
- GoRouter.
- Repositorios simulados.
- Programación asíncrona mediante Future y async/await.

### Gestión de estado

- AppProviders: configuración centralizada de dependencias.
- CargaNotifier: administración de estados de carga y errores.
- CategoriasProvider: gestión de categorías.
- ProductosProvider: gestión de productos y existencias.
- MovimientosProvider: gestión del historial y sincronización del stock.

### Capa de datos

- InventarioStore: almacenamiento temporal compartido.
- CategoriasRepository: operaciones CRUD de categorías.
- ProductosRepository: operaciones CRUD de productos.
- MovimientosRepository: registro de entradas y salidas.
- SimulatedNetwork: simulación de latencia y errores de conexión.
- AppException: manejo centralizado de excepciones.

### Funcionalidades implementadas

- Creación, consulta, actualización y eliminación de categorías.
- Creación, consulta, actualización y eliminación de productos.
- Registro de entradas y salidas de inventario.
- Actualización automática de existencias.
- Validación de stock insuficiente.
- Prevención de categorías y códigos duplicados.
- Protección de categorías con productos asociados.
- Protección de productos con movimientos asociados.
- Búsqueda y filtrado de productos y movimientos.
- Estados de carga, error y contenido vacío.
- Diálogos de confirmación.
- Notificaciones de éxito y error.
- Restricciones de navegación según el rol del usuario.

### Permisos

ADMIN:

- Administrar productos y categorías.
- Consultar existencias.
- Registrar entradas y salidas.
- Consultar el historial de movimientos.

BODEGUERO:

- Consultar productos y categorías.
- Consultar existencias.
- Registrar entradas y salidas.
- Consultar el historial de movimientos.
- Acceso restringido a la creación, edición y eliminación de productos y categorías.

### Configuración local

Instalar las dependencias:

    flutter pub get

Crear el archivo local:

    config/local/demo.json

Estructura de configuración:

    {
      "DEMO_PASSWORD": ""
    }

Cada integrante debe configurar una contraseña temporal de demostración de al menos ocho caracteres.

Usuarios simulados:

- ADMIN: admin@inventarios.com
- BODEGUERO: bodeguero@inventarios.com

Ejecutar la aplicación web:

    flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080 --dart-define-from-file=config/local/demo.json

Abrir en el navegador:

    http://127.0.0.1:8080

### Seguridad

- La configuración local está excluida mediante .gitignore.
- No se deben publicar credenciales reales ni tokens.
- Las pruebas automatizadas no requieren contraseñas.
- La navegación restringe las operaciones según el rol.
- La autenticación actual es exclusivamente simulada.
- La sesión y los datos permanecen en memoria durante la ejecución.
- Al recargar la aplicación se pierde la sesión simulada.
- Los valores proporcionados mediante dart-define pueden quedar incorporados en la aplicación compilada y no deben utilizarse para almacenar secretos reales.

La autorización definitiva deberá ser validada por el backend NestJS.

### Validaciones técnicas

- Flutter Analyze: sin observaciones.
- Flutter Test: 40 pruebas automatizadas aprobadas.
- 17 pruebas de las etapas anteriores.
- 18 pruebas de proveedores y repositorios.
- 5 pruebas de permisos de navegación.

### Siguientes etapas

- Integración con la API REST mediante Dio.
- Sustitución de los repositorios simulados.
- Autenticación real mediante el backend.
- Gestión segura de tokens y persistencia de sesión.
- Manejo de respuestas y errores HTTP.
- Conexión con el backend desplegado en Render.
- Revisión de correspondencia visual con Figma.
- Validación integral de la aplicación.

### Metodología de trabajo

Los cambios se desarrollan mediante ramas independientes, commits descriptivos y Pull Requests.

La integración con main requiere revisión y aprobación del compañero de equipo.
