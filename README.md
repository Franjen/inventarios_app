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
