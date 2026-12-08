# 014 — Rewards: Cobro de recompensa y Golden Ticket

## 1. Contexto y objetivo
Permitir que, tras completar y aprobar una tarea con PIN parental, el miembro (acompañado por su padre o tutor) materialice de forma segura su premio eligiendo entre tres destinos completos en alcance: enviarlo a sus ahorros (Tiempo o KidsCoins), canjearlo (sumando premio de la tarea y saldo ahorrado) por una recompensa familiar obteniendo un Golden Ticket cerrable, o asignarlo a una de sus metas activas acreditando cualquier sobrante en ahorros.

## 2. Usuarios
- **Miembro (Hijo/Menor) y Padre/Tutor:** Seleccionan y confirman el cobro de la recompensa generada por la tarea aprobada; en caso de canje por premio, visualizan y cierran el Golden Ticket generado.

## 3. Historias de usuario
- **HU-1:** Como miembro de la familia, quiero enviar las KidsCoins o el tiempo ganado por mi tarea (o rescatarlo allí si no hay metas/recompensas disponibles) a mi cuenta de ahorros para acumular saldo utilizable en futuros canjes.
- **HU-2:** Como miembro de la familia, quiero canjear mi saldo disponible más lo ganado en la tarea por una recompensa alcanzable, conservando cualquier diferencia sobrante en ahorros y recibiendo un Golden Ticket digital como comprobante.
- **HU-3:** Como miembro de la familia, quiero asignar lo ganado a una de mis metas activas y que cualquier excedente sobre el 100 % se sume a mis ahorros.

## 4. Requisitos funcionales

### RF-1: Carga de contexto, conversión de unidades y protección del premio aprobado
- **CA-1.1 (EARS):** Al abrir la pantalla de cobro, el sistema debe mostrar un estado de carga y consultar en paralelo el saldo actual del miembro, las metas familiares, el progreso de metas del miembro y el catálogo de recompensas familiares.
- **CA-1.2 (EARS):** Si falla cualquiera de las consultas iniciales, entonces el sistema debe mostrar una vista o modal de error localizado con opción de reintentar permaneciendo en `014`, sin regresar nunca automáticamente al panel principal para no perder el cobro de la tarea ya aprobada con PIN.
- **CA-1.3 (EARS):** Para todas las comparaciones, restas, aportes a metas y actualizaciones de saldo en modalidad Tiempo, el sistema debe aplicar la tabla de equivalencia estándar definida en `013`: `1 hora = 1 h`, `1 día = 24 h`, `1 semana = 168 h` (`7 días`) y `1 mes = 720 h` (`30 días`).
- **CA-1.4 (EARS):** Si el usuario pulsa volver atrás antes de haber completado el cobro, entonces el sistema debe mostrar un modal de confirmación localizado advirtiendo que saldrá sin cobrar el premio aprobado y permitiendo cancelar para permanecer en `014`.

### RF-2: Envío a ahorros (Tiempo o KidsCoins)
- **CA-2.1 (EARS):** Donde el modo de cobro sea enviar a ahorros, el sistema debe mostrar el saldo actual del miembro en la modalidad elegida (Tiempo o KidsCoins), un texto explicativo con la cantidad ganada, un banner ilustrativo y una casilla localizada que confirma el acuerdo de guardar ese premio en su cuenta de ahorros familiar.
- **CA-2.2 (EARS):** Mientras la casilla de aceptación del acuerdo de ahorro no esté marcada, el sistema debe mantener deshabilitado el botón de continuar.
- **CA-2.3 (EARS):** Cuando la casilla esté marcada y el usuario pulse continuar, el sistema debe bloquear inmediatamente el botón contra pulsaciones repetidas, sumar al saldo de ahorros del miembro las KidsCoins o las horas equivalentes otorgadas por la tarea y mostrar el modal de resultado.

