# 014 — Rewards: Cobro de recompensa y Golden Ticket

## 1. Contexto y objetivo
Permitir que, tras completar una tarea y aprobarla con PIN parental (`017`), el miembro materialice lo obtenido en dicha tarea en la modalidad elegida (Tiempo o KidsCoins) a través de tres opciones: asignarlo a su saldo, cambiarlo por una recompensa familiar obteniendo su Golden Ticket digital, o asignarlo a una meta activa. Si al momento de canjearlo por una recompensa o asignarlo a una meta sobra Tiempo o KidsCoins, ese sobrante no se pierde y se envía automáticamente a incrementar su saldo.

## 2. Usuarios
- **Miembro (Hijo/Menor) acompañado por el Padre/Tutor:** Cobra lo ganado en la tarea aprobada eligiendo entre saldo, recompensa o meta, y visualiza el Golden Ticket digital cuando realiza un canje por recompensa.

## 3. Historias de usuario
- **HU-1:** Como miembro de la familia, quiero asignar a mi saldo el Tiempo o las KidsCoins obtenidas en mi tarea aprobada, marcando mi conformidad previa, para incrementar mi ahorro acumulado.
- **HU-2:** Como miembro de la familia, quiero cambiar lo obtenido en mi tarea por una recompensa familiar alcanzable, recibiendo mi Golden Ticket digital a pantalla completa (con copia informativa a mi responsable) y sumando automáticamente a mi saldo cualquier sobrante de Tiempo o KidsCoins para que no se pierda.
- **HU-3:** Como miembro de la familia, quiero asignar lo obtenido en mi tarea a una meta familiar activa de la misma modalidad hasta completar su `100 %`, enviando automáticamente cualquier sobrante de Tiempo o KidsCoins a incrementar mi saldo.

## 4. Requisitos funcionales

### RF-1: Carga inicial de contexto y equivalencia de unidades de tiempo
- **CA-1.1 (EARS):** Cuando se abra la pantalla de cobro, el sistema debe mostrar un estado de carga localizado y consultar en paralelo el saldo actual del miembro, el catálogo de metas familiares, el progreso individual de metas del miembro y el catálogo de recompensas familiares.
- **CA-1.2 (EARS):** El sistema debe convertir toda unidad de Tiempo a horas para comparaciones de canje, aportes a metas, cálculo de sobrantes e incrementos de saldo aplicando `1 hora = 1 h`, `1 día = 24 h`, `1 semana = 168 h` y `1 mes = 720 h`.
- **CA-1.3 (EARS):** Si el usuario abandona la pantalla mientras una consulta está en curso, entonces el sistema debe finalizar silenciosamente la operación cancelada sin mostrar modales de error.

### RF-2: Asignar lo obtenido al saldo (Tiempo o KidsCoins)
- **CA-2.1 (EARS):** Donde el destino seleccionado sea asignar al saldo, el sistema debe mostrar una insignia con el saldo actual del miembro en la modalidad elegida (`0` si no tiene saldo previo), un mensaje informativo localizado con la cantidad obtenida en la tarea, una tarjeta ilustrada de la modalidad, una casilla localizada de aceptación y el botón de continuar.
- **CA-2.2 (EARS):** Mientras la casilla de aceptación no esté marcada, el sistema debe mantener deshabilitado el botón de continuar.
- **CA-2.3 (EARS):** Cuando la casilla esté marcada y el usuario pulse continuar, el sistema debe mostrar estado de carga, incrementar el saldo del miembro en esa modalidad sumando la totalidad de KidsCoins u horas equivalentes obtenidas en la tarea (conservando sin cambios el saldo de la otra modalidad), refrescar el saldo y mostrar el modal de éxito.

### RF-3: Cambiar por una recompensa familiar, envío de sobrante al saldo y Golden Ticket
- **CA-3.1 (EARS):** Donde el destino seleccionado sea cambiar por recompensa y la familia no tenga recompensas registradas, el sistema debe mostrar un estado vacío con animación, mensaje orientativo localizado y recarga mediante `pull-to-refresh`.
- **CA-3.2 (EARS):** Donde existan recompensas en el catálogo familiar, el sistema debe mostrar un mensaje informativo localizado, permitir recargar con `pull-to-refresh` y listar como tarjetas seleccionables únicamente las recompensas cuyo costo requerido sea menor o igual a lo obtenido en la tarea aprobada (en horas equivalentes o KidsCoins), mostrando nombre en mayúsculas, costo requerido, disponibilidad localizada y animación de celebración.
- **CA-3.3 (EARS):** Cuando el usuario pulse una tarjeta de recompensa elegible, el sistema debe mostrar un modal de confirmación localizado con el costo y el nombre de la recompensa, ofreciendo opciones para confirmar o cancelar (cerrando el modal sin cambios si cancela).
- **CA-3.4 (EARS):** Cuando el usuario confirme el canje, el sistema debe cerrar el modal de confirmación, mostrar estado de carga, registrar la recompensa reclamada en estado pendiente (asociando miembro, responsable, tarea y recompensa, generando el comprobante y notificando al responsable) y, si lo obtenido en la tarea supera el costo requerido de la recompensa en Tiempo o KidsCoins, enviar automáticamente ese sobrante a incrementar el saldo del miembro en dicha modalidad (conservando la otra modalidad), presentando después el modal de éxito con la acción para ver el ticket.
- **CA-3.5 (EARS):** Cuando el usuario confirme el modal de éxito tras un canje por recompensa, el sistema debe regresar al panel principal (`006`) y presentar encima a pantalla completa el Golden Ticket digital con mensaje localizado de felicitación, nombre del destinatario, tarea completada, recompensa seleccionada, código de barras visual y código único, permitiendo cerrarlo desde la barra superior para quedar en `006`.

