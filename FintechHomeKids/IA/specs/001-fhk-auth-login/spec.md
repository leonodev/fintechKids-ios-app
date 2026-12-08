# 001 — Auth: Inicio de sesión

## 1. Contexto y objetivo
Permitir que un padre o tutor con una cuenta familiar registrada acceda de forma segura a FintechHomeKids mediante sus credenciales (correo electrónico y contraseña) o, si ya existe una sesión previa guardada y el dispositivo dispone de biometría, mediante autenticación biométrica, para consultar y gestionar a los miembros de su familia, tareas, metas y recompensas.

## 2. Usuarios
- **Usuario no autenticado (Padre/Tutor existente):** Puede introducir correo y contraseña, iniciar sesión con biometría (si aplica), navegar a recuperación de contraseña o ir al registro de nueva cuenta.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor con cuenta existente, quiero iniciar sesión con mi correo y contraseña para acceder al panel principal de mi familia.
- **HU-2:** Como padre/tutor recurrente con biometría habilitada en mi dispositivo, quiero autenticarme mediante Face ID o Touch ID para entrar sin volver a escribir mis credenciales.
- **HU-3:** Como usuario que olvidó su contraseña o aún no tiene cuenta, quiero acceder directamente desde esta pantalla a los flujos de recuperación o registro.

## 4. Requisitos funcionales

### RF-1: Validación de formulario, normalización y ayudas por entorno
El acceso manual requiere un correo electrónico con formato estándar válido y una contraseña no vacía.
- **CA-1.1 (EARS):** El sistema debe mostrar campos para correo electrónico y contraseña (oculta de forma segura).
- **CA-1.2 (EARS):** Al evaluar el correo electrónico, el sistema debe recortar los espacios iniciales y finales, exigir un formato estándar (`usuario@dominio.extensión` sin espacios internos) y normalizarlo a minúsculas al momento de autenticar.
- **CA-1.3 (EARS):** Mientras el correo electrónico recortado esté vacío, no cumpla el formato estándar o la contraseña esté vacía, el sistema debe mantener deshabilitado el botón de inicio de sesión.
- **CA-1.4 (EARS):** Cuando el correo electrónico recortado cumpla el formato estándar y la contraseña no esté vacía, el sistema debe habilitar el botón de inicio de sesión.
- **CA-1.5 (EARS):** Donde la aplicación se ejecute en el entorno de Desarrollo, el sistema debe precargar las credenciales de prueba (habilitando el botón de inicio de sesión si son válidas) y mostrar el botón auxiliar de prueba de notificaciones; donde se ejecute en los entornos de QA o Producción, el sistema debe iniciar los campos vacíos y ocultar dicho botón auxiliar.

### RF-2: Autenticación con correo y contraseña
Al confirmar el acceso, el sistema valida las credenciales, impide envíos concurrentes y almacena de forma segura la sesión y los datos familiares necesarios para la operativa diaria.
- **CA-2.1 (EARS):** Cuando el usuario pulse el botón de inicio de sesión, el sistema debe mostrar un estado de carga y deshabilitar tanto el botón de inicio de sesión como el botón de acceso biométrico mientras verifica las credenciales.
- **CA-2.2 (EARS):** Cuando la autenticación sea exitosa y se reciban todos los datos obligatorios de sesión (credenciales de acceso y renovación, PIN parental de aprobación y nombre de familia), el sistema debe conservarlos de forma segura junto con el correo normalizado y dirigir al usuario al panel principal.
- **CA-2.3 (EARS):** Si la respuesta de autenticación carece de algún dato obligatorio o falla el guardado seguro de la información, entonces el sistema debe abortar la entrada al panel principal y notificar el error al usuario.

