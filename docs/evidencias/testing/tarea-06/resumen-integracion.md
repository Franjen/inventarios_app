# Resumen de integración — Tarea 06: productos

## Alcance

Integración de Flutter con la API REST de Inventario Tecnológico mediante Dio y Provider. La URL pública se configura en `config/api.json` y el script `scripts/iniciar-web.ps1` la transmite mediante `--dart-define-from-file`. La API en Render utiliza PostgreSQL en Supabase. No se necesitan credenciales de conexión a la base de datos dentro de Flutter. La sesión provisional permanece en memoria (su persistencia corresponde a una etapa posterior).

El modelo interpreta los identificadores de Prisma, SKU y precios Decimal. El repositorio permite listar, buscar, filtrar por categoría, paginar, consultar el detalle y realizar CRUD según permisos. El formulario no modifica el stock directamente: se gestiona por movimientos. Se mantienen los repositorios simulados para las pruebas.

## Pruebas manuales con la API real

| Prueba | Evidencia | Resultado observado |
|---|---|---|
| Listado y desplazamiento vertical | visual/01 y 02 | Cinco productos originales, datos reales, categorías y precios. |
| Creación | visual/03 y 04 | SKU TEST-T06-001, ID 30, creado en Supabase. |
| Búsqueda por nombre | visual/05 | Logitech devuelve Mouse Logitech M185. |
| Búsqueda por SKU | visual/06 | LAP-001 devuelve Laptop Lenovo V15. |
| Filtro de categoría y restauración del listado | visual/07 y 08 | Almacenamiento devuelve SSD Kingston; Todos restaura la lista. |
| Consulta de detalle | visual/09 | Detalle del registro de prueba, precio 19.99, stock 0, mínimo 3. |
| Edición | visual/10 a 15 | Precio 10.99 y mínimo 4, stock permanece 0. Supabase confirma updatedAt y conserva ID 30. |
| Acción de movimientos | visual/16 | Aviso informativo sin abrir la funcionalidad pendiente. |
| Código duplicado | visual/17 | Validación visible: «Ya existe un producto con ese código». No se crea una segunda fila. |
| Eliminación | visual/18 a 20 | Confirmación, mensaje de éxito y ausencia de ID 30 en Supabase. Permanecen los cinco registros originales. |

## Pruebas automatizadas observadas

- HTTP local (repositorio y Provider de productos): 23 pruebas aprobadas, incluyendo lectura de JSON, CRUD, paginación, conflictos HTTP, errores y concurrencia.
- Suite inicial de T06: 80 pruebas aprobadas.
- Corrección de interacción: 83 pruebas aprobadas (limpieza de búsqueda, arrastre horizontal con mouse, conservación de tarjetas durante la petición).
- Corrección de navegación: 85 pruebas aprobadas (creación, edición, regreso, eliminación y continuidad de navegación inferior); análisis sin advertencias.
- La última corrección, que muestra un aviso para movimientos en modo real, fue verificada visualmente en Chrome. Registrar el análisis y la regresión finales sobre esa versión en `flutter-analyze.txt` y `flutter-test.txt` antes del commit. `regresion-verificada.txt` contiene extractos previos de terminal, no resultados inventados.

## Incidencias y correcciones

1. La X y el desplazamiento horizontal eran difíciles de utilizar después de algunas capturas; las búsquedas sustituían la lista por tarjetas de carga. Se habilitó el arrastre con mouse, se liberó el foco al limpiar el campo y se conservó el listado durante las siguientes consultas. Las pruebas posteriores muestran búsqueda por nombre y SKU, selección de categoría y restauración del listado. No se atribuye el problema de captura a una causa externa sin confirmación.
2. Apareció una pantalla roja `GlobalKey` duplicada al intentar registrar un movimiento desde el detalle. Se reforzó el retorno de las operaciones CRUD mediante `pop` y se añadió un guard en modo real para mostrar un aviso mientras el módulo de movimientos está pendiente. La captura de error se conserva en `incidencias/01-globalkey-antes.webp` y la corrección visible en `visual/16-aviso-movimientos.webp`.

## Límites de la verificación

Las capturas aportadas corresponden a Chrome en modo oscuro. Los escenarios de paginación con más de diez registros, errores HTTP y permisos se cubren con pruebas automatizadas; no se afirma que todos se hayan ejecutado contra producción. La integración real de movimientos y la restauración de sesión se completarán en ramas posteriores. No se incluyen contraseñas, tokens, datos de conexión ni capturas de la tabla de usuarios o migraciones.

## Limpieza

El registro temporal `TEST-T06-001` (ID 30) fue eliminado desde la aplicación. La comprobación final de Supabase muestra los SKU IMP-001, SSD-001, PER-001, LAP-001 y MON-001.

## Verificacion final
Flutter Analyze: sin errores.
Flutter Test: 85 de 85 pruebas aprobadas, incluida la version con el aviso temporal de movimientos.
