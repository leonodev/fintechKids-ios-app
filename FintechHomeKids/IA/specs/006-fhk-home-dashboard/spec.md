# 006 — Home: Panel principal familiar

## 1. Contexto y objetivo
Ofrecer al padre o tutor una vista centralizada del estado de su familia en FintechHomeKids, mostrando a los miembros registrados, las recompensas cobradas pendientes de entrega/pago (con confirmación mediante PIN parental para marcarlas como pagadas), las metas en curso, el acceso rápido permanente a la gestión de cada sección y el acceso a su perfil.

## 2. Usuarios
- **Padre/Tutor autenticado:** Consulta la actividad familiar, liquida/entrega recompensas cobradas confirmando con su PIN parental, accede al detalle de un miembro, navega hacia miembros, tareas, metas o recompensas y abre su perfil.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero ver de un vistazo a mis hijos, sus recompensas cobradas pendientes y el progreso de sus metas para acompañar su aprendizaje financiero.
- **HU-2:** Como padre/tutor, quiero confirmar con mi PIN parental el pago/entrega de una recompensa cobrada para retirarla de las entregas pendientes.
- **HU-3:** Como padre/tutor, quiero acceder rápidamente en todo momento desde el menú flotante (y la barra inferior cuando esté habilitada) a miembros, tareas, metas y recompensas, y actualizar los datos cuando cambien.

## 4. Requisitos funcionales

### RF-1: Carga por secciones, actualización automática/manual y vigencia de sesión
Al entrar o regresar tras cambios relevantes, el sistema carga en paralelo la información familiar evaluando cada sección de forma independiente.
- **CA-1.1 (EARS):** Cuando el usuario acceda al panel principal, el sistema debe mostrar esqueletos de carga por sección y consultar de forma concurrente la lista de miembros, las recompensas cobradas pendientes, las metas de miembros y los elementos habilitados de la barra inferior.
- **CA-1.2 (EARS):** Cuando el usuario regrese al panel principal tras haber registrado miembros (`008`) o cobrado una recompensa/meta (`014`), el sistema debe actualizar automáticamente los datos del panel sin exigir recarga manual.
- **CA-1.3 (EARS):** Cuando el usuario realice el gesto de deslizar hacia abajo (`pull-to-refresh`), el sistema debe forzar la recarga remota de miembros, recompensas cobradas y metas.
- **CA-1.4 (EARS):** Si falla la carga inicial de una sección sin datos previos en pantalla, entonces el sistema debe mostrar la tarjeta de error localizada en dicha sección acompañada de un aviso toast de error localizado; si falla una recarga (`pull-to-refresh`) cuando ya existían datos visibles en esa sección, entonces debe conservar visibles los datos previos y mostrar únicamente el aviso toast de error localizado.
- **CA-1.5 (EARS):** Si durante cualquier consulta o acción del panel la sesión ha expirado y su renovación falla por caducidad o revocación definitiva, entonces el sistema debe limpiar las credenciales de sesión locales, mostrar un aviso localizado de sesión finalizada y redirigir a la pantalla de inicio de sesión (`001`).

### RF-2: Encabezado familiar y acceso al perfil
El encabezado identifica a la familia con respaldo seguro y da acceso al perfil del padre/tutor.
- **CA-2.1 (EARS):** El sistema debe mostrar en el encabezado el nombre de la familia (o un título familiar genérico localizado si no estuviera disponible), el número total de miembros y el avatar con la inicial del padre/tutor (o un avatar por defecto si faltara el dato).
- **CA-2.2 (EARS):** Cuando el usuario toque el avatar del padre o tutor, el sistema debe navegar a la pantalla de perfil (`007`).