### RF-3: Canje por recompensas (usando ahorro + tarea) y emisión de Golden Ticket
- **CA-3.1 (EARS):** Donde el modo de cobro sea canjear por recompensas, el sistema debe calcular el total disponible sumando el saldo actual en ahorros del miembro más el premio otorgado por la tarea aprobada (en horas equivalentes o en KidsCoins, según la modalidad) y mostrar únicamente las recompensas cuyo costo sea menor o igual a dicho total disponible.
- **CA-3.2 (EARS):** Si ninguna recompensa es alcanzable con el total disponible o el catálogo está vacío, entonces el sistema debe mostrar un estado vacío localizado con animación, soporte de recarga mediante `pull-to-refresh` y un botón destacado localizado *"Enviar a mis ahorros"* que cambie la pantalla en el acto al modo Envío a ahorros (`RF-2`) sin perder el premio aprobado.
- **CA-3.3 (EARS):** Cuando el usuario seleccione una recompensa elegible, el sistema debe mostrar un modal de confirmación completamente localizado en el idioma activo (sin textos fijos en español) indicando el costo a canjear, el nombre de la recompensa y cualquier saldo sobrante que quedará en ahorros.
- **CA-3.4 (EARS):** Cuando el usuario confirme el canje, el sistema debe bloquear la acción frente a doble envío, mostrar carga, actualizar el saldo de ahorros del miembro con la diferencia sobrante (`(saldo actual + premio de tarea) - costo de la recompensa`), generar un código numérico único de comprobante, registrar y enviar el Golden Ticket al correo del padre con destinatario, tarea, recompensa y valor reclamado, y mostrar el modal de éxito.
- **CA-3.5 (EARS):** Cuando el usuario confirme el modal de éxito tras un canje por recompensa, el sistema debe regresar al panel principal (`006`) presentando a pantalla completa el Golden Ticket con nombre del destinatario, tarea, recompensa, código de barras y un botón explícito localizado (*"Finalizar"*) que permita cerrar la pantalla completa y quedar en el panel principal actualizado.

### RF-4: Asignación de recompensa a una meta activa y gestión de excedente
- **CA-4.1 (EARS):** Donde el modo de cobro sea asignar a una meta, el sistema debe mostrar las metas familiares de la modalidad elegida (Tiempo o KidsCoins) reflejando su progreso actual con unidades localizadas y deshabilitando las metas ya completadas al 100 %.
- **CA-4.2 (EARS):** Si no existe ninguna meta creada de la modalidad elegida o todas las metas de esa modalidad están ya completadas al 100 %, entonces el sistema debe mostrar un estado vacío/informativo localizado con `pull-to-refresh` y el botón localizado *"Enviar a mis ahorros"* para redirigir el premio al modo Ahorros (`RF-2`) sin perderlo.
- **CA-4.3 (EARS):** Cuando el usuario seleccione una meta activa no completada, el sistema debe mostrar un modal de confirmación localizado indicando el aporte a realizar (y, si el premio supera lo que falta para el 100 %, informando del excedente que se acreditará en ahorros).
- **CA-4.4 (EARS):** Al confirmar la asignación a la meta, el sistema debe bloquear el envío contra doble pulsación, acumular el progreso hasta un máximo del 100 % del objetivo de la meta (convirtiendo unidades de tiempo según `CA-1.3`), acreditar cualquier excedente restante en el saldo de ahorros correspondiente del miembro y mostrar el modal de resultado (si completó la meta pero falló la acreditación del excedente, debe informar del error localizado permitiendo reintentar únicamente la acreditación pendiente sin duplicar la meta).

### RF-5: Resultado del cobro, reintento ante error y retorno al panel principal
- **CA-5.1 (EARS):** Cuando una operación de Envío a ahorros (`RF-2`) o Asignación a meta (`RF-4`) finalice con éxito, el sistema debe mostrar el modal de éxito localizado y, al confirmarse, regresar al panel principal (`006`, que actualizará sus datos automáticamente; en Canje por recompensa aplica `CA-3.5`).
- **CA-5.2 (EARS):** Si cualquiera de las operaciones de cobro (`RF-2`, `RF-3` o `RF-4`) falla por error remoto o de conectividad, entonces el sistema debe mostrar un modal de error con el mensaje específico localizado que, al cerrarse, mantenga al usuario en `014` conservando íntegro el premio pendiente para poder reintentar.
- **CA-5.3 (EARS):** Si durante la operación la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los mensajes informativos, casilla de ahorro, modales de confirmación de canje/meta/salida, estados vacíos, botón de rescate a ahorros y pantalla del Golden Ticket con su botón de cierre deben estar 100 % localizados en inglés base, español, francés e italiano (cero textos hardcodeados).
- **RNF-2 (Idempotencia y seguridad de cobro):** Toda acción de confirmación de cobro debe bloquearse de inmediato frente a dobles pulsaciones para impedir duplicar saldo, aportes o emisión de Golden Tickets por una misma tarea aprobada.
- **RNF-3 (Trazabilidad):** Los fallos reportables en operaciones de saldo, metas, recompensas o emisión del Golden Ticket deben registrarse en analítica.