### RF-4: Asignar a una meta activa y envío de sobrante al saldo
- **CA-4.1 (EARS):** Donde el destino seleccionado sea asignar a una meta, el sistema debe filtrar el catálogo familiar para mostrar únicamente las metas activas cuya unidad coincida con la modalidad elegida (Tiempo o KidsCoins); si no existe ninguna, entonces el sistema debe mostrar un estado vacío localizado con animación y `pull-to-refresh`.
- **CA-4.2 (EARS):** Cuando existan metas activas para la modalidad elegida, el sistema debe mostrar un encabezado informativo localizado con el premio a aplicar, soporte `pull-to-refresh` y tarjetas con nombre en mayúsculas, animación temática, valor objetivo, unidad, mensaje motivacional localizado y barra de progreso actual cuando el miembro ya tenga avance en esa meta.
- **CA-4.3 (EARS):** Donde el progreso acumulado del miembro en una meta sea igual o superior al `100 %` de su objetivo, el sistema debe mostrar la tarjeta deshabilitada e ignorar toques sobre ella.
- **CA-4.4 (EARS):** Cuando el usuario pulse una meta activa aún no completada, el sistema debe mostrar un modal de confirmación localizado indicando las KidsCoins u horas equivalentes obtenidas en la tarea que se asignarán a la meta, con opciones para confirmar o cancelar.
- **CA-4.5 (EARS):** Cuando el usuario confirme la asignación a la meta, el sistema debe cerrar el modal, mostrar estado de carga y crear o actualizar el avance del miembro limitándolo como máximo al `100 %` del objetivo; si lo obtenido en la tarea supera lo necesario para completar la meta, entonces el sistema debe enviar automáticamente ese sobrante en Tiempo o KidsCoins a incrementar el saldo del miembro en esa modalidad (conservando la otra modalidad) y mostrar el modal de éxito.

### RF-5: Resultado del cobro, errores y retorno al panel principal
- **CA-5.1 (EARS):** Cuando finalice con éxito la asignación al saldo (`RF-2`) o a una meta (`RF-4`), el sistema debe mostrar el modal informativo de éxito localizado correspondiente y, al confirmarse, regresar al panel principal (`006`; en canje por recompensa aplica `CA-3.5`).
- **CA-5.2 (EARS):** Si falla cualquier consulta inicial u operación de cobro (`RF-2`, `RF-3` o `RF-4`) por error de conectividad o del servicio remoto, entonces el sistema debe registrar el fallo reportable en analítica y mostrar un modal de error localizado que, al confirmarse, regrese al panel principal (`006`).
- **CA-5.3 (EARS):** Si el servicio remoto informa que la sesión expiró o no está autorizada, entonces el sistema debe limpiar credenciales y datos locales de recompensas antes de presentar el estado de error.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos de la pantalla de cobro, casilla de aceptación, estados vacíos, modales de confirmación/resultado y mensaje de felicitación del Golden Ticket deben resolverse dinámicamente en inglés (base), español, francés e italiano.
- **RNF-2 (Rendimiento percibido):** La carga inicial de saldo, metas y recompensas debe ejecutarse de forma concurrente mostrando retroalimentación visual durante toda consulta o envío.
- **RNF-3 (Privacidad y trazabilidad):** Los errores reportables deben registrarse en analítica sin exponer información sensible del menor, limpiando la sesión local ante pérdida de autorización.

## 6. Casos límite
- **Miembro sin saldo previo:** La insignia muestra `0` y recibe íntegro el premio de la tarea o el sobrante derivado del canje de recompensa o de la meta completada.
- **Sobrante al cambiar por recompensa o asignar a meta:** Ningún excedente en Tiempo o KidsCoins se pierde; al canjear una recompensa de menor costo se incrementa el saldo con `premio de tarea - costo de recompensa`, y al superar el objetivo de una meta esta queda al `100 %` incrementando el saldo con `(avance previo + premio de tarea) - objetivo`, siempre en la modalidad elegida.
- **Sin recompensas o sin metas activas en la modalidad:** Se muestra estado vacío localizado con animación y `pull-to-refresh`; las recompensas cuyo costo supere lo obtenido en la tarea no se listan como seleccionables.
- **Meta ya completada al 100 % o salida durante carga:** La tarjeta completada aparece deshabilitada sin responder al toque; abandonar la pantalla con consultas activas cancela silenciosamente sin error.
- **Fallo de red o sesión caducada:** Se presenta el modal de error localizado (limpiando sesión si caducó) y al confirmar se regresa a `006`.