### RF-3: Acceso biométrico rápido y renovación de sesión
Los usuarios que ya iniciaron sesión previamente y no cerraron sesión de forma explícita pueden reingresar usando la biometría disponible en su dispositivo.
- **CA-3.1 (EARS):** Donde el dispositivo disponga de capacidad biométrica operativa (reconocimiento facial o huella) y exista una sesión previa guardada (no eliminada por un cierre de sesión explícito), el sistema debe mostrar el botón de acceso biométrico con su icono correspondiente.
- **CA-3.2 (EARS):** Cuando el usuario pulse el acceso biométrico, el sistema debe deshabilitar las acciones de inicio de sesión manual y biométrico mientras solicita la verificación biométrica nativa con un mensaje adaptado al tipo de biometría.
- **CA-3.3 (EARS):** Cuando la verificación biométrica sea exitosa, el sistema debe mostrar un estado de carga, renovar la sesión mediante la credencial de renovación guardada y dirigir al usuario al panel principal.
- **CA-3.4 (EARS):** Cuando el usuario cancele voluntariamente el diálogo biométrico del sistema, el sistema debe cerrar la solicitud silenciosamente sin mostrar modal de error y rehabilitar la pantalla de inicio de sesión.
- **CA-3.5 (EARS):** Si el reconocimiento biométrico falla o la biometría del dispositivo está bloqueada a nivel de sistema, entonces el sistema debe mostrar una alerta informativa localizada indicando al usuario que acceda con su correo y contraseña.
- **CA-3.6 (EARS):** Si tras una verificación biométrica exitosa la renovación de sesión falla porque la credencial de renovación expiró o fue revocada, entonces el sistema debe limpiar las credenciales de sesión locales, ocultar el botón biométrico y mostrar un aviso localizado solicitando iniciar sesión con correo y contraseña.
- **CA-3.7 (EARS):** Si tras una verificación biométrica exitosa la renovación de sesión falla por falta de conectividad o indisponibilidad temporal, entonces el sistema debe conservar las credenciales guardadas y mostrar un modal de error localizado permitiendo reintentar más tarde.

### RF-4: Gestión de errores y navegación auxiliar
El usuario debe recibir retroalimentación clara y segura ante errores y poder derivar a flujos relacionados.
- **CA-4.1 (EARS):** Si las credenciales son inválidas o la cuenta está inactiva, entonces el sistema debe mostrar un modal informativo con un único mensaje de error genérico localizado (sin revelar si el correo existe o el estado de la cuenta) y un botón de confirmación para cerrarlo.
- **CA-4.2 (EARS):** Si ocurre un error de conectividad o indisponibilidad del servicio remoto durante el inicio de sesión, entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado correspondiente y un botón de confirmación para cerrarlo.
- **CA-4.3 (EARS):** Cuando el usuario seleccione la opción de contraseña olvidada, el sistema debe navegar al flujo de recuperación de contraseña.
- **CA-4.4 (EARS):** Cuando el usuario seleccione la opción de registro, el sistema debe navegar al flujo de creación de cuenta familiar.
- **CA-4.5 (EARS):** Cuando la aplicación reciba el enlace profundo de inicio de sesión y no exista una sesión autenticada activa, el sistema debe abrir directamente esta pantalla; donde ya exista una sesión autenticada activa y válida, el sistema debe redirigir o mantener al usuario en el panel principal.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos visibles (títulos, placeholders, mensajes de carga, avisos biométricos y errores) deben mostrarse en el idioma activo de la aplicación (inglés base, español, francés o italiano) y reaccionar ante cambios de idioma.
- **RNF-2 (Seguridad funcional):** El campo de contraseña debe enmascarar los caracteres introducidos y los datos sensibles de sesión (credenciales de sesión, PIN parental y correo) deben resguardarse de forma segura en el dispositivo; los mensajes ante fallos de autenticación no deben permitir enumeración de cuentas.
- **RNF-3 (Trazabilidad):** Los errores configurados para seguimiento deben registrarse en analítica sin exponer información sensible en mensajes visibles al usuario.

