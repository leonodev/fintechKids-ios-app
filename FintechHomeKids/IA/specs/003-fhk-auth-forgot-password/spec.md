# 003 — Auth: Recuperación y restablecimiento de contraseña

## 1. Contexto y objetivo
Permitir que un padre o tutor que olvidó su contraseña solicite un código de recuperación por correo electrónico y establezca una nueva contraseña de acceso, recuperando el control de su cuenta familiar de forma segura y sin intervención manual de soporte.

## 2. Usuarios
- **Usuario no autenticado (Padre/Tutor existente):** Puede solicitar un código de recuperación indicando su correo, reenviar el código si no lo recibe, regresar al paso inicial para corregir el correo e introducir el código recibido junto con su nueva contraseña.

## 3. Historias de usuario
- **HU-1:** Como padre o tutor que olvidó su contraseña, quiero solicitar un código de recuperación a mi correo electrónico para poder restablecer mi acceso.
- **HU-2:** Como padre o tutor con un código de recuperación, quiero introducir el código y una nueva contraseña confirmada para actualizar mis credenciales y volver a iniciar sesión.

## 4. Requisitos funcionales

### RF-1: Solicitud de código de recuperación (Paso 1)
El usuario debe proporcionar el correo electrónico asociado a su cuenta familiar para recibir el código de recuperación sin exponer si la cuenta existe.
- **CA-1.1 (EARS):** Al iniciar el flujo, el sistema debe mostrar el formulario de solicitud de código con el campo de correo electrónico y una explicación localizada del proceso.
- **CA-1.2 (EARS):** Al evaluar el correo electrónico, el sistema debe recortar los espacios iniciales y finales, exigir formato estándar (`usuario@dominio.extensión` sin espacios internos) y normalizarlo a minúsculas al enviar la solicitud.
- **CA-1.3 (EARS):** Mientras el correo electrónico recortado esté vacío o no cumpla el formato estándar, el sistema debe mantener deshabilitado el botón de solicitud de código; cuando cumpla el formato estándar, debe habilitarlo.
- **CA-1.4 (EARS):** Donde la aplicación se ejecute en el entorno de Desarrollo, el sistema debe precargar el correo de prueba habilitando el botón correspondiente; donde se ejecute en los entornos de QA o Producción, el sistema debe iniciar el campo vacío.
- **CA-1.5 (EARS):** Cuando el usuario pulse solicitar código, el sistema debe mostrar un estado de carga y mantener deshabilitado el botón de solicitud mientras procesa el envío para impedir peticiones duplicadas.
- **CA-1.6 (EARS):** Cuando el servicio remoto complete la solicitud (independientemente de si el correo pertenece o no a una cuenta registrada), el sistema debe avanzar al Paso 2 mostrando un mensaje neutro localizado anti-enumeración indicando que, si el correo está registrado, recibirá un código de recuperación.

### RF-2: Restablecimiento de contraseña, reenvío y retroceso (Paso 2)
En el segundo paso, el usuario ingresa el código numérico recibido y define su nueva contraseña confirmada, pudiendo reenviar el código o regresar a corregir el correo.
- **CA-2.1 (EARS):** En el paso de restablecimiento, el sistema debe mostrar campos para código de recuperación (con teclado numérico restringido exclusivamente a dígitos `0-9` y un máximo de 6 dígitos), nueva contraseña (enmascarada) y confirmación de nueva contraseña (enmascarada), junto con la opción de reenviar código.
- **CA-2.2 (EARS):** Donde la aplicación se ejecute en el entorno de Desarrollo y exista un código de recuperación de prueba disponible, el sistema debe mostrarlo en pantalla; donde se ejecute en los entornos de QA o Producción, el sistema no debe mostrar ningún código de prueba en pantalla.
- **CA-2.3 (EARS):** Mientras el código de recuperación no contenga exactamente 6 dígitos numéricos (`0-9`), la nueva contraseña tenga menos de 8 caracteres o la confirmación no coincida exactamente con la nueva contraseña, el sistema debe mantener deshabilitado el botón de restablecimiento; cuando se cumplan las tres condiciones, debe habilitarlo.
- **CA-2.4 (EARS):** Cuando el usuario pulse la opción de reenviar código, el sistema debe solicitar nuevamente el envío para el correo normalizado e iniciar una espera de 60 segundos durante la cual la opción de reenvío permanece deshabilitada mostrando la cuenta regresiva.
- **CA-2.5 (EARS):** Cuando el usuario pulse volver atrás desde el Paso 2, el sistema debe regresar al Paso 1 conservando el correo electrónico previamente introducido para permitir su corrección.
- **CA-2.6 (EARS):** Cuando el usuario confirme el restablecimiento con datos válidos, el sistema debe mostrar un estado de carga deshabilitando las acciones del formulario y, una vez aprobado el cambio remotamente, limpiar cualquier sesión previa guardada en el dispositivo y mostrar una vista de confirmación exitosa con un botón para continuar que regrese a la pantalla de inicio de sesión.

