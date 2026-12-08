# 002 — Auth: Registro de cuenta familiar

## 1. Contexto y objetivo
Permitir que un nuevo padre o tutor cree una cuenta familiar en FintechHomeKids definiendo el nombre de su familia, correo electrónico, contraseña y un PIN parental de aprobación, para comenzar posteriormente a iniciar sesión, registrar miembros y gestionar tareas, metas y recompensas.

## 2. Usuarios
- **Usuario no autenticado (Nuevo Padre/Tutor):** Puede completar el formulario de registro familiar, enviar la solicitud de alta o cancelar el regreso confirmando si ya había escrito datos.

## 3. Historias de usuario
- **HU-1:** Como nuevo padre o tutor, quiero crear una cuenta familiar con mi correo, contraseña, nombre de familia y PIN de aprobación para empezar a usar la aplicación con mis hijos.

## 4. Requisitos funcionales

### RF-1: Captura de datos familiares y credenciales
El sistema debe recopilar la información mínima para constituir la unidad familiar y proteger la aprobación parental.
- **CA-1.1 (EARS):** El sistema debe presentar campos para nombre de familia, correo electrónico, contraseña (enmascarada), confirmación de contraseña (enmascarada) y PIN de aprobación de tareas (enmascarado), además de un texto informativo localizado sobre el uso del correo.
- **CA-1.2 (EARS):** En el campo de PIN de aprobación, el sistema debe presentar teclado numérico y restringir la entrada exclusivamente a dígitos numéricos (`0-9`) con un máximo de 4 dígitos.

### RF-2: Normalización y validación previa al registro
El envío solo debe permitirse cuando todos los campos cumplen las reglas exactas de formato, longitud y coincidencia.
- **CA-2.1 (EARS):** Al evaluar el formulario, el sistema debe recortar los espacios iniciales y finales tanto del nombre de familia como del correo electrónico, y normalizar el correo electrónico a minúsculas al momento de enviar el alta.
- **CA-2.2 (EARS):** Mientras el nombre de familia recortado tenga menos de 2 o más de 50 caracteres, el correo recortado no cumpla el formato estándar (`usuario@dominio.extensión` sin espacios internos), el PIN de aprobación no contenga exactamente 4 dígitos numéricos (`0-9`), la contraseña tenga menos de 8 caracteres o la confirmación no coincida exactamente con la contraseña, el sistema debe mantener deshabilitado el botón de registro.
- **CA-2.3 (EARS):** Cuando el nombre de familia recortado tenga entre 2 y 50 caracteres, el correo cumpla el formato estándar, el PIN tenga exactamente 4 dígitos numéricos y la contraseña de al menos 8 caracteres coincida con su confirmación, el sistema debe habilitar el botón de registro.

### RF-3: Confirmación de registro y resultado
Al enviar el formulario, el sistema registra la cuenta familiar evitando envíos duplicados y comunica el resultado protegiendo la privacidad.
- **CA-3.1 (EARS):** Cuando el usuario pulse registrar, el sistema debe mostrar un estado de carga y mantener deshabilitado el botón de registro mientras procesa el alta para impedir envíos duplicados.
- **CA-3.2 (EARS):** Cuando el registro se complete con éxito, el sistema debe mostrar un modal de éxito (sin almacenar aún datos familiares locales en el dispositivo, los cuales se resguardarán al iniciar sesión) que, al confirmarse, regrese al usuario a la pantalla de inicio de sesión.
- **CA-3.3 (EARS):** Si el registro es rechazado por conflicto de cuenta o correo ya existente, entonces el sistema debe mostrar un modal informativo con un mensaje neutro localizado anti-enumeración (indicando verificar los datos o iniciar sesión si ya dispone de una cuenta) y permitir cerrarlo sin perder los datos del formulario.
- **CA-3.4 (EARS):** Si el registro falla por falta de conectividad o indisponibilidad temporal del servicio remoto, entonces el sistema debe mostrar un modal de error con el mensaje localizado correspondiente y permitir cerrarlo para reintentar.

### RF-4: Protección ante salida accidental del formulario
- **CA-4.1 (EARS):** Cuando el usuario pulse volver atrás y todos los campos del formulario estén vacíos, el sistema debe regresar inmediatamente a la pantalla anterior.
- **CA-4.2 (EARS):** Cuando el usuario pulse volver atrás habiendo introducido texto en al menos un campo del formulario, el sistema debe mostrar un modal de confirmación preguntando si desea descartar el registro en curso antes de abandonar la pantalla.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos visibles (etiquetas, instrucciones, carga y modales) deben respetar el idioma configurado (inglés base, español, francés o italiano).
- **RNF-2 (Seguridad funcional):** La contraseña, su confirmación y el PIN parental deben ocultarse visualmente durante la escritura, y los mensajes de error no deben permitir enumeración de correos registrados.
- **RNF-3 (Trazabilidad):** Los errores reportables deben enviarse a analítica sin incluir contraseñas ni el PIN introducido.

## 6. Casos límite
- **Doble pulsación en registrar:** Mientras la solicitud de alta está en curso, el botón de registro permanece deshabilitado ignorando pulsaciones repetidas.
- **Nombre de familia o correo con espacios:** Los espacios iniciales y finales se recortan; si el nombre de familia contiene únicamente espacios, su longitud útil es `0` y el botón de registro permanece deshabilitado.
- **Intento de pegar letras o más de 4 caracteres en el PIN:** La validación exige exactamente 4 dígitos numéricos (`0-9`), alineada con la validación parental de tareas (`017`).
- **Salida accidental con datos escritos:** Se solicita confirmación explícita antes de descartar los campos rellenados.
- **Cancelación en curso:** Si el usuario confirma abandonar la pantalla mientras se procesa el registro, la operación cancelada finaliza silenciosamente sin abrir modales de error.

