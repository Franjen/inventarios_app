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

- [Galería clara — Parte 1](docs/evidencias/tarea-02-galeria-claro-01.png)
- [Galería clara — Parte 2](docs/evidencias/tarea-02-galeria-claro-02.png)
- [Galería oscura — Parte 1](docs/evidencias/tarea-02-galeria-oscuro-01.png)
- [Galería oscura — Parte 2](docs/evidencias/tarea-02-galeria-oscuro-02.png)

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
