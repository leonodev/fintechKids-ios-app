# 014 — Rewards: Cobro de recompensa y Golden Ticket

## 1. Contexto y objetivo
Permitir que, tras completar y aprobar una tarea con PIN parental (`017`), el miembro de la familia (acompañado por su padre o tutor) materialice el premio otorgado por dicha tarea en la modalidad elegida (Tiempo o KidsCoins) a través de uno de tres destinos: enviarlo a su saldo de ahorros previa confirmación de acuerdo, canjearlo directamente por una recompensa familiar cuyo requisito quede cubierto por el premio de la tarea obteniendo su Golden Ticket digital a pantalla completa, o asignarlo a una meta familiar activa de esa misma modalidad acreditando automáticamente en ahorros cualquier excedente que supere el objetivo de la meta.

## 2. Usuarios
- **Miembro (Hijo/Menor) acompañado por el Padre/Tutor:** Confirma el cobro del premio generado por la tarea aprobada según el destino y modalidad seleccionados y, cuando realiza un canje por recompensa, visualiza y cierra el Golden Ticket digital emitido como comprobante.

## 3. Historias de usuario
- **HU-1:** Como miembro de la familia, quiero enviar las KidsCoins o el tiempo ganado por mi tarea aprobada a mi cuenta de ahorros, marcando mi conformidad antes de continuar, para acumular ese premio en mi saldo personal.
- **HU-2:** Como miembro de la familia, quiero consultar y canjear el tiempo o las KidsCoins ganadas en mi tarea aprobada por una recompensa familiar cuyo costo quede cubierto por dicho premio, confirmando mi elección antes de reclamarla.
- **HU-3:** Como miembro de la familia, quiero recibir y visualizar a pantalla completa mi Golden Ticket digital tras confirmar un canje de recompensa —con mi nombre, la tarea completada, la recompensa elegida y su código de comprobante, enviándose además copia informativa a mi responsable— para poder reclamar mi premio y volver después al panel principal.
- **HU-4:** Como miembro de la familia, quiero asignar las KidsCoins o el tiempo ganado en mi tarea aprobada a una meta familiar activa de esa misma modalidad para iniciar o avanzar mi progreso hasta el 100 % de su objetivo, y que cualquier excedente restante se sume automáticamente a mi saldo de ahorros.

## 4. Requisitos funcionales

### RF-1: Carga inicial de contexto y equivalencia de unidades de tiempo
- **CA-1.1 (EARS):** Cuando se abra la pantalla de cobro de recompensa, el sistema debe mostrar un estado de carga localizado y consultar en paralelo el saldo actual del miembro, el catálogo de metas familiares, el progreso individual de metas del miembro y el catálogo de recompensas familiares (reutilizando datos locales vigentes cuando corresponda).
- **CA-1.2 (EARS):** Para todas las comparaciones de elegibilidad, aportes a metas, cálculos de excedente y actualizaciones de saldo en modalidad Tiempo, el sistema debe convertir las unidades a horas aplicando la tabla de equivalencia estándar definida en `013`: `1 hora = 1 h`, `1 día = 24 h`, `1 semana = 168 h` (`7 días`) y `1 mes = 720 h` (`30 días`).
- **CA-1.3 (EARS):** Si el usuario abandona la pantalla mientras una consulta está en curso, entonces el sistema debe finalizar silenciosamente la operación cancelada sin presentar modales de error.

### RF-2: Envío del premio a ahorros (Tiempo o KidsCoins)
- **CA-2.1 (EARS):** Donde el destino seleccionado sea enviar a ahorros, una vez cargado el contexto el sistema debe mostrar una insignia con el saldo actual del miembro en la modalidad elegida (`0` por defecto cuando aún no exista saldo previo), un mensaje informativo localizado indicando la cantidad de Tiempo o KidsCoins ganada en la tarea que se transferirá, una tarjeta con ilustración temática de la modalidad, una casilla localizada de aceptación para continuar y el botón principal de continuar.
- **CA-2.2 (EARS):** Mientras la casilla de aceptación no esté marcada, el sistema debe mantener deshabilitado el botón de continuar.
- **CA-2.3 (EARS):** Cuando la casilla de aceptación esté marcada y el usuario pulse continuar, el sistema debe mostrar un estado de carga, actualizar el saldo del miembro sumando las KidsCoins o las horas equivalentes otorgadas por la tarea al saldo actual de esa modalidad (conservando sin cambios el saldo de la otra modalidad), refrescar el saldo del miembro y presentar el modal informativo de éxito.