## 7. Fuera de alcance
- Verificación de correo electrónico mediante enlace o código durante el registro.
- Alta de miembros (hijos) dentro del mismo formulario de registro inicial.
- Inicio de sesión automático directo al panel principal tras registrarse (el flujo regresa a inicio de sesión sin guardar estado local previo).

## 8. Criterios de finalización
- El botón de registro permanece deshabilitado hasta cumplir todas las reglas: nombre de familia de 2 a 50 caracteres útiles, correo válido normalizado, PIN de exactamente 4 dígitos numéricos y contraseña de mínimo 8 caracteres coincidente con su confirmación.
- Un registro válido muestra confirmación de éxito y devuelve al usuario al inicio de sesión sin dejar datos parciales guardados localmente en el dispositivo.
- Un correo ya registrado recibe un mensaje neutro anti-enumeración localizado, y un fallo de red permite reintentar conservando los datos introducidos.
- Volver atrás con datos escritos solicita confirmación previa.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-2.1` indica que la contraseña debe superar "el mínimo de caracteres requerido", pero no especifica el número exacto de caracteres exigidos (en el comportamiento actual se exige estrictamente más de 6, es decir, 7 o más) ni si existen reglas de complejidad adicionales.
   RESPUESTA: Exigir mínimo 8 caracteres (cualquier carácter válido), alineando luego este mismo mínimo en recuperación de contraseña (`003`).
2. [RESUELTA] `CA-2.1` solo exige que el PIN de aprobación no esté vacío, sin definir longitud exacta, longitud máxima ni restricción a caracteres exclusivamente numéricos.
   RESPUESTA: Exigir exactamente 4 dígitos numéricos (`0-9`) con teclado numérico, unificando esta regla con la aprobación parental en `017`.
3. [RESUELTA] No se definen límites de longitud mínima y máxima ni caracteres permitidos para el campo "nombre de familia".
   RESPUESTA: Recortar espacios iniciales/finales en el nombre de familia exigiendo entre 2 y 50 caracteres útiles (solo espacios mantiene el botón deshabilitado) y aplicar al correo la misma regla de `001` (recorte, minúsculas y `usuario@dominio.extensión`).
4. [RESUELTA] `CA-3.2` y `7. Fuera de alcance` recogen el retorno a la pantalla de inicio de sesión tras registrarse como reflejo del estado actual, quedando pendiente confirmar si ese es el flujo definitivo frente a entrada directa autenticada.
   RESPUESTA: Tras el modal de éxito regresar a Inicio de sesión sin inicio automático de sesión.

### (2) Contradicciones entre requisitos
5. [RESUELTA] `CA-2.1` permite registrar cualquier PIN no vacío (por ejemplo, de 1 a 3 caracteres), lo cual contradice la spec `017` (`CA-2.2`), donde el botón para aprobar tareas permanece deshabilitado mientras el PIN tenga menos de 4 caracteres, dejando imposible aprobar tareas a quien haya registrado un PIN más corto.
   RESPUESTA: Unificado a exactamente 4 dígitos numéricos (`0-9`) tanto en `002` como en `017`.
6. [RESUELTA] `CA-3.2` exige almacenar localmente el nombre de la familia al completar el registro aunque el usuario aún no ha iniciado sesión, mientras que `001` (`CA-2.2`) establece que el nombre de familia y el PIN parental se reciben y almacenan al iniciar sesión; si tras registrarse se inicia sesión con otra cuenta o falla el guardado posterior, ambos estados colisionan.
   RESPUESTA: No guardar datos familiares locales durante el registro; `001` los guardará de forma completa al autenticarse.
7. [RESUELTA] `CA-3.3` contempla mostrar un mensaje específico por "correo ya existente", lo que entra en tensión con la política de privacidad anti-enumeración de cuentas acordada en `001`.
   RESPUESTA: Mostrar un mensaje neutro anti-enumeración ("No fue posible completar el registro. Verifica los datos o inicia sesión si ya tienes cuenta"), coherente con `001`.

### (3) Casos límite no cubiertos
8. [RESUELTA] No se especifica protección frente a doble pulsación rápida del botón de registro antes de que aparezca el indicador de carga.
   RESPUESTA: Bloquear el botón de registro mientras la solicitud está en carga.
9. [RESUELTA] No se especifica si al navegar hacia atrás accidentalmente con el formulario parcialmente completado se descartan los datos inmediatamente o se solicita confirmación.
   RESPUESTA: Pedir confirmación mediante modal al pulsar volver atrás si hay campos escritos.
10. [RESUELTA] En el caso límite *"Fallo al guardar el nombre familiar localmente tras alta remota"*, la cuenta ya habría quedado creada remotamente; si el usuario reintenta en el mismo formulario según `8. Criterios de finalización`, recibirá error de correo ya existente.
    RESPUESTA: Eliminado el guardado local prematuro en registro; el guardado local ocurre al iniciar sesión en `001`.

### (4) Conflictos con `IA/CONSTITUTION.md`
11. [RESUELTA] El caso límite *"Espacios en blanco"* utiliza una formulación abierta ("el botón no debe habilitarse o debe validarse adecuadamente"), incompatible con *"La spec manda"* de `IA/CONSTITUTION.md`, que prohíbe dejar decisiones abiertas a interpretación durante la implementación.
    RESPUESTA: Regla cerrada en `CA-2.1` y `CA-2.2`: recorte de espacios iniciales/finales; solo espacios equivale a longitud `0` y mantiene el botón deshabilitado.
