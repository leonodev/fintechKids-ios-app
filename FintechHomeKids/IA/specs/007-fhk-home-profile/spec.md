# 007 — Home: Perfil del padre/tutor

## 1. Contexto y objetivo
Permitir que el padre o tutor autenticado consulte la información básica de su cuenta familiar con respaldos visuales seguros, cambie el idioma de la aplicación en cualquier momento y cierre sesión de manera segura con confirmación previa, garantizando siempre la protección inmediata de los datos locales del dispositivo incluso sin conexión.

## 2. Usuarios
- **Padre/Tutor autenticado:** Visualiza su avatar, correo y nombre de familia, alterna el idioma activo o cierra su sesión limpiando todos los datos familiares del dispositivo.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero ver los datos de mi cuenta y familia para confirmar con qué perfil estoy operando.
- **HU-2:** Como padre/tutor, quiero cambiar el idioma de la aplicación desde mi perfil para adaptar la experiencia inmediatamente.
- **HU-3:** Como padre/tutor, quiero cerrar sesión de forma confirmada para proteger inmediatamente el acceso y limpiar mis datos familiares cuando comparta o cambie de dispositivo.

## 4. Requisitos funcionales

### RF-1: Visualización de información de la cuenta familiar con respaldo
- **CA-1.1 (EARS):** Cuando el padre o tutor entre en su perfil, el sistema debe mostrar el título de perfil, su avatar con inicial, el nombre de la familia y su correo electrónico guardado.
- **CA-1.2 (EARS):** Si el nombre de la familia no está disponible localmente, entonces el sistema debe mostrar el título familiar genérico localizado; si el correo electrónico no está disponible, entonces debe mostrar `"—"` junto con el avatar por defecto.

### RF-2: Cambio de idioma en sesión
El usuario puede cambiar el idioma activo entre los idiomas soportados habilitados y ver el cambio reflejado al instante.
- **CA-2.1 (EARS):** Al mostrarse el perfil, el sistema debe presentar las tarjetas de idiomas habilitados filtrando exclusivamente dentro de (`en`, `es`, `fr`, `it`) —o mostrando los cuatro idiomas soportados como respaldo si la lista filtrada estuviera vacía— y destacando visualmente el idioma actualmente activo.
- **CA-2.2 (EARS):** Cuando el usuario toque el idioma que ya se encuentra activo, el sistema debe ignorar la acción sin disparar recargas ni eventos redundantes.
- **CA-2.3 (EARS):** Cuando el usuario seleccione un idioma distinto, el sistema debe guardar y actualizar el idioma activo de la aplicación, destacar la nueva tarjeta seleccionada y registrar el cambio en analítica.
- **CA-2.4 (EARS):** Si falla la aplicación o guardado del nuevo idioma seleccionado, entonces el sistema debe revertir la selección visual al idioma previo, registrar el error en analítica y mostrar un aviso toast de error localizado.

### RF-3: Cierre de sesión con confirmación y limpieza integral
Para evitar salidas accidentales y garantizar seguridad al compartir dispositivo, cerrar sesión requiere confirmación explícita y garantiza la limpieza local aunque no haya conectividad.
- **CA-3.1 (EARS):** Cuando el usuario pulse la acción de cerrar sesión, el sistema debe mostrar un modal de confirmación con opción de confirmar y opción de cancelar.
- **CA-3.2 (EARS):** Cuando el usuario cancele el modal, el sistema debe cerrarlo y mantener al usuario autenticado en el perfil.
- **CA-3.3 (EARS):** Cuando el usuario confirme el cierre de sesión, el sistema debe mostrar un estado de carga deshabilitando acciones repetidas, notificar el cierre al servicio remoto sin bloquear el flujo si no hay conexión, eliminar del dispositivo las credenciales de sesión, correo, nombre de familia, PIN parental y todos los datos locales de miembros, tareas, metas y recompensas (conservando únicamente la preferencia de idioma), y redirigir a la pantalla de inicio de sesión (`001`) reiniciando por completo el historial de navegación.
- **CA-3.4 (EARS):** Si falla la eliminación local segura de las credenciales en el propio dispositivo, entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado sin navegar fuera del perfil para que el usuario esté advertido y pueda reintentar.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Toda la pantalla (títulos, respaldos, botones, mensajes de confirmación, carga y errores) debe actualizarse inmediatamente al cambiar de idioma entre inglés base, español, francés e italiano.
- **RNF-2 (Seguridad funcional):** Al confirmar el cierre de sesión deben limpiarse todas las credenciales y datos familiares almacenados localmente, desactivando intencionalmente el acceso biométrico en `001` hasta el próximo inicio de sesión manual e impidiendo fugas de datos si inicia sesión otra familia en el mismo dispositivo, además de impedir volver atrás tras salir.
- **RNF-3 (Trazabilidad):** Deben registrarse en analítica los cambios efectivos de idioma y los errores reportables durante el cambio de idioma o cierre de sesión.

## 6. Casos límite
- **Ausencia local de correo o nombre de familia:** Se muestra `"—"` con avatar por defecto cuando falta el correo y el título familiar genérico localizado cuando falta el nombre de familia.
- **Lista remota de idiomas vacía o con códigos desconocidos:** Se filtran códigos no soportados y, si queda vacía, se muestran los cuatro idiomas (`en`, `es`, `fr`, `it`).
- **Seleccionar el mismo idioma ya activo:** Se ignora silenciosamente; si falla cambiar a otro idioma, se revierte la tarjeta activa y se muestra un aviso toast localizado.
- **Cierre de sesión sin conexión a internet:** Se completa igualmente la limpieza integral local y la redirección a Inicio de sesión (`001`) con reinicio del historial de navegación; solo se muestra modal de error si fallara el borrado seguro en el propio dispositivo.
- **Intento de retroceso tras cerrar sesión:** Al haberse reiniciado el historial de navegación hacia Inicio de sesión (`001`), no es posible regresar al Perfil ni al Panel principal.