## 6. Casos límite
- **Sin recompensas alcanzables o sin metas activas disponibles:** Se presenta el botón localizado *"Enviar a mis ahorros"* que cambia en el acto al flujo de Ahorros (`RF-2`) sin perder la aprobación del PIN parental.
- **Sobrante en canje de recompensa o excedente al completar meta al 100 %:** En ambos casos la diferencia positiva se conserva/acredita en el saldo de ahorros del miembro en esa misma modalidad.
- **Fallo de red en carga inicial o al confirmar cobro:** El modal/vista de error permanece en `014` permitiendo reintentar sin perder la tarea aprobada.
- **Pulsación de Atrás antes de cobrar:** Pide confirmación localizada advirtiendo de la pérdida del cobro pendiente.
- **Doble toque rápido en confirmar cobro:** La segunda pulsación se ignora mientras la operación está en curso.
- **Cierre inesperado de la app antes de confirmar:** La operación no confirmada no altera saldos ni emite tickets parciales.

## 7. Fuera de alcance
- Combinar en un mismo cobro una parte en Tiempo y otra en KidsCoins simultáneamente.
- Descarga o compartición como PDF/imagen del Golden Ticket desde la pantalla del ticket.

## 8. Criterios de finalización
- Los tres destinos (Ahorros, Recompensas con Golden Ticket y Metas) operan completos usando la tabla `1 d = 24 h`, `1 sem = 168 h`, `1 mes = 720 h`, bloqueando dobles envíos y sin textos sin localizar.
- El canje por recompensas suma `saldo ahorrado + premio de tarea` conservando el sobrante en ahorros, emite un código numérico único y presenta el Golden Ticket a pantalla completa con botón explícito localizado *"Finalizar"* para volver al panel principal.
- En asignación a meta, el excedente sobre el 100 % pasa a ahorros; si no hay recompensas o metas disponibles, el usuario puede cambiar a *"Enviar a mis ahorros"*; y cualquier error mantiene al usuario en `014` para reintentar sin perder su premio aprobado.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `RF-1` (`CA-1.1`) no define qué experiencia de error o reintento se presenta al usuario si falla cualquiera de las consultas iniciales (saldo del miembro, metas disponibles, progreso de metas o catálogo de recompensas).
   RESPUESTA: Mostrar error localizado con opción de Reintentar permaneciendo en `014` (nunca regresar al panel principal ante error para no perder el premio aprobado con PIN).
2. [RESUELTA] `CA-2.1` y `CA-2.2` exigen una "casilla de aceptación de condiciones" en envío a ahorros, sin definir qué condiciones funcionales debe mostrar ni el texto o compromiso que representa.
   RESPUESTA: La casilla confirma de forma localizada el acuerdo de guardar ese premio en su cuenta de ahorros familiar.
3. [RESUELTA] `CA-3.1` y `CA-4.1` no definen la regla de conversión de unidades cuando la tarea (`016`), la recompensa (`013`) o la meta (`011`) utilizan unidades de tiempo distintas entre sí (`horas`, `días`, `semanas`, `meses`), ni qué ocurre con la diferencia sobrante cuando el premio de la tarea es mayor que el costo de la recompensa canjeada en `CA-3.4`.
   RESPUESTA: Aplicar la tabla estándar de `013` (`1 d = 24 h`, `1 sem = 168 h`, `1 mes = 720 h`) y conservar/acreditar cualquier diferencia sobrante tras el canje en el saldo de ahorros del miembro.
4. [RESUELTA] `CA-3.4` y `CA-3.5` exigen generar un código de ticket y presentar a pantalla completa el Golden Ticket, pero no especifican las reglas de generación del código ni cómo cierra o descarta el usuario la pantalla completa del Golden Ticket (actualmente carece de botón explícito de cierre).
   RESPUESTA: Generar un código numérico único de comprobante, enviar el registro al correo del padre y añadir un botón explícito localizado (*"Finalizar"*) para cerrar la pantalla completa del Golden Ticket y quedar en el Panel principal (`006`).
5. [RESUELTA] `CA-4.2` indica "procesar el saldo restante si la tarea excede el objetivo de la meta", sin especificar con criterios verificables a qué saldo se acredita el excedente, si informa del desglose al usuario o qué ocurre si falla la acreditación del excedente tras haberse completado la meta.
   RESPUESTA: Acreditar cualquier excedente sobre el 100 % en el saldo de ahorros correspondiente del miembro informando del desglose en la confirmación y permitiendo reintentar la acreditación pendiente si esta falla.

### (2) Contradicciones entre requisitos
6. [RESUELTA] `CA-5.1` obliga a regresar al panel principal al cerrar el modal incluso cuando la operación de cobro termina en **error** (y `6. Casos límite` señala que esto impide reintentar); al volver al panel principal, el miembro pierde irremediablemente el cobro de una tarea que ya había cronometrado y aprobado con PIN parental en `017`.
   RESPUESTA: Solo regresar al panel principal cuando el cobro tenga éxito; en caso de error, al cerrar el modal el usuario permanece en `014` para reintentar (`CA-5.2`).
