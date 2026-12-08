# 009 — Members: Detalle del miembro

## 1. Contexto y objetivo
Ofrecer una vista dedicada para cada miembro (hijo/menor) de la familia donde consultar su saldo acumulado (KidsCoins y Tiempo), su nivel calculado por progreso, sus metas en curso y sus recompensas pendientes con unidades y estados vacíos localizados, además de permitirle acceder a sus tareas disponibles y previsualizar las próximas secciones financieras bloqueadas.

## 2. Usuarios
- **Miembro (Hijo/Menor) acompañado por el Padre/Tutor:** Consulta su progreso, nivel, saldos, metas y recompensas pendientes, entra a realizar tareas y visualiza los módulos futuros bloqueados.

## 3. Historias de usuario
- **HU-1:** Como miembro de la familia, quiero ver cuántas KidsCoins, qué nivel y cuánto tiempo he acumulado, así como mis metas y recompensas pendientes, para saber cuánto me falta para conseguir lo que quiero.
- **HU-2:** Como miembro de la familia, quiero acceder directamente a mis tareas disponibles desde mi perfil para empezar a ganar recompensas.

## 4. Requisitos funcionales

### RF-1: Carga integral del miembro, actualización y manejo de errores
Al abrir el detalle o actualizarlo, el sistema obtiene la ficha del miembro, su saldo, sus metas y sus recompensas pendientes.
- **CA-1.1 (EARS):** Cuando se abra la pantalla de detalle de un miembro (o se regrese a ella tras realizar tareas o cobros), el sistema debe mostrar un estado de carga mientras consulta de forma concurrente la información del miembro, su saldo actual y sus metas y recompensas pendientes actualizadas.
- **CA-1.2 (EARS):** Cuando el usuario realice el gesto de deslizar hacia abajo (`pull-to-refresh`), el sistema debe actualizar la ficha del miembro, su saldo, sus metas en progreso y sus recompensas pendientes.
- **CA-1.3 (EARS):** Si falla la carga inicial del miembro o su saldo sin datos previos disponibles, entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado que, al confirmarse, regrese al panel principal (`006`); si falla una recarga (`pull-to-refresh`) cuando ya había datos cargados en pantalla, entonces debe conservar los datos visibles y mostrar un aviso toast de error localizado.
- **CA-1.4 (EARS):** Si durante las consultas la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).

### RF-2: Encabezado de bienvenida, avatar y cálculo de nivel
- **CA-2.1 (EARS):** Una vez cargados los datos, el sistema debe mostrar en el encabezado el avatar del miembro, el saludo de bienvenida con su nombre, la cantidad real de KidsCoins obtenidas (`0` cuando aún no exista saldo previo) y su nivel localizado.
- **CA-2.2 (EARS):** El sistema debe calcular el nivel del miembro a partir de sus KidsCoins obtenidas aplicando los siguientes tramos: `Nivel 1` de `0` a `99`, `Nivel 2` de `100` a `299`, `Nivel 3` de `300` a `599` y `Nivel 4` a partir de `600` KidsCoins.

### RF-3: Panel de saldo, metas y recompensas pendientes
- **CA-3.1 (EARS):** El sistema debe mostrar una tarjeta de saldo con la cantidad de KidsCoins obtenidas (`0` por defecto) y el tiempo acumulado disponible expresado en formato localizado de horas/minutos (`0h` por defecto cuando no exista saldo previo).
- **CA-3.2 (EARS):** El sistema debe mostrar la sección de metas del miembro con el contador total y, donde existan metas, un carrusel horizontal de tarjetas puramente informativas con el progreso acumulado respecto al objetivo y la unidad real de cada meta localizada en el idioma activo.
- **CA-3.3 (EARS):** El sistema debe mostrar la sección de recompensas pendientes del miembro con el contador total y, donde existan recompensas pendientes, un carrusel horizontal de tarjetas puramente informativas mostrando el nombre real de cada recompensa.
- **CA-3.4 (EARS):** Cuando el miembro tenga `0` metas o `0` recompensas pendientes, el sistema debe mostrar dentro de la sección correspondiente su contador `(0)` acompañado de un mensaje orientativo localizado de estado vacío en lugar de un espacio en blanco.