### RF-3: Visualización de miembros, recompensas cobradas (con pago por PIN) y metas
La información familiar se presenta en secciones horizontales independientes con reglas claras de visibilidad e interacción.
- **CA-3.1 (EARS):** Cuando las secciones de miembros, recompensas cobradas y metas hayan finalizado su carga y estén las tres vacías (sin estado de error), el sistema debe mostrar una vista orientativa invitando a empezar registrando miembros, tareas, metas o recompensas mediante el menú flotante.
- **CA-3.2 (EARS):** Cuando exista contenido en al menos una sección, el sistema debe ocultar silenciosamente las secciones individuales que se encuentren vacías.
- **CA-3.3 (EARS):** Donde existan miembros registrados, el sistema debe mostrar un carrusel horizontal con cada miembro y, al tocar uno, navegar a su detalle (`009`) pasando sus metas y recompensas pendientes asociadas.
- **CA-3.4 (EARS):** Donde existan recompensas cobradas pendientes de entrega, el sistema debe mostrar la sección con su contador y tarjetas indicando nombre de tarea, miembro, recompensa y el botón de pago.
- **CA-3.5 (EARS):** Cuando el padre/tutor pulse el botón de pago de una recompensa cobrada, el sistema debe presentar el modal de validación de PIN parental (campo enmascarado con teclado numérico exclusivo para 4 dígitos `0-9`, limpiando entradas previas al abrirse y manteniendo deshabilitado el botón de continuar mientras no tenga exactamente 4 dígitos).
- **CA-3.6 (EARS):** Si el PIN introducido no coincide con el PIN parental resguardado, entonces el sistema debe mostrar un aviso toast de error localizado manteniendo el modal abierto para reintentar; cuando el PIN coincida, el sistema debe bloquear envíos duplicados, marcar la recompensa cobrada como pagada/entregada, retirarla de las tarjetas pendientes y mostrar confirmación localizada (o aviso de error conservando la tarjeta si falla por conectividad).
- **CA-3.7 (EARS):** Donde existan metas asignadas a miembros, el sistema debe mostrar la sección con su contador y tarjetas de progreso (valor acumulado frente al objetivo y tipo de unidad) de carácter puramente informativo (sin acción al tocarlas).

### RF-4: Menú flotante permanente y barra inferior dinámica
El padre/tutor siempre dispone del menú flotante, independientemente de si la barra inferior está activa o vacía.
- **CA-4.1 (EARS):** El sistema debe mantener siempre visible el menú flotante expandible (`+`) —incluso cuando la barra inferior no tenga elementos habilitados— con accesos directos a Registro de miembros (`008`), Tareas (`015`), Metas (`010`) y Recompensas (`012`).
- **CA-4.2 (EARS):** Donde la configuración remota habilite elementos reconocidos para la barra inferior (Panel principal, Tareas, Metas, Recompensas o Perfil), el sistema debe mostrarlos ignorando códigos desconocidos y navegar al flujo correspondiente al seleccionarlos.

### RF-5: Solicitud única de permiso de cámara
La solicitud informativa de permiso de cámara no debe interrumpir repetidamente al usuario.
- **CA-5.1 (EARS):** Cuando se abra el panel principal y el permiso de cámara aún no haya sido decidido en el sistema operativo ni omitido previamente por el usuario en la aplicación, el sistema debe presentar una única vez a pantalla completa la solicitud de permiso de cámara con opción para concederlo u omitirlo.
- **CA-5.2 (EARS):** Cuando el usuario pulse omitir o ya exista una decisión previa sobre el permiso de cámara (concedido o denegado), el sistema debe registrar que el aviso ya fue atendido y no volver a presentarlo automáticamente en futuras aperturas del panel principal.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los encabezados, respaldos de nombre familiar, contadores, mensajes vacíos, etiquetas de tarjetas, modal de PIN, acciones del menú y errores deben observar el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Rendimiento percibido):** Las consultas de miembros, recompensas cobradas, metas y barra inferior deben lanzarse en paralelo.
- **RNF-3 (Trazabilidad y seguridad):** El PIN parental para confirmar pagos debe ocultarse al escribirse y los errores reportables deben registrarse en analítica sin exponer datos personales ni el PIN.

