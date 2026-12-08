# 015 — Tasks: Listado de tareas (Padre e Hijo)

## 1. Contexto y objetivo
Mostrar el catálogo de plantillas de tareas reutilizables configuradas por la familia —ordenadas de más reciente a más antigua— adaptando la experiencia según quién accede: en modo Padre/Tutor permite revisar las tareas creadas con sus premios vigentes y acceder a crear nuevas; en modo Hijo/Menor (desde el detalle de un miembro) permite visualizar las mismas tareas con sus premios y seleccionar cualquiera para realizarla.

## 2. Usuarios
- **Padre/Tutor autenticado (acceso desde panel principal):** Consulta las tareas creadas con sus premios y accede al flujo de creación de tareas.
- **Miembro / Hijo acompañado (acceso desde detalle del miembro):** Visualiza las tareas disponibles con sus recompensas y toca una tarea para realizarla.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero ver la lista de tareas que he creado junto con sus premios en KidsCoins y tiempo y disponer de un botón para añadir nuevas tareas para mantener actualizado el plan familiar.
- **HU-2:** Como miembro de la familia, quiero ver las tareas disponibles junto con las KidsCoins y el tiempo que puedo ganar en cada una para elegir qué tarea realizar.

## 4. Requisitos funcionales

### RF-1: Carga, actualización, estado vacío común y manejo de errores
- **CA-1.1 (EARS):** Al abrir la pantalla de tareas, el sistema debe mostrar un estado de carga y obtener el listado de tareas de la familia reutilizando datos locales vigentes cuando corresponda.
- **CA-1.2 (EARS):** Cuando el padre/tutor regrese a esta pantalla después de haber creado una tarea en `016`, el sistema debe actualizar automáticamente el listado desde el servicio remoto para mostrar de inmediato la tarea recién creada.
- **CA-1.3 (EARS):** Cuando el usuario realice el gesto de deslizar hacia abajo (`pull-to-refresh`), tanto con lista cargada como en estado vacío, el sistema debe forzar la recarga desde el servicio remoto.
- **CA-1.4 (EARS):** Cuando la consulta finalice con éxito y no existan tareas creadas para la familia, el sistema debe mostrar exactamente la misma vista de estado vacío localizada (animación de búsqueda vacía y mensaje informativo común con soporte de `pull-to-refresh`) para ambos roles, mostrando el botón flotante `+` en modo Padre/Tutor y ocultándolo en modo Hijo/Menor.
- **CA-1.5 (EARS):** Si falla la carga inicial sin tareas previas en pantalla, entonces el sistema debe mostrar una vista dedicada de error localizada con botón para reintentar (nunca una pantalla en blanco); si falla una recarga (`pull-to-refresh`) habiendo tareas ya visibles, entonces debe conservar visibles dichas tareas y mostrar un aviso toast de error localizado.
- **CA-1.6 (EARS):** Si durante la consulta la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`).

### RF-2: Modo Padre/Tutor (gestión de catálogo)
- **CA-2.1 (EARS):** Donde la pantalla NO provenga de selección de miembro, el sistema debe mostrar el encabezado de padre con su avatar/inicial (o respaldo `"—"` si faltase) y el listado de tareas ordenado de más reciente a más antigua mediante tarjetas puramente informativas (sin acción al tocarlas), presentando en cada una: icono, título (limitado a un máximo de 2 líneas con truncado limpio), descripción (únicamente si no está vacía, colapsando su espacio cuando se haya creado sin descripción) y los premios otorgados en KidsCoins y en Tiempo con su unidad real localizada.
- **CA-2.2 (EARS):** Donde la pantalla NO provenga de selección de miembro, el sistema debe mostrar un único botón flotante `+` (tanto en lista cargada como en estado vacío) que, al pulsarse, navegue a la creación de nueva tarea (`016`).

### RF-3: Modo Hijo/Menor (selección para realizar tarea reutilizable)
- **CA-3.1 (EARS):** Al abrir la pantalla en modo Hijo/Menor, si falta el miembro asociado o sus datos son inválidos, entonces el sistema debe mostrar un modal de error localizado y regresar a la pantalla anterior al confirmarlo.
- **CA-3.2 (EARS):** Donde la pantalla provenga de selección de un miembro válido, el sistema debe mostrar el encabezado infantil con el título de tareas disponibles y el avatar del miembro seleccionado, ocultar el botón `+` y listar las tareas de más reciente a más antigua mostrando título (máx. 2 líneas), descripción (colapsando su hueco si está vacía) y los premios en KidsCoins y Tiempo con su unidad localizada.
- **CA-3.3 (EARS):** Cuando el usuario toque una tarjeta de tarea en modo Hijo/Menor, el sistema debe navegar a la pantalla de inicio/realización de tarea (`017`) pasando la tarea y el miembro; dado que las tareas del catálogo actúan como plantillas reutilizables, cada tarea permanece disponible en el listado tras completarse para poder realizarse múltiples veces bajo supervisión y aprobación con PIN parental en `017`.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los encabezados, descripciones informativas, unidades reales de tiempo/KidsCoins (con concordancia singular/plural), estado vacío común, estados de carga y errores deben mostrarse en el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Trazabilidad):** Los errores reportables al obtener las tareas deben registrarse en analítica sin mostrar detalles técnicos al usuario.

## 6. Casos límite
- **Cancelación al salir de pantalla:** Si el usuario abandona la pantalla durante la consulta, la operación cancelada finaliza silenciosamente.
- **Lista de tareas vacía:** Ambos roles ven la misma vista vacía localizada con animación y `pull-to-refresh`, diferenciándose únicamente en la visibilidad del botón `+` (visible solo para el Padre/Tutor).
- **Fallo en carga inicial frente a `pull-to-refresh`:** En fallo inicial muestra vista dedicada de error con botón Reintentar; en `pull-to-refresh` conserva las tareas visibles con aviso toast localizado.
- **Regreso desde creación de tarea (`016`):** El listado se refresca automáticamente mostrando la nueva tarea al principio.
- **Tarea creada sin descripción:** El contenedor de descripción colapsa su espacio sin dejar huecos vacíos desalineados.
- **Modo Hijo/Menor sin miembro válido:** Muestra modal de error localizado y regresa a la pantalla previa.
- **Reutilización de tareas:** Las tareas no desaparecen al completarse; quedan disponibles como plantillas reutilizables sujetas siempre a aprobación con PIN parental (`017`).

## 7. Fuera de alcance
- Edición, reordenación o eliminación de tareas existentes desde la lista.
- Filtrado o búsqueda de tareas por tipo de recompensa o duración.
- Límites diarios o semanales de repetición por tarea.

## 8. Criterios de finalización
- En ambos modos las tareas se ordenan de más reciente a más antigua mostrando título (máx. 2 líneas), descripción opcional (sin hueco si está vacía) y premios en KidsCoins y Tiempo con unidad localizada.
- En modo Padre/Tutor las tarjetas son informativas, se muestra el botón `+` y el listado se refresca automáticamente al volver de `016`; en modo Hijo/Menor se oculta `+`, se valida el miembro al entrar y tocar una tarea abre `017` conservando la plantilla reutilizable en el catálogo.
- Se muestran vistas dedicadas de estado vacío común y de error con Reintentar (o toast no destructivo en `pull-to-refresh`).

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `RF-1` carece de criterios `CA` para el estado de error al fallar la consulta inicial o el `pull-to-refresh`, sin especificar si se muestra una pantalla de error con botón de reintento o un modal informativo.
   RESPUESTA: Coherente con `010` y `012`: en fallo de carga inicial sin tareas mostrar vista de error localizada con botón Reintentar; en fallo de `pull-to-refresh` conservar la lista con aviso toast; cancelar silenciosamente al salir; y redirigir a `001` si la sesión expiró sin renovación.
2. [RESUELTA] `RF-2` y `RF-3` no definen en criterios `CA` el contenido visual, mensaje ni acciones del estado vacío cuando no hay tareas creadas, ni cómo difiere dicho estado vacío entre el modo Padre/Tutor y el modo Hijo/Menor.
   RESPUESTA: Mostrar exactamente el mismo mensaje y vista de estado vacío localizada (con animación y `pull-to-refresh`) para ambos roles, ocultando únicamente el botón `+` en modo Hijo/Menor (`CA-1.4`).
3. [RESUELTA] No se especifica el orden en que deben listarse las tareas ni si en modo Hijo/Menor las tarjetas muestran también la descripción de la tarea además del título y los premios (`CA-3.2`).
   RESPUESTA: Ordenar de más reciente a más antigua y mostrar en ambos modos título (máx. 2 líneas), descripción opcional y premios de KidsCoins y Tiempo con unidad localizada.

### (2) Contradicciones entre requisitos
4. [RESUELTA] Los casos límite *"Lista de tareas vacía"* y *"Error al obtener las tareas"* exigen mostrar estados claros y opción de reintento, lo cual contradice el comportamiento actual donde ni existe vista vacía dedicada ni vista de error (renderizando un contenedor en blanco).
   RESPUESTA: Incorporados explícitamente en `CA-1.4` y `CA-1.5` la vista vacía común y la vista dedicada de error con botón Reintentar.
5. [RESUELTA] `CA-2.1` omite mostrar en modo Padre/Tutor las recompensas (KidsCoins y Tiempo) de cada tarea que el propio padre configuró en `016`, impidiéndole verificar desde su listado los premios vigentes (`HU-1`).
   RESPUESTA: Las tarjetas en modo Padre/Tutor son informativas y también muestran los premios de KidsCoins y Tiempo con unidad localizada (`CA-2.1`).
6. [RESUELTA] `CA-1.1` contempla reutilizar datos previamente cargados al abrir la pantalla, lo que entra en conflicto con la actualización inmediata esperada al regresar desde `016` (`CA-3.2`) tras crear una nueva tarea.
   RESPUESTA: Refrescar automáticamente el listado desde el servicio remoto al regresar tras crear una tarea en `016` (`CA-1.2`).

### (3) Casos límite no cubiertos
7. [RESUELTA] En `CA-3.3`, si la pantalla se abrió en modo Hijo/Menor pero falta o es inválido el miembro asociado, el sistema ignora silenciosamente el toque sin mostrar error ni redirigir a un estado seguro.
   RESPUESTA: Validar al entrar en modo Hijo/Menor; si falta o es inválido el miembro asociado, mostrar modal de error localizado y regresar a la pantalla anterior (`CA-3.1`).
8. [RESUELTA] No se especifica cómo se renderiza una tarjeta en `CA-2.1` cuando una tarea fue creada con la descripción vacía (permitido por `016` `CA-2.1`).
   RESPUESTA: Mostrar la descripción únicamente si tiene contenido, colapsando su espacio cuando esté vacía (`CA-2.1` y `CA-3.2`).
9. [RESUELTA] No se especifica si una misma tarea del catálogo puede ser realizada ilimitadas veces seguidas por el mismo miembro o si cambia de disponibilidad tras completarse.
   RESPUESTA: Definir las tareas del catálogo como plantillas reutilizables que permanecen disponibles y pueden realizarse múltiples veces bajo supervisión y aprobación con PIN parental en `017` (`CA-3.3`).

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] En `CA-1.1` y `8. Criterios de finalización` se mencionan términos técnicos ("caché", "servidor"), contraviniendo la regla de cero detalles técnicos de `IA/SPECIFICATION.md` respaldada por `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituidos "caché" y "servidor" por lenguaje funcional ("datos locales vigentes", "servicio remoto").
11. [RESUELTA] No tener especificados en `RF` los estados vacío y de error para ambos roles infringe *"La spec manda"* de `IA/CONSTITUTION.md`, ya que obligaría a inventar mensajes y flujos visuales durante la implementación.
    RESPUESTA: Cerrados ambos flujos funcionales en `CA-1.4`, `CA-1.5` y `CA-3.1`.