### RF-3: Manejo de errores mediante modal contextual
Ante fallos en cualquiera de los pasos, el sistema informa mediante un modal localizado sin perder el paso ni los datos actuales.
- **CA-3.1 (EARS):** Si la solicitud de código en el Paso 1 falla por falta de conectividad o indisponibilidad temporal del servicio remoto, entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado y, al cerrarse, mantener al usuario en el Paso 1 conservando el correo escrito (sin avanzar al Paso 2).
- **CA-3.2 (EARS):** Si el restablecimiento o el reenvío de código en el Paso 2 falla (por código inválido, código expirado, nueva contraseña rechazada remotamente o fallo de conectividad), entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado y, al cerrarse, mantener al usuario en el Paso 2 para corregir los datos o solicitar un nuevo código.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos del asistente de recuperación (instrucciones, cuenta regresiva de reenvío, carga, modales de error y confirmación) deben estar disponibles en inglés (base), español, francés e italiano.
- **RNF-2 (Seguridad funcional):** La nueva contraseña y su confirmación deben ocultarse visualmente al escribir, la solicitud inicial no debe permitir enumeración de cuentas, en QA y Producción no deben exponerse ayudas ni códigos de prueba, y un cambio exitoso de contraseña debe invalidar credenciales locales previas para exigir inicio manual antes de reactivar biometría.
- **RNF-3 (Trazabilidad):** Los errores relevantes deben registrarse en analítica respetando la privacidad de los datos introducidos.

## 6. Casos límite
- **Correo no registrado en el Paso 1:** Avanza al Paso 2 con mensaje neutro sin revelar la inexistencia de la cuenta.
- **Error de red ocurrido en el Paso 1:** Muestra el modal de error sobre el Paso 1 y permanece en el Paso 1 conservando el correo escrito (nunca salta al Paso 2 sin haberse procesado la solicitud).
- **Código de recuperación expirado, incorrecto o no recibido:** Muestra el modal de error localizado en el Paso 2 permitiendo corregirlo o usar "Reenviar código" (con espera de 60 segundos entre reenvíos).
- **Retroceso desde el Paso 2 al Paso 1:** Conserva el correo escrito; si el usuario vuelve a pulsar atrás desde el Paso 1, regresa a la pantalla de inicio de sesión.
- **Sesión previa guardada en el dispositivo:** Al completarse el restablecimiento, se limpian las credenciales de sesión previas del dispositivo para que en `001` no pueda entrarse con biometría antigua sin autenticarse primero con la nueva contraseña.
- **Doble pulsación o cancelación al salir:** Los botones de envío se bloquean durante la carga; si el usuario abandona la pantalla con una operación en curso, finaliza silenciosamente.

## 7. Fuera de alcance
- Cambio de contraseña estando ya autenticado desde el perfil.
- Recuperación mediante SMS o preguntas de seguridad.
- Recuperación o cambio del PIN parental desde este flujo.

