# Plan de verificación — Tarea 06

## Contrato implementado

- GET /productos: búsqueda por nombre, SKU o marca, filtro por ID de categoría y paginación mediante page, limit, data y meta.
- GET /productos/:id: detalle con información del servidor.
- POST, PATCH y DELETE: operaciones de administración; el stock no se envía en ninguna escritura de productos.
- ID numérico de Prisma convertido a String en la aplicación; precio Decimal leído como texto o número.
- Cliente Dio compartido con Categorías; errores traducidos en el repositorio.
- Modo simulado conservado para regresión. Los movimientos simulados se bloquean en modo real hasta migrar esa entidad.

## Comprobaciones pendientes (registrar los resultados reales)

1. Ejecutar análisis estático, regresión general y pruebas HTTP locales de productos.
2. Abrir la aplicación en Chrome usando la URL pública como configuración de ejecución, no credenciales.
3. Verificar listado de productos y coincidencia con las categorías de Supabase.
4. Consultar un detalle real, buscar por SKU y nombre, seleccionar categoría.
5. Registrar un artículo tecnológico identificable como prueba (por ejemplo SKU TEST-T06-001), verificar stock cero y confirmar la fila en Supabase.
6. Editar únicamente los campos permitidos y comprobar que el stock no cambia.
7. Verificar validación del formulario y conflicto HTTP 409 mediante pruebas automatizadas.
8. Eliminar el registro de prueba con confirmación y comprobar que las filas originales permanecen.
9. Probar paginación con las pruebas HTTP locales; en producción observar los controles si existen más de diez registros.
10. Revisar modo claro y oscuro según el diseño, además de errores de carga y recuperación.

No registrar contraseñas ni tokens en capturas o resultados.
