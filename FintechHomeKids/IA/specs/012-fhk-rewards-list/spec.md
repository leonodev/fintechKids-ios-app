# 012 — Rewards: Listado de recompensas familiares

## 1. Contexto y objetivo
Permitir que el padre o tutor consulte el catálogo de recompensas configuradas para la familia —ordenadas de la más reciente a la más antigua—, visualizando el costo requerido en su unidad real de Tiempo (horas, días, semanas o meses) y en KidsCoins, y accediendo de forma segura al flujo para crear nuevas recompensas.

## 2. Usuarios
- **Padre/Tutor autenticado:** Revisa las recompensas disponibles en la familia, recibe su actualización automática tras nuevas altas o mediante recarga manual e inicia la creación de nuevas recompensas.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero ver todas las recompensas que he definido junto con sus requisitos localizados en tiempo y en KidsCoins para tener visibilidad de los premios disponibles para mis hijos.
- **HU-2:** Como padre/tutor, quiero acceder directamente mediante el botón `+` a crear una nueva recompensa tanto desde la lista como desde el estado vacío, protegiendo esta pantalla frente a accesos no autorizados desde vistas infantiles.

## 4. Requisitos funcionales

### RF-1: Carga del catálogo, actualización, enlaces profundos y manejo de errores
- **CA-1.1 (EARS):** Cuando el usuario acceda al listado de recompensas, el sistema debe mostrar un estado de carga y consultar las recompensas de la familia reutilizando datos locales vigentes cuando corresponda.
- **CA-1.2 (EARS):** Cuando el usuario regrese al listado después de haber creado una recompensa en `013`, el sistema debe actualizar automáticamente las recompensas desde el servicio remoto para mostrar la nueva recompensa de inmediato.
- **CA-1.3 (EARS):** Cuando el usuario realice el gesto de deslizar hacia abajo (`pull-to-refresh`), tanto con lista cargada como en estado vacío, el sistema debe forzar la recarga desde el servicio remoto.
- **CA-1.4 (EARS):** Si falla la carga inicial sin recompensas previas en pantalla, entonces el sistema debe mostrar una vista de error localizada con botón para reintentar (nunca el estado vacío ni una lista en blanco); si falla una recarga (`pull-to-refresh`) habiendo recompensas ya visibles, entonces debe conservar visibles dichas recompensas y mostrar un aviso toast de error localizado.
- **CA-1.5 (EARS):** Si durante la consulta la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).
- **CA-1.6 (EARS):** Cuando la aplicación reciba el enlace profundo del listado de recompensas, si existe una actualización obligatoria activa (`004`) debe descartarlo; si no hay sesión activa debe conservar el destino pendiente hasta completar la autenticación en `001`; si hay sesión activa pero la aplicación se encuentra en una vista de flujo infantil (`009`, `014` o `015` en modo menor), debe solicitar primero el PIN parental de 4 dígitos antes de abrir esta pantalla (navegando directamente si ya se encuentra en contexto del padre/tutor).

### RF-2: Estado vacío y tarjetas informativas de recompensa
- **CA-2.1 (EARS):** Cuando la consulta finalice con éxito y no existan recompensas creadas para la familia, el sistema debe mostrar la animación de búsqueda vacía junto con un mensaje explicativo localizado.
- **CA-2.2 (EARS):** Cuando existan recompensas configuradas, el sistema debe mostrarlas ordenadas de más reciente a más antigua mediante tarjetas puramente informativas (sin acción al tocarlas), presentando para cada una: el nombre en mayúsculas (limitado a un máximo de 2 líneas con truncado limpio sin solapar la animación), el texto explicativo de obtención, el valor y unidad real de tiempo configurada (`hora/horas`, `día/días`, `semana/semanas` o `mes/meses`, sin concatenar etiquetas fijas adicionales) localizada con concordancia singular/plural, y el valor en `KidsCoin/KidsCoins` con formato legible y concordancia singular/plural.

### RF-3: Acceso a creación de recompensas
- **CA-3.1 (EARS):** El sistema debe mostrar en la esquina inferior (tanto en estado vacío como con datos cargados) un único botón flotante `+` que, al pulsarse, navegue a la pantalla de creación de recompensas (`013`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los títulos, mensajes vacíos, unidades reales de tiempo y KidsCoins (en singular y plural), estados de error/carga y validación de PIN deben observar el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Seguridad funcional):** El enlace profundo hacia la gestión de recompensas nunca debe eludir la autenticación ni exponer acciones parentales a un menor sin validar el PIN parental cuando se invoque desde flujo infantil.
- **RNF-3 (Trazabilidad):** Los errores reportables durante la carga de recompensas deben enviarse a analítica.

## 6. Casos límite
- **Cancelación al salir de pantalla:** Si el usuario vuelve atrás durante la carga inicial, la operación cancelada finaliza silenciosamente.
- **Fallo en carga inicial frente a fallo en `pull-to-refresh`:** En carga inicial muestra vista dedicada de error con botón Reintentar; en `pull-to-refresh` conserva las recompensas visibles y notifica mediante aviso toast.
- **Regreso tras crear una recompensa (`013`):** El listado se refresca automáticamente mostrando la nueva recompensa en primer lugar sin exigir `pull-to-refresh` manual.
- **Enlace profundo sin sesión o en modo menor:** Sin sesión se pospone hasta autenticarse en `001`; en modo menor solicita el PIN parental de 4 dígitos antes de navegar.
- **Nombres largos o valores iguales a `1`:** Los títulos en mayúsculas se truncan limpiamente a un máximo de 2 líneas y las unidades de tiempo/KidsCoins usan su forma singular localizada cuando el valor es `1`.
- **Sesión caducada e irrecuperable:** Limpia credenciales locales y redirige a Inicio de sesión (`001`).

