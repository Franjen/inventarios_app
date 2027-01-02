# Plan de pruebas — Tarea 07: autenticación y sesión

## Contrato de la API

- `POST /auth/login`: correo y contraseña introducidos por el usuario; respuesta `accessToken`, `tokenType` y `usuario`.
- `POST /auth/register`: nombre, correo y contraseña; el servidor asigna exclusivamente BODEGUERO. No devuelve un token.
- `GET /auth/me`: perfil público autenticado con Bearer; identidad y rol validados por el servidor.
- `401`: sesión inválida o credenciales incorrectas según el endpoint; `403`: permisos; `409`: correo duplicado; `429`: límite de solicitudes.

## Comprobaciones

1. Pruebas HTTP locales del contrato de autenticación, datos inválidos, rol, autorización y errores.
2. Pruebas de sesión con almacén en memoria: restauración, cierre, token expirado, red no disponible, reintentos, respuesta 401 obsoleta y almacenamiento fallido.
3. Regresión de las 85 pruebas de las tareas anteriores; registrar resultados reales después de ejecutar el análisis y las pruebas.
4. Conectar login y registro de Figma con el proveedor, refresco del router, rutas protegidas y sesión persistente en la próxima fase.
5. Verificar manualmente en Chrome, mismo origen `http://127.0.0.1:8765`, con credenciales introducidas de forma privada: inicio de sesión, perfil, recarga, cierre, acceso protegido, validación de duplicado y rol BODEGUERO.
6. Verificar en Android cuando se compile el APK: almacenamiento protegido y reinicio de la aplicación; esta comprobación no se declara aprobada hasta ejecutarla.

No guardar contraseñas, JWT, claves de Supabase ni información sensible en el código, capturas, logs, Git o parámetros de compilación. Las pruebas automatizadas emplean valores sintéticos y servidores locales. El plugin de almacenamiento web usa WebCrypto y almacenamiento del navegador; no protege frente a código malicioso ejecutándose en el mismo origen. Para producción web se necesita HTTPS y protección frente a XSS; la app Android utiliza el almacenamiento protegido de la plataforma. No confundir revocación del servidor con cierre de sesión local: la API no ofrece revocación ni refresh token en este contrato.