7. [RESUELTA] `CA-3.1` filtra las recompensas comparando su costo únicamente contra **el premio otorgado por esa tarea individual**, ignorando el saldo acumulado en ahorros (`RF-2` y `009`); esto contradice `HU-1` ("acumular saldo para el futuro") y la spec `009` (`7. Fuera de alcance`: el canje ocurre al cobrar tareas), haciendo imposible canjear jamás los ahorros acumulados o alcanzar recompensas cuyo valor supere una sola tarea.
   RESPUESTA: Evaluar el poder de canje sumando `saldo actual en ahorros del miembro + premio de la tarea aprobada` y actualizar ahorros con la diferencia sobrante (`CA-3.1` y `CA-3.4`).
8. [RESUELTA] `CA-3.5` especifica regresar al panel principal y presentar encima a pantalla completa el Golden Ticket tras confirmar el modal de éxito de canje, mientras que `CA-5.1` especifica para toda operación de cobro únicamente volver al panel principal.
   RESPUESTA: Delimitados sin solapamiento: `CA-5.1` aplica al éxito de Ahorros y Metas (retorno directo a `006`) y `CA-3.5` aplica al éxito de Canje por recompensa (retorno a `006` presentando el Golden Ticket cerrable).

### (3) Casos límite no cubiertos
9. [RESUELTA] En `RF-3` (`CA-3.2`) si ninguna recompensa es alcanzable, el miembro queda en un estado vacío sin opción definida para cambiar de destino (por ejemplo, redirigir ese premio ya aprobado a Ahorros o a Metas sin perder la aprobación de `017`).
   RESPUESTA: Ofrecer en el estado vacío de `CA-3.2` un botón localizado *"Enviar a mis ahorros"* para cambiar en el acto al modo Ahorros (`RF-2`) sin perder el premio.
10. [RESUELTA] `RF-4` no define el estado vacío cuando no existe ninguna meta creada del tipo elegido o todas las metas están ya completadas al 100%, ni cómo rescatar el premio aprobado en ese escenario.
    RESPUESTA: Definido en `CA-4.2`: mostrar estado vacío/informativo localizado con `pull-to-refresh` y botón *"Enviar a mis ahorros"* para cambiar al modo Ahorros sin perder el premio.
11. [RESUELTA] No se contempla qué ocurre si el usuario pulsa volver atrás desde esta pantalla o si la aplicación se cierra inesperadamente antes de confirmar el cobro de la tarea ya aprobada con PIN.
    RESPUESTA: Si pulsa Atrás sin haber cobrado, pedir confirmación localizada advirtiendo que perderá el cobro pendiente (`CA-1.4`); un cierre inesperado previo a confirmar no altera saldos ni emite tickets parciales.
12. [RESUELTA] No se especifica protección frente a doble pulsación o reenvío al confirmar el cobro en `CA-2.3`, `CA-3.4` o `CA-4.2` (riesgo de duplicar saldo o emitir múltiples Golden Tickets por una única tarea).
    RESPUESTA: Bloquear todos los botones de confirmación frente a doble envío mientras la operación está en curso (`CA-2.3`, `CA-3.4`, `CA-4.4`, `RNF-2`).

### (4) Conflictos con `IA/CONSTITUTION.md`
13. [RESUELTA] En el modal de confirmación de canje por recompensa (`CA-3.3`) existen actualmente textos fijos en español sin localizar (`"Desea cambiar tus ..."`, `"SI"`, `"NO"`), violando directamente la regla innegociable de **Idioma y localización** de `IA/CONSTITUTION.md` (`en`, `es`, `fr`, `it`, cero textos hardcodeados).
    RESPUESTA: Exigida en `CA-3.3` y `RNF-1` la localización completa en los 4 idiomas del modal de confirmación de canje (eliminando `"Desea cambiar tus..."`, `"SI"`, `"NO"` fijos).
14. [RESUELTA] Tanto `RF-2` (actualización de ahorros) como `RF-4` (asignación a metas y saldo restante) se encuentran actualmente inactivos/incompletos respecto a lo descrito en los criterios de finalizaci\u00f3n; bajo *"La spec manda"* de `IA/CONSTITUTION.md`, debe definirse si ambos flujos entran completos en el alcance actual con todas sus reglas cerradas o si alguno queda fuera de alcance temporalmente.
    RESPUESTA: Confirmados los 3 destinos completos (Ahorros `RF-2`, Recompensas con Golden Ticket `RF-3` y Metas `RF-4`) dentro del alcance con todas sus reglas funcionales cerradas.
