# Evidencias de integración — Tarea 05

## Objetivo

Conectar el módulo Categorías de Inventario Tecnológico con la API RESTful de NestJS, usando un repositorio HTTP con Dio, Provider y la base de datos Supabase. Rama: `tarea-05-dio-categorias`.

## Entorno y resultados observados

- Flutter 3.50.4, Dart 3.14.4 y Dio 5.12.0.
- API: https://api-inventarios-m86m.onrender.com
- Health check: HTTP 200, servicio y base de datos operativos.
- Verificación de CORS: HTTP 204 en preflight de login y origen de desarrollo `http://127.0.0.1:8765` permitido.
- Ejecución funcional manual en Chrome, presentación móvil y tema oscuro.
- Análisis estático: `No issues found!`.
- Regresión: 57 pruebas verdes (40 previas, 14 del repositorio de categorías HTTP y 3 de sesión temporal). Las pruebas automatizadas HTTP emplean respuestas locales controladas; no equivalen por sí solas a probar la API de producción.
- Se verificó visualmente la creación, edición y eliminación de la categoría de prueba. En Supabase se observó su creación (ID 29) y su eliminación final, conservando las cinco categorías originales.
- El nombre duplicado fue rechazado en la interfaz. La captura no acredita por sí misma que el servidor haya devuelto HTTP 409; el manejo HTTP 409 está cubierto por las pruebas automatizadas.

## Capturas originales aportadas durante la prueba manual

- [01-listado-categorias](visual/01-listado-categorias.webp): Listado de las cinco categorías reales.
- [02-formulario-creacion](visual/02-formulario-creacion.webp): Formulario con una categoría de prueba.
- [03-confirmacion-creacion](visual/03-confirmacion-creacion.webp): Confirmación antes de guardar.
- [04-creacion-exitosa](visual/04-creacion-exitosa.webp): Listado actualizado y mensaje de éxito.
- [05-supabase-creacion](visual/05-supabase-creacion.webp): Registro de prueba persistido con ID 29.
- [06-formulario-edicion](visual/06-formulario-edicion.webp): Cambio de nombre de la categoría de prueba.
- [07-confirmacion-edicion](visual/07-confirmacion-edicion.webp): Confirmación de actualización.
- [08-edicion-exitosa](visual/08-edicion-exitosa.webp): Listado actualizado con el nuevo nombre.
- [09-formulario-duplicado](visual/09-formulario-duplicado.webp): Intento de registrar una categoría existente.
- [10-validacion-duplicado](visual/10-validacion-duplicado.webp): Validación visible por nombre repetido.
- [11-confirmacion-eliminacion](visual/11-confirmacion-eliminacion.webp): Confirmación explícita de eliminación.
- [12-eliminacion-exitosa](visual/12-eliminacion-exitosa.webp): Listado actualizado y mensaje de éxito.
- [13-supabase-limpieza](visual/13-supabase-limpieza.webp): Tabla final sin el registro de prueba.

## Alcance y pendientes

- Se conserva la arquitectura de repositorios por contrato y la inyección de dependencias con Provider.
- La URL se configura por `--dart-define=API_BASE_URL`. Las credenciales se introducen en la interfaz; el token de la sesión provisional permanece en memoria. La sesión segura definitiva se completará en la tarea de autenticación.
- La lista de productos aún utiliza datos simulados. Su integración y relación con las categorías reales corresponden a la siguiente tarea.
- Las capturas demuestran el flujo funcional en modo oscuro. No constituyen una verificación exacta de todos los componentes de Figma, del tema claro ni una ejecución en Android. Se comprobarán en los siguientes hitos.
- Antes de publicar, ejecutar nuevamente los tests que se quieran conservar como evidencia, verificar el índice Git y auditar secretos.

No se incluyen cuentas, contraseñas, JWT ni archivos de configuración privada en este paquete.