### RF-3: Canje por recompensas familiares y emisión de Golden Ticket
- **CA-3.1 (EARS):** Donde el destino seleccionado sea canjear por recompensas y la familia no tenga recompensas registradas en su catálogo, el sistema debe mostrar un estado vacío con animación de búsqueda vacía, un mensaje orientativo localizado y soporte de recarga deslizando hacia abajo (`pull-to-refresh`) para consultar nuevamente el servicio remoto.
- **CA-3.2 (EARS):** Donde el destino seleccionado sea canjear por recompensas y existan recompensas en el catálogo familiar, el sistema debe mostrar un mensaje informativo localizado con la cantidad ganada en la tarea, permitir recargar el catálogo mediante `pull-to-refresh` y mostrar como tarjetas seleccionables únicamente aquellas recompensas cuyo costo requerido sea menor o igual al premio otorgado por la tarea aprobada (en horas equivalentes según `CA-1.2` para Tiempo o en KidsCoins para KidsCoins), presentando en cada tarjeta el nombre en mayúsculas, el costo requerido, un indicador localizado de disponibilidad para canje y una animación de celebración.
- **CA-3.3 (EARS):** Cuando el usuario pulse una tarjeta de recompensa elegible, el sistema debe mostrar un modal de confirmación localizado preguntando si desea cambiar el valor requerido por la recompensa seleccionada, con opciones localizadas para confirmar o cancelar (cerrando el modal sin realizar cambios si cancela).
- **CA-3.4 (EARS):** Cuando el usuario confirme el canje en el modal, el sistema debe cerrar dicho modal, mostrar estado de carga, registrar la recompensa reclamada para el miembro en estado pendiente (asociando al miembro, el correo del padre, la tarea completada, la recompensa seleccionada y el valor reclamado, generando el comprobante con notificación al responsable desde el servicio remoto) y presentar el modal de éxito localizado con la acción para ver el ticket.
- **CA-3.5 (EARS):** Cuando el usuario confirme el modal de éxito tras un canje por recompensa, el sistema debe cerrar el modal, regresar en la navegación al panel principal (`006`) y presentar encima a pantalla completa el Golden Ticket digital con un mensaje localizado de felicitación, el nombre del miembro destinatario, la descripción de la tarea completada, la recompensa seleccionada, un código de barras visual y el código único del ticket, incluyendo en la barra superior un control de cierre para descartar el comprobante y quedar en el panel principal (`006`).

### RF-4: Asignación del premio a una meta activa y gestión de excedente
- **CA-4.1 (EARS):** Donde el destino seleccionado sea asignar a una meta, el sistema debe filtrar el catálogo de metas familiares para mostrar únicamente las metas activas cuya unidad de medida corresponda a la modalidad elegida (Tiempo o KidsCoins).
- **CA-4.2 (EARS):** Si no existe ninguna meta familiar activa para la modalidad elegida, entonces el sistema debe mostrar un estado vacío con animación de búsqueda vacía, mensaje orientativo localizado y soporte de recarga mediante `pull-to-refresh`.
- **CA-4.3 (EARS):** Cuando existan metas activas para la modalidad elegida, el sistema debe mostrar un encabezado informativo localizado con el premio a aplicar, soporte de recarga mediante `pull-to-refresh` y el listado de tarjetas de metas mostrando su nombre en mayúsculas, animación temática, valor objetivo, unidad, mensaje motivacional localizado y, donde el miembro ya tenga avance registrado en dicha meta, su barra de progreso actual.
- **CA-4.4 (EARS):** Donde el progreso acumulado del miembro en una meta sea mayor o igual a su valor objetivo (`100 %`), el sistema debe mostrar la tarjeta visualmente deshabilitada e ignorar cualquier toque sobre ella.
- **CA-4.5 (EARS):** Cuando el usuario pulse una meta activa aún no completada, el sistema debe mostrar un modal de confirmación localizado indicando la cantidad (en KidsCoins o en horas equivalentes) que se asignará para alcanzar dicha meta, con opciones localizadas para confirmar o cancelar.
- **CA-4.6 (EARS):** Cuando el usuario confirme la asignación a la meta, el sistema debe cerrar el modal de confirmación, mostrar estado de carga y registrar el nuevo progreso acumulado limitado como máximo al `100 %` del valor objetivo de la meta (actualizando la meta del miembro si ya estaba iniciada o creándola en caso contrario); si el aporte de la tarea supera lo necesario para completar el objetivo, entonces el sistema debe sumar automáticamente ese excedente positivo al saldo de ahorros del miembro en la modalidad correspondiente (conservando el saldo de la otra modalidad) y mostrar el modal de resultado.

