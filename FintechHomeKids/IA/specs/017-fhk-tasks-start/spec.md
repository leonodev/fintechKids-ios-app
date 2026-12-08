# 017 — Tasks: Realización de tarea y aprobación parental

## 1. Contexto y objetivo
Permitir que un miembro (hijo/menor) ejecute una tarea seleccionada cronometrando el tiempo real dedicado —incluso si la pantalla se bloquea por inactividad— y que, una vez detenido el cronómetro con al menos 1 segundo registrado, el padre o tutor visualice dicho tiempo dedicado, valide la finalización mediante su PIN parental numérico de 4 dígitos y elija la modalidad (Tiempo o KidsCoins) y el destino del cobro (`014`).

## 2. Usuarios
- **Miembro (Hijo/Menor):** Visualiza el nombre, la descripción opcional y los premios localizados de la tarea, e inicia/detiene/reanuda/reinicia el cronómetro de realización o cancela la actividad.
- **Padre/Tutor:** Verifica el tiempo cronometrado por su hijo, aprueba la tarea introduciendo su PIN parental de 4 dígitos y elige cómo recibirá el miembro la recompensa.

## 3. Historias de usuario
- **HU-1:** Como miembro de la familia, quiero iniciar y detener un cronómetro mientras hago mi tarea para mostrar en pantalla a mi padre/tutor el tiempo que le dediqué antes de pedir aprobación.
- **HU-2:** Como padre/tutor, quiero ver el tiempo cronometrado y validar con mi PIN numérico secreto de 4 dígitos cuando mi hijo termina una tarea para asegurar que solo yo pueda autorizar la entrega de la recompensa.
- **HU-3:** Como padre/tutor junto con mi hijo, quiero elegir si la recompensa aprobada se cobrará en Tiempo o en KidsCoins y si irá a ahorros, canje de recompensa o meta.

## 4. Requisitos funcionales