## 7. Fuera de alcance
- Dividir el cobro de una misma tarea combinando Tiempo y KidsCoins simultáneamente.
- Sumar el saldo previo de ahorros a lo obtenido en la tarea para habilitar recompensas de costo superior al premio de la tarea durante el canje directo.
- Cambiar de destino de cobro dentro de la propia pantalla sin volver al flujo previo.
- Descargar o compartir el Golden Ticket como imagen o archivo PDF.

## 8. Criterios de finalización
- Lo obtenido en una tarea aprobada puede cobrarse en Tiempo o KidsCoins en los tres destinos (asignar al saldo, cambiar por recompensa con Golden Ticket o asignar a una meta activa) aplicando `1 d = 24 h`, `1 sem = 168 h` y `1 mes = 720 h` y textos localizados (`en`, `es`, `fr`, `it`).
- Cuando al cambiar por una recompensa o al completar el `100 %` de una meta sobra Tiempo o KidsCoins respecto a lo obtenido en la tarea, dicho sobrante no se pierde y se envía automáticamente a incrementar el saldo del miembro en esa modalidad (conservando la otra modalidad).
- Al confirmar el modal de éxito se regresa al panel principal (`006`), desplegando encima a pantalla completa el Golden Ticket digital cuando se realizó un canje por recompensa.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1 a 8).

### (1) Ambigüedades restantes
1. [RESUELTA] Función de la casilla previa al botón continuar al asignar al saldo (`CA-2.1` y `CA-2.2`).
   RESPUESTA: Solicita la conformidad explícita localizada del usuario antes de habilitar el botón que incrementa su saldo con lo ganado en la tarea.
2. [RESUELTA] Equivalencia cuando tarea (`016`), recompensa (`013`) o meta (`011`) usan distintas unidades de tiempo (`CA-1.2`).
   RESPUESTA: Toda operación en Tiempo convierte las unidades a horas con la tabla estándar `1 h = 1 h`, `1 d = 24 h`, `1 sem = 168 h` y `1 mes = 720 h`.
3. [RESUELTA] Visualización y cierre del Golden Ticket digital (`CA-3.5`).
   RESPUESTA: Tras confirmar el éxito del canje, se navega a `006` y se presenta encima a pantalla completa con mensaje localizado, destinatario, tarea, recompensa, código de barras y código único, cerrándose desde la barra superior.
4. [RESUELTA] Destino del sobrante en Tiempo o KidsCoins al canjear por recompensa o asignar a una meta (`CA-3.4` y `CA-4.5`).
   RESPUESTA: El sobrante nunca se pierde; tanto si el premio de la tarea supera el costo de la recompensa canjeada como si supera lo restante para llegar al `100 %` de la meta, la diferencia positiva se envía automáticamente a incrementar el saldo del miembro en esa modalidad.

### (2) Contradicciones entre requisitos
5. [RESUELTA] Elegibilidad en el cambio por recompensa frente al tratamiento del sobrante (`CA-3.2`, `CA-3.4` y `7. Fuera de alcance`).
   RESPUESTA: Se listan como canjeables las recompensas cuyo costo queda cubierto por lo obtenido en la tarea (`premio tarea >= costo recompensa`); al confirmar el canje se emite el Golden Ticket y cualquier excedente positivo (`premio tarea - costo recompensa`) incrementa el saldo del miembro en esa modalidad.
6. [RESUELTA] Retorno de navegación al confirmar modales de éxito y error (`CA-3.5`, `CA-5.1` y `CA-5.2`).
   RESPUESTA: Confirmar el modal informativo cierra el modal y regresa al panel principal (`006`), añadiendo la presentación a pantalla completa del Golden Ticket cuando el éxito corresponde a un canje por recompensa.

### (3) Casos límite no cubiertos
7. [RESUELTA] Catálogos sin recompensas o sin metas activas para la modalidad (`CA-3.1` y `CA-4.1`).
   RESPUESTA: Se muestra estado vacío con animación, mensaje orientativo localizado y recarga remota mediante `pull-to-refresh`.
8. [RESUELTA] Metas ya completadas al `100 %` y salida de pantalla con consultas en curso (`CA-1.3` y `CA-4.3`).
   RESPUESTA: Las metas completadas se muestran deshabilitadas e ignoran toques; las consultas canceladas al salir finalizan silenciosamente sin alerta de error.

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] Localización completa del flujo de cobro y confirmación (`RNF-1`).
   RESPUESTA: Todos los mensajes informativos, casilla, estados vacíos, modales y encabezado del Golden Ticket usan textos localizados en `en`, `es`, `fr` e `it`.