### RF-5: Resultado del cobro, manejo de errores y retorno al panel principal
- **CA-5.1 (EARS):** Cuando una operación de envío a ahorros (`RF-2`) o de asignación a meta (`RF-4`) finalice con éxito, el sistema debe mostrar un modal informativo de éxito con el mensaje localizado propio de ese destino y, al confirmarse, cerrar el modal y regresar al panel principal (`006`; en canje por recompensa aplica `CA-3.5`).
- **CA-5.2 (EARS):** Si falla cualquiera de las consultas iniciales o cualquiera de las operaciones de cobro (`RF-2`, `RF-3` o `RF-4`) por error de conectividad o del servicio remoto, entonces el sistema debe registrar el fallo en analítica cuando sea reportable y mostrar un modal informativo de error localizado que, al confirmarse, cierre el modal y regrese al panel principal (`006`).
- **CA-5.3 (EARS):** Si durante cualquier consulta u operación el servicio remoto informa que la sesión ha expirado o no está autorizada, entonces el sistema debe limpiar las credenciales locales y los datos locales de recompensas antes de presentar el estado de error.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos de la pantalla de cobro (encabezado, mensajes informativos por modalidad y destino, casilla de aceptación, estados vacíos, modales de confirmación de canje y meta, modales de éxito/error y botones de acción) así como el mensaje de felicitación en la pantalla del Golden Ticket deben observar dinámicamente el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Rendimiento percibido):** La carga inicial del saldo del miembro, metas familiares, progreso de metas del miembro y catálogo de recompensas debe ejecutarse de forma concurrente mostrando retroalimentación visual de carga durante toda consulta o envío.
- **RNF-3 (Trazabilidad):** Los fallos reportables ocurridos al consultar o actualizar saldos, metas o canjes de recompensas deben registrarse en analítica sin exponer información sensible del menor.

## 6. Casos límite
- **Miembro sin saldo previo registrado:** La insignia de ahorros muestra `0` como valor base y suma íntegramente el premio de la tarea o el excedente de la meta.
- **Catálogo familiar sin recompensas o sin metas activas de la modalidad elegida:** Se presenta el estado vacío con animación, mensaje orientativo localizado y opción de recargar deslizando hacia abajo (`pull-to-refresh`).
- **Catálogo con recompensas cuyo costo supera el premio de la tarea aprobada:** Solo se renderizan tarjetas seleccionables para aquellas recompensas cuyo requisito sea menor o igual al premio otorgado por la tarea; las recompensas de mayor costo no se listan como canjeables en ese cobro.
- **Meta ya completada al 100 % por el miembro:** Su tarjeta aparece deshabilitada en gris y no abre modal de confirmación al tocarla.
- **Excedente al completar una meta activa:** La meta queda fijada exactamente en su valor objetivo (`100 %`) y únicamente la diferencia sobrante positiva se acredita de forma automática en el saldo de ahorros del miembro en esa misma modalidad.
- **Error de red o sesión caducada durante carga o cobro:** Se registra el fallo reportable (limpiando credenciales locales si la sesión expiró) y se muestra el modal informativo de error que, al confirmarse, regresa al panel principal (`006`).
- **Salida de pantalla durante una consulta activa:** La cancelación de la tarea en curso se ignora silenciosamente sin disparar alertas de error.

## 7. Fuera de alcance
- Combinar en un mismo cobro una parte en Tiempo y otra en KidsCoins simultáneamente.
- Sumar el saldo acumulado en ahorros al premio de la tarea durante el canje directo por recompensas (la elegibilidad del canje directo evalúa el premio otorgado por la tarea aprobada).
- Cambiar de destino de cobro dentro de la propia pantalla (por ejemplo, saltar desde estados vacíos de recompensas o metas hacia envío a ahorros).
- Descarga o compartición como imagen o documento PDF del Golden Ticket desde la pantalla del comprobante.

## 8. Criterios de finalización
- Los tres destinos de cobro (Envío a ahorros, Canje por recompensas con Golden Ticket y Asignación a metas activas) operan extremo a extremo para Tiempo y KidsCoins aplicando la conversión `1 d = 24 h`, `1 sem = 168 h`, `1 mes = 720 h` y textos localizados en los cuatro idiomas soportados.
- En envío a ahorros, el botón continuar permanece deshabilitado hasta marcar la casilla de aceptación y suma el premio de la tarea al saldo del miembro conservando la otra modalidad.
- En canje por recompensas, se muestran únicamente las recompensas cuyo costo sea cubierto por el premio de la tarea aprobada, se solicita confirmación localizada y, tras confirmar el éxito, se regresa al panel principal (`006`) presentando encima a pantalla completa el Golden Ticket digital con cierre desde la barra superior.
- En asignación a metas, se listan solo las metas activas de la modalidad elegida deshabilitando las ya completadas al 100 %, se crea o actualiza el avance del miembro hasta el tope del objetivo y cualquier excedente positivo se abona automáticamente en su saldo de ahorros.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; historias de usuario, requisitos funcionales, casos límite y alcance alineados con el comportamiento validado en el módulo de recompensas y consolidados en las secciones 1 a 8).