## 8. Criterios de finalización
- El flujo guía en dos pasos: solicitud de código por correo normalizado (con respuesta neutra anti-enumeración) y confirmación de código numérico de 6 dígitos + nueva contraseña de al menos 8 caracteres.
- El correo pre-rellenado y el código de prueba en pantalla aparecen exclusivamente en Desarrollo y quedan eliminados en QA y Producción.
- Los errores se notifican mediante modal localizado manteniendo al usuario en el paso exacto donde ocurrió el fallo (Paso 1 o Paso 2), con opción de reenvío de código cada 60 s y retroceso del Paso 2 al Paso 1.
- Un restablecimiento exitoso limpia cualquier sesión local previa, muestra la vista de confirmación y devuelve al inicio de sesión.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-2.2` exige que la nueva contraseña cumpla "la longitud mínima" y que el código no esté vacío, pero no especifica el número exacto de caracteres mínimos de la contraseña ni el formato o longitud esperada del código de recuperación.
   RESPUESTA: Nueva contraseña de mínimo 8 caracteres (igual que `002`), correo normalizado igual que `001`/`002` y código de recuperación de exactamente 6 dígitos numéricos (`0-9`) con teclado numérico.
2. [RESUELTA] `CA-3.2` indica que al pulsar reintento se debe "permitir retomar el flujo", sin definir en un criterio `CA` explícito a qué paso regresa cuando falla el Paso 1 frente a cuando falla el Paso 2, ni si se conservan los valores previamente escritos.
   RESPUESTA: Mostrar modal de error localizado sobre el paso actual: si falla el Paso 1 permanece en el Paso 1 conservando el correo; si falla el Paso 2 permanece en el Paso 2 conservando los datos para corregir o reintentar.
3. [RESUELTA] No se especifica qué respuesta funcional debe recibir el usuario en el Paso 1 cuando introduce un correo con formato válido que no pertenece a ninguna cuenta registrada.
   RESPUESTA: Mantener anti-enumeración (coherente con `001` y `002`): avanzar igualmente al Paso 2 con mensaje neutro ("Si el correo está registrado, enviaremos un código"), mostrando error en Paso 1 solo ante fallos de conectividad o indisponibilidad.

### (2) Contradicciones entre requisitos
4. [RESUELTA] El caso límite *"Error ocurrido en el paso 1"* exige regresar al paso de solicitud de código al reintentar, lo que contradice el comportamiento actual detectado donde pulsar reintentar tras un error del Paso 1 avanza directamente al Paso 2 sin haberse emitido ningún código.
   RESPUESTA: Corregido en `CA-3.1`: un error en el Paso 1 muestra el modal de error y mantiene al usuario en el Paso 1 sin saltar al Paso 2.
5. [RESUELTA] `RF-3` presenta los errores mediante una vista de error dedicada con botón de reintento (`CA-3.1`), mientras que los otros flujos hermanos de autenticación (`001` `CA-4.1` y `002` `CA-3.3`) especifican modales informativos para errores de formulario/red.
   RESPUESTA: Unificado con `001` y `002` mediante modal informativo de error localizado sobre el paso activo.

### (3) Casos límite no cubiertos
6. [RESUELTA] No se contempla la opción de reenviar un nuevo código desde el Paso 2 cuando el correo no llega o el código caduca, ni el tiempo de vigencia o límite de intentos de validación del código.
   RESPUESTA: Incluir en el Paso 2 la acción "Reenviar código" con espera de 60 segundos entre reenvíos.
7. [RESUELTA] No se especifica el comportamiento de la navegación hacia atrás estando en el Paso 2 (si retrocede al Paso 1 para cambiar el correo o sale directamente a la pantalla de inicio de sesión).
   RESPUESTA: El botón Atrás desde el Paso 2 regresa al Paso 1 conservando el correo escrito.
8. [RESUELTA] No se especifica qué ocurre con una eventual sesión previa guardada en el dispositivo (usada para biometría en `001`) después de restablecer exitosamente la contraseña de esa cuenta.
   RESPUESTA: Al restablecer la contraseña con éxito, limpiar cualquier sesión previa guardada en el dispositivo para exigir inicio de sesión manual con la nueva contraseña antes de reactivar biometría.
9. [RESUELTA] No se especifica qué ocurre si la nueva contraseña elegida es idéntica a la contraseña anterior.
   RESPUESTA: El rechazo por repetir contraseña anterior lo determina el servicio remoto y, si ocurre, se informa mediante el modal localizado en el Paso 2 (`CA-3.2`).

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] En el comportamiento actual existe un correo precargado al abrir la pantalla y se expone visualmente en pantalla un código de recuperación de depuración devuelto en la respuesta; ninguno de estos comportamientos figura en los `RF` ni está restringido por entorno, vulnerando *"La spec manda"* y los principios de seguridad de `IA/CONSTITUTION.md`.
    RESPUESTA: Restringir correo pre-rellenado y visualización del código de prueba exclusivamente a Desarrollo, eliminándolos en QA y Producción (igual que en `001`), y bloquear botones durante la carga.
11. [RESUELTA] `CA-2.3` menciona explícitamente al "servidor", introduciendo vocabulario técnico de infraestructura contrario a `IA/SPECIFICATION.md` y `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituido "servidor" por lenguaje funcional ("servicio remoto" / "aprobado el cambio remotamente").