## 6. Casos límite
- **Cancelación al salir de la pantalla:** Si el usuario abandona el flujo mientras la petición de inicio de sesión o renovación está en curso, la operación cancelada debe finalizar silenciosamente sin mostrar modales de error.
- **Doble pulsación o envío concurrente:** Mientras haya un intento de autenticación manual o biométrica en curso, ambos botones permanecen deshabilitados ignorando pulsaciones repetidas.
- **Fallo parcial al guardar datos de sesión:** Si falla el guardado del correo, PIN o nombre familiar tras validar las credenciales, debe abortarse la entrada y notificarse el error correspondiente.
- **Dispositivo sin biometría, con biometría desactivada en Ajustes o tras cierre de sesión explícito:** Al volver a primer plano o tras haber cerrado sesión en Perfil, se reevalúa la disponibilidad y el botón biométrico no se muestra si falta capacidad biométrica o sesión previa guardada.
- **Credencial de renovación expirada al usar biometría:** Se limpian las credenciales caducadas, desaparece el acceso biométrico y el usuario continúa en la pantalla para autenticarse manualmente.
- **Cambio de idioma en caliente:** Si se actualiza el idioma de la aplicación, los textos de la pantalla deben actualizarse automáticamente.

## 7. Fuera de alcance
- Inicio de sesión mediante proveedores sociales externos (Apple, Google, etc.).
- Inicio de sesión independiente con cuenta propia para perfiles Hijo/Menor.
- Configuración o cambio del PIN parental desde esta pantalla.

## 8. Criterios de finalización
- Un padre/tutor puede iniciar sesión con correo (recortado y normalizado a minúsculas) y contraseña válidos y acceder al panel principal conservando su sesión, familia y PIN parental.
- En QA y Producción no aparecen credenciales pre-rellenadas ni el botón auxiliar de prueba de notificaciones (exclusivos de Desarrollo).
- Un usuario con sesión previa válida/renovable y biometría disponible puede autenticarse con Face ID o Touch ID renovando su sesión antes de entrar al panel principal; tras cerrar sesión explícitamente o caducar su credencial de renovación, se exige inicio manual.
- La cancelación voluntaria de Face ID / Touch ID no dispara alerta de error, mientras que el fallo o bloqueo biométrico informa cómo ingresar con correo y contraseña.
- Las credenciales inválidas y las cuentas inactivas muestran el mismo mensaje genérico localizado, y el enlace profundo respeta si ya existe una sesión activa.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] La aclaración previa sobre pre-rellenado de credenciales y botón auxiliar de prueba de notificaciones define el comportamiento en Desarrollo y Producción, pero no especifica qué comportamiento aplica en el entorno de QA.
   RESPUESTA: Dejar el pre-rellenado (con botón de login ya habilitado) y el botón de notificación solo en Desarrollo; en QA y Producción eliminarlos para validar el flujo real.
2. [RESUELTA] `CA-1.2` y `CA-1.3` exigen un "correo electrónico con formato válido", sin definir las reglas exactas de validación ni el tratamiento de mayúsculas o espacios iniciales y finales.
   RESPUESTA: Recortar espacios iniciales/finales, normalizar a minúsculas al autenticar y validar formato estándar (`usuario@dominio.extensión` sin espacios internos).
3. [RESUELTA] `CA-4.4` menciona el acceso mediante "el enlace profundo de inicio de sesión", sin especificar su ruta funcional exacta ni qué ocurre si el dispositivo ya cuenta con una sesión autenticada activa al abrirlo.
   RESPUESTA: Si ya existe una sesión activa válida, redirigir o mantener al usuario en el panel principal en lugar de mostrar la pantalla de inicio de sesión.
4. [RESUELTA] `CA-3.4` establece que si la verificación biométrica es cancelada por el propio usuario se muestra una alerta de error, sin distinguir entre fallo de reconocimiento y cancelación voluntaria del diálogo biométrico del sistema.
   RESPUESTA: Si el usuario cancela voluntariamente el diálogo biométrico, no mostrar alerta de error; si falla el reconocimiento o la biometría del sistema está bloqueada, mostrar alerta indicando ingresar con correo y contraseña.