### (1) Ambigüedades restantes
1. [RESUELTA] Definición del significado funcional de la casilla previa al botón continuar en el flujo de envío a ahorros (`CA-2.1` y `CA-2.2`).
   RESPUESTA: La casilla solicita de forma localizada la conformidad explícita del usuario (*"Estoy de acuerdo y deseo continuar"*) antes de habilitar el botón que transfiere el premio al saldo de ahorros.
2. [RESUELTA] Regla de conversión cuando la tarea (`016`), la recompensa (`013`) o la meta (`011`) emplean distintas unidades de tiempo (`horas`, `días`, `semanas`, `meses`).
   RESPUESTA: Todas las comparaciones, aportes a metas, excedentes y actualizaciones de saldo en Tiempo convierten las unidades a horas con la tabla estándar `1 h = 1 h`, `1 d = 24 h`, `1 sem = 168 h` y `1 mes = 720 h` (`CA-1.2`).
3. [RESUELTA] Contenido y mecanismo de cierre de la pantalla completa del Golden Ticket (`CA-3.5`).
   RESPUESTA: Se presenta a pantalla completa sobre el panel principal (`006`) con mensaje localizado de felicitación, destinatario, tarea completada, recompensa seleccionada, código de barras visual y código único devuelto por el servicio remoto, cerrándose mediante el botón de cierre de la barra superior del contenedor modal.
4. [RESUELTA] Tratamiento exacto del excedente cuando el premio asignado a una meta supera el valor restante para alcanzar el 100 % (`CA-4.6`).
   RESPUESTA: El progreso de la meta se limita exactamente al valor objetivo (`100 %`) y la diferencia positiva sobrante se suma automáticamente al saldo de ahorros del miembro en esa misma modalidad.

### (2) Contradicciones entre requisitos
5. [RESUELTA] Regla de elegibilidad en canje directo por recompensas (`HU-2`, `CA-3.2` y `7. Fuera de alcance`).
   RESPUESTA: Alineada con la implementación validada del módulo: el canje evalúa directamente si el premio otorgado por la tarea aprobada cubre el costo requerido de cada recompensa familiar (`premio de tarea >= costo de recompensa`), registrando la reclamación pendiente y emitiendo el Golden Ticket sin alterar el saldo separado de ahorros.
6. [RESUELTA] Flujo de navegación al confirmar el modal de resultado en éxito y en error (`CA-3.5`, `CA-5.1` y `CA-5.2`).
   RESPUESTA: Unificado con el comportamiento operativo del módulo: al confirmar el modal informativo (tanto tras éxito en ahorros/metas como tras error), se cierra el modal y se regresa al panel principal (`006`); cuando el éxito corresponde a un canje por recompensa (`CA-3.5`), además de regresar a `006` se despliega a pantalla completa el Golden Ticket digital.

### (3) Casos límite no cubiertos
7. [RESUELTA] Comportamiento ante catálogos vacíos en canje de recompensas (`CA-3.1`) y en asignación a metas (`CA-4.2`).
   RESPUESTA: En ambos destinos se presenta el estado vacío con animación, mensaje orientativo localizado y recarga remota mediante `pull-to-refresh`, dejando fuera de alcance el cambio de destino dentro de la misma pantalla (`7. Fuera de alcance`).
8. [RESUELTA] Interacción sobre metas ya alcanzadas al 100 % y cancelación de consultas al salir de pantalla (`CA-1.3` y `CA-4.4`).
   RESPUESTA: Las metas completadas se muestran deshabilitadas e ignoran toques; las consultas canceladas por salida de pantalla finalizan silenciosamente sin mostrar error.

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] Localización del modal de confirmación de canje por recompensa (`CA-3.3` y `RNF-1`).
   RESPUESTA: El mensaje de confirmación de canje y sus botones de aceptación/cancelación utilizan claves localizadas en los cuatro idiomas obligatorios (`en`, `es`, `fr`, `it`), cumpliendo la regla de localización de `IA/CONSTITUTION.md`.