### RF-1: Información de tarea, cronómetro de dedicación y cancelación protegida
- **CA-1.1 (EARS):** Al abrir la pantalla de inicio de tarea, si no existe PIN parental disponible localmente por sesión incompleta o corrupta, entonces el sistema debe limpiar la sesión local, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`); en caso contrario, debe mostrar el nombre de la tarea, su descripción opcional (colapsando su espacio si está vacía), los premios otorgados en Tiempo y en KidsCoins con sus unidades reales localizadas, un cronómetro interactivo (Iniciar, Detener y Reiniciar) y botones de Cancelar y Aprobar.
- **CA-1.2 (EARS):** Mientras el cronómetro esté en marcha o su tiempo detenido registrado sea inferior a `1` segundo, el sistema debe mantener deshabilitado el botón de Aprobar.
- **CA-1.3 (EARS):** Cuando el usuario pulse Iniciar en el cronómetro, el sistema debe comenzar (o reanudar acumulando sobre el tiempo detenido previo) la medición basada en la marca temporal real de inicio —de modo que si la pantalla del dispositivo se bloquea por inactividad con el cronómetro activo, al desbloquear refleje automáticamente el tiempo real total transcurrido—, deshabilitar Aprobar y registrar el evento de inicio en analítica.
- **CA-1.4 (EARS):** Cuando el miembro pulse Detener y el tiempo acumulado sea mayor o igual a `1` segundo, el sistema debe almacenar ese tiempo dedicado, habilitar el botón de Aprobar, mostrar la opción de Reiniciar y registrar el evento de detención en analítica.
- **CA-1.5 (EARS):** Cuando el cronómetro esté detenido con tiempo mayor que cero y el usuario pulse Reiniciar, el sistema debe restablecer el contador y el tiempo dedicado a `0` y deshabilitar nuevamente el botón de Aprobar.
- **CA-1.6 (EARS):** Cuando el usuario pulse Cancelar o volver atrás, si el cronómetro está en marcha o acumula tiempo mayor que cero, entonces el sistema debe solicitar confirmación localizada antes de descartar el progreso y regresar al listado de tareas (`015`); si el tiempo es `0` y no está corriendo, debe regresar directamente a `015`.

### RF-2: Validación parental mediante PIN numérico de 4 dígitos
- **CA-2.1 (EARS):** Cuando el usuario pulse Aprobar, el sistema debe limpiar cualquier texto previo del campo de PIN y mostrar el modal de validación parental presentando el tiempo dedicado cronometrado por el miembro, un campo numérico exclusivo (`0–9`) enmascarado con longitud exacta de `4` dígitos y un botón de Continuar.
- **CA-2.2 (EARS):** Mientras el PIN introducido no contenga exactamente `4` dígitos numéricos o exista un bloqueo temporal activo por intentos fallidos, el sistema debe mantener deshabilitado el botón de Continuar.
- **CA-2.3 (EARS):** Cuando el usuario pulse Continuar y el PIN introducido NO coincida con el PIN parental resguardado, el sistema debe limpiar el campo, incrementar el contador de fallos y mostrar un aviso toast localizado manteniendo el modal abierto; al alcanzar `5` intentos fallidos consecutivos, debe activar un bloqueo temporal de `30` segundos con aviso localizado antes de permitir nuevos intentos.
- **CA-2.4 (EARS):** Cuando el PIN introducido coincida con el PIN parental resguardado, el sistema debe reiniciar el contador de fallos, limpiar el PIN en memoria, descartar cualquier aviso toast previo y abrir el modal de selección de cobro de recompensa (`RF-3`).
- **CA-2.5 (EARS):** Cuando el usuario cierre manualmente el modal de validación de PIN sin completarlo, el sistema debe limpiar el PIN escrito y devolver la pantalla a su estado operativo normal conservando el tiempo cronometrado.

### RF-3: Selección de modalidad y destino de la recompensa
- **CA-3.1 (EARS):** En el modal de confirmación de recompensa, el sistema debe mostrar los premios de la tarea con sus unidades reales localizadas, un selector excluyente entre Tiempo o KidsCoins y tres acciones de destino: Enviar a ahorros, Canjear por recompensas y Asignar a mis metas.
- **CA-3.2 (EARS):** Si el usuario cierra manualmente este modal sin elegir destino, el sistema debe volver al estado operativo conservando el tiempo cronometrado y exigir nuevamente la validación del PIN parental (`RF-2`) si vuelve a pulsar Aprobar.
- **CA-3.3 (EARS):** Si el usuario pulsa cualquier acción de destino sin haber seleccionado Tiempo o KidsCoins, entonces el sistema debe mostrar un aviso toast localizado indicando que falta seleccionar el tipo de recompensa.
- **CA-3.4 (EARS):** Cuando el usuario haya elegido Tiempo o KidsCoins y pulse un destino, el sistema debe cerrar el modal y navegar al flujo de cobro de recompensa (`014`) pasando la tarea, el miembro, el tipo elegido y el destino seleccionado.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los títulos, unidades reales de tiempo/KidsCoins (con concordancia singular/plural), controles del reloj, confirmaciones de salida, mensajes de PIN/bloqueo temporal, avisos toast y opciones de cobro deben observar el idioma activo (`en` base, `es`, `fr` o `it`).
- **RNF-2 (Seguridad funcional):** El PIN parental debe ser estrictamente numérico de `4` dígitos, mostrarse enmascarado, limpiarse al cerrar/aprobar, limitar ataques de prueba repetida (`5` fallos → `30` s de bloqueo) y volver a exigirse si se descarta el modal posterior de cobro.
- **RNF-3 (Trazabilidad):** Las acciones de inicio y detención del cronómetro de tarea deben registrarse como eventos de analítica.

## 6. Casos límite
- **Bloqueo automático de pantalla durante la tarea:** Al reabrir/desbloquear con el cronómetro en marcha, el contador refleja el tiempo real total transcurrido desde la marca de inicio sin perder el progreso del menor.
- **Reanudar frente a Reiniciar tras detener:** Iniciar de nuevo acumula sobre el tiempo previo (deshabilitando Aprobar mientras corre); Reiniciar pone el tiempo en `0` y deshabilita Aprobar.
- **Pulsación de Cancelar o Atrás con tiempo `> 0`:** Solicita confirmación localizada antes de perder el tiempo cronometrado.
- **Cierre manual del modal de PIN o del modal de cobro:** Limpia siempre el PIN introducido, conserva el tiempo cronometrado y, si se cerró el modal de cobro sin elegir destino, exige de nuevo el PIN al volver a pulsar Aprobar.
- **5 intentos fallidos consecutivos de PIN:** Bloquea nuevos intentos durante `30` segundos informando de forma localizada.
- **PIN parental ausente por sesión corrupta:** Limpia la sesión local y redirige a Inicio de sesión (`001`).

## 7. Fuera de alcance
- Notificaciones locales programadas cuando se alcance un umbral concreto de tiempo en segundo plano.
- Almacenamiento histórico permanente en el servicio remoto del tiempo exacto medido por el cronómetro una vez cobrada la tarea.
- Aprobación remota desde otro dispositivo distinto al que utiliza el miembro.

## 8. Criterios de finalización
- Se muestran el nombre, la descripción opcional y las unidades reales localizadas de la tarea; Aprobar solo se habilita con el cronómetro detenido y `>= 1` segundo registrado (calculando tiempo real tras bloqueo de pantalla y pidiendo confirmación al cancelar con tiempo `> 0`).
- El modal de PIN muestra el tiempo dedicado, exige exactamente `4` dígitos numéricos, limpia su contenido al cerrar o acertar, bloquea `30` s tras `5` fallos y vuelve a exigirse si se cierra el modal de cobro sin elegir destino.
- Elegir modalidad (Tiempo o KidsCoins) y destino (ahorros, recompensas o metas) navega a `014` con todos los datos necesarios.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-1.3` exige "almacenar ese tiempo dedicado" al detener el cronómetro, pero ni `RF-2`, ni `RF-3`, ni `014` especifican dónde se muestra o para qué se utiliza dicho valor almacenado, ni si basta con 1 segundo cronometrado para habilitar la aprobación.
   RESPUESTA: Habilitar *"Aprobar"* únicamente con el reloj detenido y `>= 1` segundo registrado (`CA-1.2` y `CA-1.4`), y mostrar dicho tiempo cronometrado dentro del modal de validación de PIN parental (`CA-2.1`).