### RF-4: Acceso a tareas del miembro y barra inferior con módulos próximos
- **CA-4.1 (EARS):** Cuando la ficha del miembro esté cargada y el usuario pulse el botón de ver tareas, el sistema debe navegar a la pantalla de tareas (`015`) en modo selección infantil con los datos del miembro actual.
- **CA-4.2 (EARS):** El sistema debe mostrar la barra de navegación inferior del miembro con las cuatro opciones futuras bloqueadas —Gastos, Préstamos, Movimientos y Transferencias— debidamente localizadas y con icono de candado.
- **CA-4.3 (EARS):** Cuando el usuario toque cualquiera de las cuatro opciones bloqueadas de la barra inferior del miembro, el sistema debe mostrar un aviso toast informativo localizado indicando que la funcionalidad estará disponible próximamente.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos (bienvenida, nivel, unidades de saldo y de metas, botón de tareas, estados vacíos, títulos de metas/recompensas, los cuatro ítems de la barra inferior y el aviso de "Próximamente") deben estar localizados en inglés (base), español, francés e italiano, sin ningún texto fijo en un solo idioma.
- **RNF-2 (Rendimiento percibido):** La carga inicial de datos del miembro, saldo, metas y recompensas debe ejecutarse de forma concurrente.
- **RNF-3 (Trazabilidad):** Los errores reportables al consultar miembro o saldo deben registrarse en analítica sin exponer datos personales del menor.

## 6. Casos límite
- **Miembro recién creado sin saldo previo:** Se muestran `0` KidsCoins, `Nivel 1` y `0h` de tiempo acumulado (nunca valores fijos arbitrarios).
- **Miembro con `(0)` metas o `(0)` recompensas pendientes:** Cada sección vacía muestra su contador `(0)` y un mensaje orientativo localizado.
- **Fallo en carga inicial frente a fallo en `pull-to-refresh`:** En carga inicial presenta un modal de error localizado que al confirmarse regresa al panel principal (`006`); en `pull-to-refresh` conserva los datos mostrados y notifica mediante toast.
- **Toque en opciones bloqueadas de la barra inferior:** Muestra aviso toast localizado de "Próximamente" sin cambiar de pantalla.
- **Sesión caducada e irrecuperable:** Limpia credenciales locales y redirige a Inicio de sesión (`001`).

## 7. Fuera de alcance
- Edición del nombre o avatar del miembro desde su vista de detalle.
- Canje directo de recompensas o aporte directo a metas desde esta pantalla (se gestionan al cobrar tareas aprobadas en `014`).
- Operativa funcional completa de Gastos, Préstamos, Movimientos y Transferencias más allá de su aviso localizado de "Próximamente".