### (2) Contradicciones entre requisitos
5. [RESUELTA] En entorno de Desarrollo, mantener campos pre-rellenados al abrir la pantalla entra en tensión con `CA-1.2` (estado inicial del botón de inicio de sesión deshabilitado mientras no se introduzcan credenciales válidas).
   RESPUESTA: Solo en Desarrollo se precargan las credenciales de prueba con el botón de inicio de sesión ya habilitado; en QA y Producción los campos inician vacíos con el botón deshabilitado.
6. [RESUELTA] `CA-3.1` exige que exista una "sesión previa guardada" para mostrar el acceso biométrico, pero la spec `007` (`CA-3.3` y `RNF-2`) exige eliminar las credenciales de acceso y renovación al cerrar sesión; no queda definido cómo coexisten ambos requisitos tras un cierre de sesión explícito.
   RESPUESTA: Cerrar sesión en Perfil borra las credenciales y oculta la biometría hasta el próximo inicio de sesión manual con correo y contraseña.

### (3) Casos límite no cubiertos
7. [RESUELTA] No está especificado qué ocurre cuando, tras una verificación biométrica exitosa y el intento de renovación de sesión acordado, la credencial de renovación también ha caducado, fue revocada o falla por falta de red.
   RESPUESTA: Si la credencial de renovación expiró o fue revocada, limpiar sesión, ocultar biometría y pedir inicio manual con contraseña; si falla por red, conservar las credenciales y mostrar error permitiendo reintentar.
8. [RESUELTA] No se contempla la doble pulsación rápida sobre el botón de inicio de sesión ni la pulsación simultánea entre inicio de sesión manual y botón biométrico antes de activarse el estado de carga.
   RESPUESTA: Bloquear ambos botones (inicio de sesión manual y biometría) mientras haya una autenticación en curso.
9. [RESUELTA] No se contempla el escenario en que la biometría del dispositivo pasa a estado bloqueado por exceso de intentos fallidos a nivel de sistema operativo o se desactiva en Ajustes con la aplicación en segundo plano.
   RESPUESTA: Si la biometría del sistema está bloqueada, mostrar alerta indicando ingresar con correo y contraseña; si se desactiva en Ajustes, reevaluar y ocultar el botón biométrico.

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] `RNF-2` menciona explícitamente el término técnico "tokens", contraviniendo la regla de cero detalles técnicos en especificaciones funcionales establecida en `IA/SPECIFICATION.md` y respaldada por `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituido "tokens" por "credenciales de sesión".
11. [RESUELTA] Las tres decisiones ya respondidas abajo aún no están incorporadas en los criterios `RF`/`CA (EARS)` del cuerpo principal de esta spec; bajo el principio *"La spec manda"* de `IA/CONSTITUTION.md`, los requisitos principales deben reflejar esas decisiones antes de pasar a Plan/Implementación.
    RESPUESTA: Consolidadas todas las respuestas en los `RF`/`CA (EARS)`, `RNF`, `Casos límite` y `Criterios de finalización`.

### Clarificaciones previas respondidas
- [RESUELTA] Actualmente existen valores pre-rellenados por defecto en correo y contraseña al abrir la pantalla y un botón auxiliar de prueba de notificaciones: ¿deben eliminarse o restringirse exclusivamente a entornos de desarrollo antes de producción?
  RESPUESTA: por ahora el pre-rellenado de los campos y el boton de mostrar notiificacion se deben de mantener en desarrollo, en produccioneso se debe eliminar.
- [RESUELTA] Cuando la sesión previa guardada tiene credenciales caducadas y el usuario se autentica con biometría, ¿debe validarse o renovarse la sesión antes de entrar al panel principal o solicitar contraseña nuevamente?
  RESPUESTA: deberia renovarse la sesión por medio del refresh token
- [RESUELTA] ¿Se requiere mostrar mensajes diferenciados específicos para cuenta inactiva frente a credenciales inválidas?
  RESPUESTA: no, pedemos mostrar el mismo mensaje generico para no dar pistas a un atacante