2. [RESUELTA] `CA-1.1` incluye los controles de iniciar, detener y reiniciar el cronómetro, pero ningún `CA` define el comportamiento al reanudar tras detener ni el efecto exacto de pulsar reiniciar sobre el tiempo dedicado previo y el estado del botón de aprobar (`CA-1.2`).
   RESPUESTA: Al reanudar tras detener se acumula sobre el tiempo previo (deshabilitando *"Aprobar"* mientras corre, `CA-1.3`); al pulsar Reiniciar (con reloj detenido) vuelve a `0` y deshabilita *"Aprobar"* (`CA-1.5`).
3. [RESUELTA] `CA-2.2` exige que el PIN no tenga "menos de 4 caracteres", sin definir si tiene longitud máxima exacta (por ejemplo, exactamente 4 dígitos) ni si el campo acepta únicamente dígitos numéricos.
   RESPUESTA: Coherente con `002` y `006`: PIN numérico exclusivo de exactamente `4` dígitos (`0–9`, `CA-2.1` y `CA-2.2`).
4. [RESUELTA] Existen acciones internas de inicio y detención de tarea sin comportamiento funcional documentado en los `RF` (sin definir si corresponden a eventos de analítica o persistencia).
   RESPUESTA: Registrar en analítica los eventos de inicio y detención del cronómetro de tarea (`CA-1.3`, `CA-1.4` y `RNF-3`).