## 7. Fuera de alcance
- Edición del nombre de la familia, correo electrónico o contraseña desde el perfil.
- Visualización o modificación del PIN parental de aprobación.
- Eliminación permanente de la cuenta familiar.

## 8. Criterios de finalización
- Se muestran correctamente el avatar, correo y nombre de familia (o sus respaldos localizados seguros si faltaran).
- La sección de idiomas filtra (`en`, `es`, `fr`, `it`) con respaldo de los 4 idiomas, traduce de inmediato al elegir uno nuevo y revierte con aviso toast si falla.
- Cerrar sesión solicita confirmación, bloquea acciones repetidas, limpia credenciales, correo, familia, PIN y datos familiares locales (incluso sin conexión, desactivando biometría en `001`) y redirige a Inicio de sesión reiniciando el historial de navegación.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] El caso límite *"Configuración local sin correo o nombre de familia"* menciona mostrar "valores de respaldo seguros", sin definir exactamente qué textos o representación visual deben mostrarse.
   RESPUESTA: Coherente con `006`: si falta el nombre de familia mostrar el título genérico localizado, y si falta el correo mostrar `"—"` junto con el avatar por defecto.
2. [RESUELTA] `CA-3.3` y `RNF-2` indican eliminar las credenciales de acceso y renovación al cerrar sesión, pero no especifican si deben eliminarse o conservarse el correo del padre, el nombre de la familia y el PIN parental almacenados en el dispositivo.
   RESPUESTA: Eliminar credenciales de sesión, correo, nombre de familia, PIN parental y todos los datos locales familiares, conservando únicamente la preferencia de idioma.
3. [RESUELTA] `CA-2.1` no define qué se muestra en la sección de idiomas cuando la lista de idiomas habilitados por configuración remota está vacía.
   RESPUESTA: Coherente con `005`: mostrar solo idiomas dentro de (`en`, `es`, `fr`, `it`) y, si la lista filtrada viene vacía, mostrar como respaldo los 4 idiomas soportados.

### (2) Contradicciones entre requisitos
4. [RESUELTA] Eliminar las credenciales de acceso y renovación al confirmar el cierre de sesión (`CA-3.3` y `RNF-2`) entra en conflicto con `001` (`RF-3`, `CA-3.1`), donde el botón de acceso biométrico en la pantalla de inicio de sesión requiere una "sesión previa guardada" y renovar la sesión; no queda definido si cerrar sesión desde el perfil invalida intencionalmente el acceso biométrico posterior.
   RESPUESTA: Confirmado y alineado con `001`: cerrar sesión explícitamente desde Perfil limpia las credenciales y desactiva intencionalmente la biometría hasta el próximo inicio de sesión manual.
5. [RESUELTA] `CA-3.4` y el caso límite *"Fallo al cerrar sesión con el servidor sin conexión"* impiden salir de la sesión local si falla la comunicación remota (por ejemplo, dispositivo sin conexión), lo que contradice `HU-3` (proteger el acceso cuando el padre va a entregar o compartir inmediatamente el dispositivo).
   RESPUESTA: Garantizar siempre el cierre de sesión local aunque no haya conexión o falle el aviso al servicio remoto (mostrando modal de error únicamente si fallara el borrado seguro local en el propio dispositivo).

### (3) Casos límite no cubiertos
6. [RESUELTA] No se especifica si al cerrar sesión se limpian todos los datos en memoria de la familia anterior (miembros, tareas, metas y recompensas), evitando fugas de información si a continuación inicia sesión otra cuenta familiar distinta en el mismo dispositivo.
   RESPUESTA: Sí: limpiar todos los datos locales de miembros, tareas, metas y recompensas de la familia anterior al cerrar sesión.
7. [RESUELTA] No se especifica qué ocurre si falla el guardado local del nuevo idioma seleccionado en `CA-2.2` (si se revierte la selección visual y se muestra un aviso de error).
   RESPUESTA: Ignorar toques sobre el idioma ya activo; si falla el cambio a un idioma nuevo, revertir la tarjeta seleccionada al idioma previo mostrando un aviso toast localizado.
8. [RESUELTA] No se especifica qué ocurre al redirigir a la pantalla de inicio de sesión tras cerrar sesión respecto a la pila de navegación anterior (garantizar que el usuario no pueda regresar al panel principal ni al perfil mediante gestos de retroceso).
   RESPUESTA: Reiniciar el historial de navegación al redirigir a Inicio de sesión (`001`) para impedir volver atrás.

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] En `CA-3.3`, `6. Casos límite` y `8. Criterios de finalización` se emplean términos técnicos ("tokens de acceso", "servidor"), contraviniendo la regla de cero detalles técnicos de `IA/SPECIFICATION.md` respaldada por `IA/CONSTITUTION.md`.
   RESPUESTA: Sustituidos "tokens de acceso" y "servidor" por lenguaje funcional ("credenciales de sesión", "servicio remoto") y bloqueadas acciones repetidas durante el cierre de sesión.