## 6. Casos límite
- **Familia recién creada sin miembros ni actividad:** Se muestra la vista orientativa global y el menú flotante `+` permanece siempre visible aunque la barra inferior esté oculta.
- **Miembros creados pero sin recompensas cobradas ni metas:** Se muestra el carrusel de miembros y se ocultan silenciosamente las secciones vacías de recompensas y metas (sin mostrar el mensaje vacío global).
- **Fallo parcial o fallo en `pull-to-refresh`:** En carga inicial sin datos, solo la sección fallida muestra su tarjeta de error + aviso toast; en `pull-to-refresh`, se conservan los datos ya mostrados en pantalla y solo aparece el aviso toast.
- **Sesión caducada e irrecuperable:** Se limpian credenciales locales y se redirige a Inicio de sesión (`001`).
- **Permiso de cámara omitido o denegado previamente:** No vuelve a interrumpir al entrar al panel ni bloquea ninguna función del panel.
- **Doble pulsación al pagar recompensa:** Una vez validado el PIN, la acción de pago queda bloqueada hasta recibir respuesta para evitar liquidaciones duplicadas.

## 7. Fuera de alcance
- Edición o eliminación de miembros desde el carrusel del panel principal.
- Navegación o edición desde las tarjetas informativas de progreso de metas del panel principal.
- Uso efectivo de captura de cámara dentro de esta pantalla.