### (2) Contradicciones entre requisitos
5. [RESUELTA] `CA-2.2` bloquea el botón de continuar si el PIN tiene menos de 4 caracteres, contradiciendo directamente la spec `002` (`CA-2.1`), que permite registrar una cuenta familiar con un PIN de aprobación de cualquier longitud no vacía (1 a 3 caracteres).
   RESPUESTA: Estandarizado transversalmente con `002` y `006`: el PIN parental es siempre de exactamente `4` dígitos numéricos en toda la aplicación.
6. [RESUELTA] `HU-1` establece que el miembro usa el temporizador "para demostrar el tiempo que le dediqué antes de pedir aprobación", pero ni `RF-2` (modal de PIN) ni `RF-3` (modal de selección de recompensa) especifican mostrar al padre el tiempo registrado en el momento de aprobar.
   RESPUESTA: Mostrar explícitamente el tiempo dedicado cronometrado dentro del modal de validación de PIN parental (`CA-2.1`).

### (3) Casos límite no cubiertos
7. [RESUELTA] `CA-2.3` permite reintentar el PIN parental indefinidamente sin límite de intentos ni bloqueo temporal, exponiendo el PIN de 4 dígitos a intentos repetidos por parte del menor que sostiene el dispositivo.
   RESPUESTA: Aplicar un bloqueo temporal de `30` segundos con aviso localizado tras `5` intentos fallidos consecutivos (`CA-2.3` y `RNF-2`).
8. [RESUELTA] No se especifica en `RF-2` que el texto del PIN introducido se borre automáticamente al cerrar o reabrir el modal de validación o tras aprobar con éxito (actualmente permanece escrito).
   RESPUESTA: Limpiar automáticamente el PIN escrito siempre que se abra, cierre, falle o acierte el modal (`CA-2.1`, `CA-2.3`, `CA-2.4` y `CA-2.5`).
9. [RESUELTA] Aunque `7. Fuera de alcance` excluye ejecución en segundo plano o notificaciones locales, no se especifica qué ocurre con el cronómetro visible cuando la pantalla del dispositivo se bloquea automáticamente por inactividad mientras el menor realiza una tarea larga (si se pausa, pierde la cuenta o calcula el tiempo transcurrido al desbloquear).
   RESPUESTA: Si la pantalla se bloquea con el cronómetro en marcha, al desbloquear se calcula y muestra el tiempo real transcurrido desde la marca de inicio (`CA-1.3`).
10. [RESUELTA] `CA-1.4` cierra inmediatamente la pantalla al pulsar cancelar sin solicitar confirmación aunque el menor lleve tiempo acumulado en el cronómetro.
    RESPUESTA: Si se pulsa Cancelar o Atrás con el cronómetro activo o tiempo acumulado `> 0`, pedir confirmación localizada antes de salir a `015` (`CA-1.6`).
11. [RESUELTA] Si el usuario cierra manualmente el modal de selección de recompensa (`CA-3.1`) después de haber validado el PIN, no se especifica si al volver a pulsar "Aprobar" debe exigirse nuevamente el PIN parental.
    RESPUESTA: Volver a exigir el PIN parental si se cierra el modal de selección de cobro sin elegir destino (`CA-3.2`).

### (4) Conflictos con `IA/CONSTITUTION.md`
12. [RESUELTA] Tres casos límite de la sección 6 (*"PIN padre ausente en dispositivo"*, *"Reinicio del cronómetro tras haberlo detenido"* y *"Reutilización del PIN en pantalla"*) están redactados como recomendaciones o evaluaciones abiertas ("debe garantizarse... o un respaldo", "Debe evaluarse si...", "conviene limpiar..."), infringiendo *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Cerradas las tres reglas como criterios normativos obligatorios en `CA-1.1` (redirección a `001` ante PIN ausente por sesión corrupta), `CA-1.5` (reinicio a `0` deshabilitando Aprobar) y `CA-2.1`/`CA-2.5` (limpieza obligatoria del PIN).
13. [RESUELTA] En `7. Fuera de alcance` se menciona "servidor", término técnico vetado en especificaciones funcionales por `IA/SPECIFICATION.md` e `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituido "servidor" por "servicio remoto" en `7. Fuera de alcance`.