## 7. Fuera de alcance
- Edición o eliminación de recompensas existentes desde el listado.
- Canje directo de una recompensa desde este catálogo general (el canje ocurre al cobrar una tarea aprobada en `014`).

## 8. Criterios de finalización
- Se listan las recompensas familiares de más reciente a más antigua como tarjetas informativas con nombre truncado limpiamente (máx. 2 líneas) y valores requeridos en su unidad real de tiempo localizada y en KidsCoins (con concordancia singular/plural).
- Si no hay recompensas tras carga exitosa, se muestra el estado vacío correspondiente; si falla la carga inicial, se muestra vista de error con botón Reintentar (o toast no destructivo en `pull-to-refresh`).
- El botón `+` abre la creación de recompensas (`013`), el regreso desde `013` refresca automáticamente la lista y el enlace profundo respeta actualización obligatoria, autenticación y PIN parental desde flujo infantil.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `RF-1` no define ningún criterio `CA` de error cuando falla la consulta inicial o el `pull-to-refresh`, dejando sin especificar si debe mostrarse una vista de error con botón de reintento o un modal informativo.
   RESPUESTA: Coherente con `010`: en fallo de carga inicial sin datos mostrar vista de error localizada con botón Reintentar; en fallo de `pull-to-refresh` conservar la lista con aviso toast; y redirigir a `001` limpiando credenciales si la sesión expiró sin renovación posible.
2. [RESUELTA] `CA-1.3` indica navegar directamente a esta pantalla al recibir su enlace profundo, pero no especifica cuál es su ruta funcional ni qué debe ocurrir cuando el usuario que abre el enlace **no está autenticado** (`2. Usuarios` restringe esta pantalla a Padre/Tutor autenticado) o cuando hay una actualización obligatoria activa (`004`).
   RESPUESTA: Descartar el enlace si hay actualización obligatoria (`004`); si no hay sesión activa conservarlo pendiente hasta autenticarse en `001`; y con sesión activa navegar directamente salvo que esté en flujo infantil (donde pide PIN parental).
3. [RESUELTA] `CA-2.2` no especifica el orden en que deben mostrarse las recompensas ni si tocar una tarjeta debe disparar alguna acción o comportarse como vista estática sin interacción.
   RESPUESTA: Coherente con `010`: ordenar de más reciente a más antigua y dejar las tarjetas como puramente informativas (sin acción al tocarlas).

### (2) Contradicciones entre requisitos
4. [RESUELTA] `HU-1` habla de "requisitos en horas", mientras que `CA-2.2` habla de "valores requeridos tanto en tiempo como en KidsCoins" y la spec `013` (`CA-1.1`) permite crear recompensas en `horas`, `días`, `semanas` o `meses`; en el comportamiento actual se concatena siempre la etiqueta fija localizada de "horas" aunque la recompensa haya sido creada en días, semanas o meses.
   RESPUESTA: Ajustada `HU-1` y exigido en `CA-2.2` mostrar únicamente la unidad real de tiempo elegida (`horas`, `días`, `semanas` o `meses`, sin concatenar `"Horas"` fijo) localizada en los 4 idiomas.
5. [RESUELTA] El caso límite *"Error de red al obtener recompensas"* prohíbe dejar una pantalla vacía confusa, contradiciendo el comportamiento actual donde el estado de error renderiza el listado estándar/vacío sin mostrar el error capturado.
   RESPUESTA: Resuelto en `CA-1.4`: los fallos de carga inicial renderizan una vista dedicada de error con botón Reintentar, nunca el estado vacío ni una lista en blanco.
6. [RESUELTA] `CA-1.1` admite datos previamente almacenados mientras el caso límite *"Regreso tras crear una recompensa"* exige mostrar de inmediato la recompensa recién creada al volver desde `013`, sin que ninguna de las dos specs defina la recarga o invalidación tras la creación.
   RESPUESTA: Al regresar tras crear una recompensa en `013`, actualizar automáticamente el listado desde el servicio remoto (`CA-1.2`).

### (3) Casos límite no cubiertos
7. [RESUELTA] No se especifica cómo se visualiza en `CA-2.2` si un menor está operando el dispositivo (por ejemplo, si un menor pulsa un enlace profundo de listado de recompensas reservado al Padre/Tutor).
   RESPUESTA: Si el enlace profundo se recibe mientras la aplicación está en flujo infantil (`009`, `014` o `015` modo menor), solicitar el PIN parental de 4 dígitos antes de abrir esta pantalla de gestión parental (`CA-1.6`).
8. [RESUELTA] No se especifica el truncado o distribución visual en `CA-2.2` para nombres de recompensa extensos en mayúsculas y concordancia singular/plural de las unidades de tiempo en los cuatro idiomas.
   RESPUESTA: Truncar nombres largos en mayúsculas en hasta 2 líneas sin solapar la animación y aplicar concordancia singular/plural localizada tanto en la unidad de tiempo como en `KidsCoin/KidsCoins`.

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] `CA-1.1` incluye detalles técnicos de implementación ("utilizando caché cuando corresponda"), prohibidos en especificaciones funcionales por `IA/SPECIFICATION.md` e `IA/CONSTITUTION.md`.
   RESPUESTA: Sustituido "utilizando caché cuando corresponda" por lenguaje funcional ("reutilizando datos locales vigentes cuando corresponda").