## 8. Criterios de finalización
- Se muestran el encabezado familiar (con respaldo seguro), miembros, recompensas cobradas pendientes y metas informativas cuando existen datos, ocultando secciones vacías parciales o mostrando el estado vacío global si las tres están vacías.
- El botón "Pagar" en una recompensa cobrada solicita el PIN parental de 4 dígitos y, tras validarlo, marca la recompensa como entregada y la retira de pendientes.
- El menú flotante `+` es siempre visible (con o sin barra inferior), navega a Miembros, Tareas, Metas y Recompensas, y los ítems reconocidos de la barra inferior navegan a sus flujos correspondientes.
- El panel se actualiza automáticamente al volver tras registrar miembros o cobrar recompensas, conserva datos visibles si falla un `pull-to-refresh`, redirige a `001` si la sesión expiró sin renovación posible y presenta la solicitud de permiso de cámara como máximo una única vez.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-3.3` exige mostrar un "botón de pago" en cada tarjeta de recompensa cobrada, pero ningún requisito funcional define qué acción ejecuta al pulsarse (actualmente no ejecuta ninguna acción).
   RESPUESTA: Mantener el botón "Pagar" solicitando confirmación con PIN parental (4 dígitos numéricos) para marcar la recompensa cobrada como entregada/pagada y retirarla de pendientes.
2. [RESUELTA] `CA-3.4` presenta tarjetas de progreso de metas, sin especificar si son interactivas al tocarlas ni qué destino o acción deben abrir (actualmente tienen una acción vacía).
   RESPUESTA: Dejar las tarjetas de progreso de metas como puramente informativas (sin acción al tocarlas).
3. [RESUELTA] `CA-4.2` exige mostrar la barra inferior cuando esté habilitada remotamente, sin definir cuáles son sus elementos válidos ni a qué pantallas o flujos navega cada uno (actualmente no navegan).
   RESPUESTA: Garantizar que el menú flotante (`+`) esté siempre visible aunque la barra inferior esté vacía, y cuando la barra inferior traiga ítems habilitados reconocidos navegar a su flujo correspondiente (Panel, Tareas, Metas, Recompensas o Perfil), ignorando ítems no reconocidos.
4. [RESUELTA] `CA-1.3` indica mostrar "el estado de error correspondiente", sin especificar si ofrece botón de reintento ni si un fallo durante `pull-to-refresh` (`CA-1.2`) reemplaza los datos ya cargados en pantalla o muestra un aviso no destructivo.
   RESPUESTA: Evaluar cada sección por separado: si falla la carga inicial sin datos previos mostrar la tarjeta de error de esa sección + aviso toast, y si falla un `pull-to-refresh` conservar los datos previos en pantalla mostrando solo el aviso toast.
5. [RESUELTA] `CA-5.1` solicita permiso de cámara a pantalla completa cuando "no esté autorizado", sin definir si debe volver a presentarse cada vez que se entra al panel principal cuando el usuario ya eligió "omitir" o ya lo denegó previamente en el sistema operativo.
   RESPUESTA: Mantener la solicitud en el panel principal, pero presentarla una única vez si aún no se ha decidido (no volver a mostrarla cada vez que se entra si el usuario pulsó Omitir o ya tomó decisión en el sistema operativo).

### (2) Contradicciones entre requisitos
6. [RESUELTA] `RF-5` (`CA-5.1`) impone solicitar permiso de cámara a pantalla completa al entrar al panel principal, pero `7. Fuera de alcance` excluye cualquier uso de cámara aquí y ninguna de las otras 16 especificaciones del proyecto (`001`–`017`) incluye funcionalidad alguna que utilice la cámara (incluso `008` excluye explícitamente fotos de cámara).
   RESPUESTA: Se conserva como pre-solicitud informativa única en primera entrada (`CA-5.1` y `CA-5.2`) sin repetirla tras omitirse o decidirse.
7. [RESUELTA] `CA-3.1` muestra el estado vacío global únicamente cuando miembros, recompensas cobradas y metas están todos vacíos, pero `CA-3.3` y `CA-3.4` usan cláusulas condicionales ("Donde existan..."), dejando sin definir si las secciones individuales sin datos se ocultan por completo o muestran su propio estado vacío cuando sí existen miembros registrados.
   RESPUESTA: Ocultar silenciosamente las secciones individuales vacías cuando exista contenido en al menos una sección, mostrando el estado vacío global solo si las 3 secciones están vacías.

### (3) Casos límite no cubiertos
8. [RESUELTA] No se especifica si al regresar al panel principal tras registrar miembros (`008`) o cobrar recompensas/metas (`014`) los datos del panel deben recargarse automáticamente sin requerir que el usuario haga `pull-to-refresh`.
   RESPUESTA: Sí: al volver al panel principal después de registrar miembros (`008`) o cobrar una recompensa/meta (`014`), actualizar automáticamente los datos del panel sin obligar a deslizar manualmente.
9. [RESUELTA] No se especifica el comportamiento del panel principal si durante las consultas iniciales la sesión del usuario ha expirado y no puede renovarse (si queda en `CA-1.3` o redirige automáticamente a inicio de sesión limpiando credenciales).
   RESPUESTA: Si la sesión expiró y no puede renovarse, limpiar credenciales locales, avisar al usuario y redirigir a Inicio de sesión (`001`).
10. [RESUELTA] No se especifica cómo se comporta la interfaz en `CA-2.1` si el nombre de la familia o los datos para construir la inicial del padre no están disponibles localmente.
    RESPUESTA: Si falta nombre familiar o dato de inicial en el encabezado, mostrar un título familiar genérico localizado y avatar por defecto.

### (4) Conflictos con `IA/CONSTITUTION.md`
11. [RESUELTA] Mantener controles visibles en interfaz sin comportamiento funcional definido (botón de pago en tarjetas de recompensas cobradas, acción vacía en tarjetas de metas e ítems de barra inferior sin navegación) incumple el principio *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Definidos explícitamente el pago con PIN en `CA-3.5`/`CA-3.6`, el carácter informativo de tarjetas de metas en `CA-3.7`, la visibilidad permanente del menú `+` en `CA-4.1` y la navegación de la barra inferior en `CA-4.2`.
12. [RESUELTA] El caso límite *"Permiso de cámara denegado previamente"* deja dos alternativas abiertas ("Debe respetarse la decisión o guiar al usuario..."), vulnerando *"La spec manda"* al no fijar una única regla verificable.
    RESPUESTA: Regla única fijada en `CA-5.1` y `CA-5.2`: presentar una sola vez mientras no haya sido decidido ni omitido, y no volver a mostrarlo después.
