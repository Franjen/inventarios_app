# Tarea 07 — Autenticación, roles y persistencia de sesión

Rama: `tarea-07-autenticacion`.

## Objetivo y entorno

- Sustituir la autenticación provisional por el contrato REST definitivo de NestJS.
- Consumir `POST /auth/login`, `POST /auth/register` y `GET /auth/me` mediante Dio.
- Verificar persistencia, cierre de sesión y permisos por rol en GoRouter y la interfaz.
- Entorno real: Flutter Web en Chrome (modo oscuro), API de inventarios en Render y PostgreSQL en Supabase. Se utilizó el lanzador del proyecto y la URL pública en `config/api.json`.
- Diseño de referencia: [Figma — Inventarios, pantallas](https://www.figma.com/design/NmG80iFb5aw9kRSdPnOOV0/Inventarios-%C2%B7-Dise%C3%B1o-del-examen--copia-?node-id=1-105).

## Implementación técnica

- `AuthRepository` y `AuthApiRepository`: contrato e implementación REST para acceso, registro y perfil.
- `SesionProvider`: máquina de estados de sesión; restaura y verifica la identidad real antes de habilitar el inventario; distingue expiración de errores de conectividad y de almacenamiento.
- `AlmacenSeguro`, `AlmacenSesion` y `TokenSesion`: persistencia del JWT mediante flutter_secure_storage, manteniendo el token vigente en memoria para las solicitudes Dio. No persiste contraseñas. La seguridad del almacenamiento depende de la plataforma; la verificación funcional aquí corresponde a Chrome.
- `AppProviders`: inyección única de repositorios y actualización de proveedores al cambiar de identidad, para no conservar cachés de la sesión anterior.
- `AppRouter`: protección de rutas privadas y restricción del CRUD administrativo; al restaurar una sesión, retorna a Productos.
- `LoginPage`, `RegistroPage`, `SesionPage` y `PerfilPage`: validación, mensajes, carga y estado del usuario. El rol del registro es asignado por el servidor, no seleccionado por el usuario.
- La API exige JWT para las operaciones protegidas y aplica sus comprobaciones de autorización independientemente de la interfaz. Las capturas de rutas prueban la capa Flutter; no constituyen por sí mismas una prueba de rechazo HTTP 403 del backend.

## Pruebas automatizadas y análisis

| Comprobación | Resultado |
| --- | --- |
| Fase 1: flutter test | 107 aprobadas |
| Fase 2: flutter test | 111 aprobadas |
| Regresión final tras corregir las llaves del if en app_providers.dart | **111 de 111 aprobadas** |
| flutter analyze final | **No issues found!** |

La salida real se conserva en [flutter-analyze.txt](flutter-analyze.txt) y [flutter-test.txt](flutter-test.txt). Se transcribieron únicamente las líneas pertinentes de la terminal compartida por el estudiante. No se ha ejecutado Flutter en este entorno de preparación documental.

Pruebas específicas incorporadas:

- `test/data/repositories/auth_api_repository_test.dart`: contrato HTTP de acceso, registro y perfil; errores y respuestas inválidas.
- `test/state/sesion_provider_test.dart`: acceso, almacenamiento, restauración, cierre y estados de error.
- `test/data/repositories/auth_contrato_regresion_test.dart`: regresión del contrato de autenticación.
- `test/router/sesion_navegacion_test.dart`: navegación, restauración y cambios de sesión.

## Matriz de pruebas manuales (API real)

Las 31 capturas originales se conservan sin alterar, renombradas en orden de ejecución. Las acciones que no pueden demostrarse únicamente con una pantalla estática se identifican como resultados reportados por el estudiante.

| Caso | Comprobación | Resultado | Evidencia |
| --- | --- | --- | --- |
| 01 | Login con campos vacíos | Conforme: ambos campos obligatorios | [01](visual/01-login-campos-obligatorios.webp) |
| 02 | Correo inválido y contraseña corta | Conforme: error de formato y mínimo de 8 caracteres | [02](visual/02-login-validaciones.webp) |
| 03 | Credenciales erróneas | Conforme: error de autenticación sin entrar al inventario | [03](visual/03-login-credenciales-incorrectas.webp) |
| 04 | Login ADMIN | Conforme: listado real y botón de creación | [04](visual/04-acceso-admin.webp) |
| 05 | Perfil ADMIN | Conforme: identidad y rol ADMIN | [05](visual/05-perfil-admin.webp) |
| 06 | Restauración ADMIN al recargar | Conforme según reporte: primer F5 devuelve a Productos con acceso activo | [06](visual/06-admin-tras-recarga.webp) |
| 07 | Permisos ADMIN | Conforme: controles de edición, eliminación y creación | [07](visual/07-detalle-admin.webp), [08](visual/08-categorias-admin.webp) |
| 08 | Confirmación y cancelación de cierre | Diálogo conforme; resultado de cancelar no acreditado explícitamente | [09](visual/09-dialogo-cierre-admin.webp) |
| 09 | Confirmar cierre de sesión | Conforme: formulario de acceso; se comprobó que la ruta privada ya no permite entrar sin sesión | [10](visual/10-login-tras-cierre.webp) |
| 10 | Acceso directo /productos sin sesión | Conforme según reporte: redirección a Login | [11](visual/11-login-ruta-protegida.webp) |
| 11 | Registro con campos vacíos | Conforme: los tres campos obligatorios | [12](visual/12-formulario-registro.webp), [13](visual/13-registro-validaciones.webp) |
| 12 | Registro real de bodeguero | Conforme: mensaje de cuenta creada y retorno a Login | [14](visual/14-registro-exitoso.webp) |
| 13 | Persistencia y rol en Supabase | Conforme: usuario de prueba existe y rol BODEGUERO | [15](visual/15-supabase-usuario-creado.webp), [16](visual/16-supabase-rol-bodeguero.webp) |
| 14 | Registro con correo duplicado | Conforme: mensaje de correo ya registrado | [17](visual/17-registro-correo-duplicado.webp) |
| 15 | Login BODEGUERO | Conforme: acceso al listado sin botón de creación | [18](visual/18-acceso-bodeguero.webp) |
| 16 | Permisos y perfil BODEGUERO | Conforme: consulta sin controles de edición/eliminación/creación; perfil correcto | [19](visual/19-detalle-bodeguero.webp), [20](visual/20-categorias-bodeguero.webp), [21](visual/21-consulta-categoria-bodeguero.webp), [24](visual/24-perfil-bodeguero.webp) |
| 17 | Intento de rutas administrativas /productos/nuevo y /categorias/nueva como BODEGUERO | Conforme según reporte: ambas retornan al listado de Productos sin mostrar formularios. Las capturas muestran el resultado, no la barra de direcciones | [26](visual/26-resultado-ruta-productos-nuevo.webp), [27](visual/27-resultado-ruta-categorias-nueva.webp) |
| 18 | Persistencia BODEGUERO y cambio a ADMIN | Conforme según reporte: F5 conserva sesión y rol; luego sale e ingresa como ADMIN y recupera permisos | [25](visual/25-dialogo-cierre-bodeguero.webp), [28](visual/28-bodeguero-tras-recarga.webp), [29](visual/29-admin-cambio-sesion.webp), [30](visual/30-admin-categorias-recuperadas.webp), [31](visual/31-admin-formulario-edicion.webp) |

## Observaciones, seguridad y pendientes

- Se corrigió una observación de estilo de Dart: `curly_braces_in_flow_control_structures` en `AppProviders`. La condición de carga de movimientos simulados quedó encerrada entre llaves. Regresión final: sin incidencias de análisis y 111 pruebas aprobadas.
- El estudiante informó que una recarga posterior se mantuvo en Login; se documenta sin atribuirla a pérdida de una sesión activa mientras no se confirme la secuencia exacta del cierre.
- La recarga con sesión vigente vuelve a Productos; se verificó la identidad BODEGUERO y la restauración de los permisos ADMIN tras cambiar de usuario. Volver a Productos es la navegación prevista; no implica cierre de sesión.
- Las vistas [22](visual/22-movimientos-pendiente-tarea-08.webp) y [23](visual/23-aviso-registro-movimiento.webp) demuestran que los movimientos reales permanecen deliberadamente bloqueados hasta T08. No se registró ningún movimiento en T07.
- El registro de prueba se mantiene en Supabase para verificación o futuras pruebas; no se ha eliminado ni modificado desde este proceso documental. Las capturas no muestran contraseñas, hashes ni JWT.
- No se declara una nueva auditoría Gitleaks, prueba de expiración con token real, prueba Android física ni APK final. Estos controles adicionales deben comprobarse donde corresponda.
- El cierre de esta rama corresponde al estudiante, previa revisión del diff y de posibles secretos; no se realizó commit, push ni publicación desde ChatGPT.
- Pendientes de proyecto: integrar historial, registro, actualización de stock y validación de stock insuficiente en T08; completar la confirmación al descartar cambios de un producto y las pruebas finales, firma y APK en T09 (o antes si se incorpora como ajuste de interfaz).

## Archivos de evidencia

- [Capturas originales organizadas](visual/)
- [Análisis estático final](flutter-analyze.txt)
- [Regresión final](flutter-test.txt)