## 8. Criterios de finalización
- Al abrir un miembro se muestran su avatar, bienvenida, KidsCoins reales (`0` por defecto), nivel calculado por tramos (`Nivel 1` a `Nivel 4`), tiempo localizado (`0h` por defecto), metas informativas con su unidad real localizada y recompensas pendientes informativas con su nombre real (o mensaje vacío localizado si alguna sección tiene `0`).
- El botón de ver tareas navega a la lista de tareas en modo infantil para ese miembro, y las cuatro opciones de la barra inferior (Gastos, Préstamos, Movimientos y Transferencias) están localizadas y muestran aviso toast de "Próximamente".
- El gesto `pull-to-refresh` (y el regreso desde tareas/cobro) actualiza ficha, saldo, metas y recompensas; un error en carga inicial muestra modal de error y regresa al panel principal.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-2.1` exige mostrar un "indicador de nivel con sus KidsCoins obtenidas", pero no define la regla o fórmula de negocio con la que se calcula el nivel del miembro ni los umbrales de cada nivel.
   RESPUESTA: Calcular el nivel por tramos de KidsCoins obtenidas (`Nivel 1`: `0–99`, `Nivel 2`: `100–299`, `Nivel 3`: `300–599`, `Nivel 4`: `600+`).
2. [RESUELTA] `CA-3.1` exige mostrar "el tiempo acumulado disponible", sin especificar en qué unidad o formato de visualización se expresa (horas, minutos, días o formato compuesto).
   RESPUESTA: Mostrar el tiempo disponible del saldo con formato localizado de horas/minutos (`0h` por defecto cuando no exista saldo previo).
3. [RESUELTA] `RF-1` no incluye ningún criterio `CA` de error, y el caso límite *"Error al consultar miembro o saldo"* solo indica que "debe gestionarse", sin definir qué vista o modal de error se presenta al usuario ni si incluye botón de reintento (actualmente el error solo se registra internamente sin feedback visual).
   RESPUESTA: Si falla la carga inicial, mostrar un modal de error localizado que al confirmarse regrese al Panel principal (`006`); si falla un `pull-to-refresh`, conservar los datos previos visibles mostrando un aviso toast localizado; y si la sesión expiró sin renovación posible, limpiar credenciales y redirigir a `001`.
4. [RESUELTA] `CA-4.2` indica mostrar la barra de navegación inferior del miembro donde existan elementos configurados, sin definir qué opciones pertenecen al alcance real ni a qué pantallas deben navegar (actualmente incluye opciones como gastos, préstamos e ítems provisionales que no navegan).
   RESPUESTA: Mantener la barra inferior con las 4 opciones futuras (Gastos, Préstamos, Movimientos y Transferencias) localizadas en los 4 idiomas con icono de bloqueo y mostrar un aviso toast localizado de "Próximamente" al tocarlas.

### (2) Contradicciones entre requisitos
5. [RESUELTA] `CA-1.1` consulta al entrar la información del miembro y su saldo, pero `CA-1.2` (`pull-to-refresh`) solo vuelve a consultar el saldo, dejando sin refrescar tanto la ficha del miembro como las metas en progreso y recompensas pendientes (que fueron recibidas estáticamente al navegar desde `006` `CA-3.2`).
   RESPUESTA: Tanto en `pull-to-refresh` como al regresar de tareas/cobro, actualizar ficha, saldo, metas en progreso y recompensas pendientes del miembro.
6. [RESUELTA] El caso límite *"Miembro sin saldo previo"* exige mostrar `0` como valor neutro por defecto, lo cual contradice el comportamiento actual donde el indicador de nivel muestra el valor fijo `740` cuando no hay saldo cargado.
   RESPUESTA: Eliminar el valor fijo `740` y usar siempre `0` cuando no exista saldo previo.
7. [RESUELTA] En las tarjetas de metas de `CA-3.2` se muestra actualmente la etiqueta fija `"Hours"`, lo que contradice la spec `011` (`CA-1.1`–`CA-1.3`), donde las metas pueden haberse creado en días, semanas, meses o KidsCoins.
   RESPUESTA: Sustituir el texto fijo `"Hours"` por la unidad real de cada meta localizada en los 4 idiomas.

### (3) Casos límite no cubiertos
8. [RESUELTA] No se especifica qué diseño o mensaje orientativo se muestra dentro del área de cada carrusel cuando el contador es `(0)` en *"Miembro sin metas o sin recompensas pendientes"* (mostrar un hueco en blanco frente a un mensaje de estado vacío).
   RESPUESTA: Cuando una sección tenga `(0)` elementos, mostrar un mensaje orientativo localizado de estado vacío en lugar de un hueco en blanco.
9. [RESUELTA] No se especifica si las tarjetas de metas (`CA-3.2`) o las tarjetas de recompensas pendientes (`CA-3.3`) tienen alguna respuesta al tocarlas o son estrictamente informativas.
   RESPUESTA: Dejar ambas tarjetas como puramente informativas y mostrar el nombre real de la recompensa en cada tarjeta de recompensa pendiente.

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] La existencia de textos visibles fijos en inglés (`"Hours"`, `"Item 3"`, `"Item 4"`) sin localizar en los cuatro idiomas obligatorios (`en`, `es`, `fr`, `it`) incumple directamente el principio innegociable de **Idioma y localización** de `IA/CONSTITUTION.md`.
    RESPUESTA: Eliminados los textos fijos y exigida la localización completa de unidades reales y de los 4 módulos de barra inferior (Gastos, Préstamos, Movimientos y Transferencias) en los 4 idiomas.
11. [RESUELTA] Mantener elementos de barra inferior sin destino funcional, un valor numérico fijo (`740`) sin regla de negocio y un manejo de error sin interfaz definida contradice *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Fijadas reglas verificables para el cálculo de nivel (`CA-2.2`), modal de error con retorno al panel (`CA-1.3`) y aviso toast de "Próximamente" en la barra inferior (`CA-4.2` y `CA-4.3`).
