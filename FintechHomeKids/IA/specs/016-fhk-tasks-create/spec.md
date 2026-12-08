# 016 — Tasks: Creación de nueva tarea

## 1. Contexto y objetivo
Permitir que el padre o tutor cree nuevas plantillas de tareas familiares únicas definiendo su nombre, una descripción opcional y las dos recompensas equivalentes que otorgará al completarse: en Tiempo (cantidad entera acompañada de su unidad canónica en horas, días, semanas o meses) y en KidsCoins.

## 2. Usuarios
- **Padre/Tutor autenticado:** Configura una nueva tarea válida en el catálogo familiar.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero definir una tarea con su descripción opcional y las recompensas que otorga tanto en tiempo (con su unidad correspondiente) como en KidsCoins para que mis hijos puedan realizarla y elegir cómo cobrar su premio.

## 4. Requisitos funcionales

### RF-1: Validación de sesión y formulario de configuración de tarea
- **CA-1.1 (EARS):** Al abrir la pantalla de creación de tarea, si el correo del padre no está disponible localmente por sesión incompleta o corrupta, entonces el sistema debe limpiar la sesión local, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).
- **CA-1.2 (EARS):** El sistema debe presentar un campo obligatorio para el nombre de la tarea, un campo multilínea opcional para la descripción de la tarea (máximo `200` caracteres recortados), un selector de unidad para la recompensa en Tiempo (`horas`, `días`, `semanas` o `meses`) y campos numéricos enteros exclusivos para la cantidad de recompensa en Tiempo (`1` a `999`) y la cantidad de recompensa en KidsCoins (`1` a `99.999`).
- **CA-1.3 (EARS):** El sistema debe filtrar la entrada de los campos de recompensa en Tiempo y en KidsCoins (incluyendo pegado desde el portapapeles) para aceptar únicamente dígitos enteros positivos sin signos, letras ni decimales.

### RF-2: Validación previa al envío y unicidad del nombre
- **CA-2.1 (EARS):** Al evaluar los campos de texto, el sistema debe recortar espacios iniciales y finales; mientras el nombre recortado tenga menos de `2` o más de `50` caracteres (considerando longitud `0` si solo contiene espacios), la descripción recortada supere los `200` caracteres, no se haya seleccionado unidad para la recompensa en Tiempo, la recompensa en Tiempo no sea un entero entre `1` y `999` o la recompensa en KidsCoins no sea un entero entre `1` y `99.999`, el sistema debe mantener deshabilitado el botón de crear tarea.
- **CA-2.2 (EARS):** Cuando el nombre recortado tenga entre `2` y `50` caracteres, la descripción recortada tenga entre `0` y `200` caracteres, exista una unidad seleccionada y ambas recompensas sean enteros dentro de sus rangos (`1–999` para Tiempo y `1–99.999` para KidsCoins), el sistema debe habilitar el botón de crear tarea.
- **CA-2.3 (EARS):** Si al pulsar crear tarea el nombre recortado (sin distinguir mayúsculas ni minúsculas) ya coincide con otra tarea existente en el catálogo de la familia, entonces el sistema debe impedir el registro y mostrar un aviso toast localizado de nombre duplicado conservando los datos del formulario.

### RF-3: Registro canónico de la tarea y resultado
- **CA-3.1 (EARS):** Cuando el formulario sea válido y el nombre sea único, al pulsar crear tarea el sistema debe mostrar un estado de carga, bloquear el botón contra pulsaciones repetidas y registrar la tarea asociando el correo del padre, el nombre recortado con la primera letra en mayúscula, la descripción recortada (vacía si solo contenía espacios), las KidsCoins otorgadas y la recompensa en Tiempo expresada con un identificador canónico de unidad en inglés independiente del idioma activo de la interfaz (`hours`, `days`, `weeks`, `months`, con la equivalencia estándar de `013`: `1 h = 1 h`, `1 d = 24 h`, `1 sem = 168 h`, `1 mes = 720 h`).
- **CA-3.2 (EARS):** Cuando la tarea se cree con éxito, el sistema debe mostrar un modal de confirmación positiva que, al pulsarse entendido, cierre el modal y regrese al listado de tareas (`015`, el cual se actualizará automáticamente para mostrar la nueva tarea).
- **CA-3.3 (EARS):** Si la creación falla por error remoto o de conectividad, entonces el sistema debe mostrar un modal de error con el mensaje específico localizado (o mensaje general localizado de respaldo) y botón para cerrar el aviso permaneciendo en el formulario sin perder los datos.
- **CA-3.4 (EARS):** Si durante el envío la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización y separación canónica):** Todas las etiquetas visibles, opciones de unidad, carga, avisos toast y modales deben mostrarse en el idioma activo (`en` base, `es`, `fr` o `it`), manteniendo siempre en inglés canónico los identificadores internos de unidad registrados.
- **RNF-2 (Integridad de entrada):** Los campos de recompensa en Tiempo y en KidsCoins deben mostrar teclado numérico y rechazar caracteres no numéricos al teclear o pegar.
- **RNF-3 (Trazabilidad):** Los errores reportables ocurridos durante la creación deben registrarse en analítica.

## 6. Casos límite
- **Descripción vacía o solo espacios:** Se admite como opcional y se registra limpia como cadena vacía (`""`), colapsando su hueco visual en `015`.
- **Nombre vacío, solo espacios o fuera de `2–50` caracteres:** Mantiene deshabilitado el botón de crear tarea.
- **Nombre de tarea duplicado en la familia:** Impide el alta y notifica mediante aviso toast localizado conservando el formulario.
- **Recompensas en `0`, fuera de rango o pegado no numérico:** Se filtran caracteres no numéricos y el botón permanece deshabilitado fuera de `1–999` (Tiempo) y `1–99.999` (KidsCoins).
- **Cambio de idioma en la app (`007`):** Al guardarse la unidad en formato canónico (`hours`, `days`, `weeks`, `months`), todas las conversiones y traducciones posteriores funcionan sin degradación en los 4 idiomas.
- **Cancelación al salir de pantalla:** Si el usuario abandona la pantalla durante el guardado, la operación cancelada finaliza silenciosamente.
- **Sesión sin correo del padre o sesión expirada irrecuperable:** Se limpia la sesión local y se redirige a Inicio de sesión (`001`).

## 7. Fuera de alcance
- Asignación de una tarea a un único miembro concreto (las tareas pertenecen al catálogo familiar reutilizable).
- Configuración de recurrencia automática (diaria/semanal), duración cronometrada fija obligatoria o recordatorios push.
- Edición o eliminación de tareas ya creadas.

## 8. Criterios de finalización
- El botón de creación permanece deshabilitado hasta completar nombre válido (`2–50` caracteres recortados), descripción opcional (`0–200` caracteres), unidad de recompensa en Tiempo y enteros válidos para Tiempo (`1–999`) y KidsCoins (`1–99.999`), filtrando pegados no numéricos y bloqueando dobles pulsaciones.
- La unidad de Tiempo se guarda en formato canónico independiente del idioma y se impiden nombres de tarea duplicados en la familia.
- Una creación exitosa muestra el modal de confirmación y regresa al listado de tareas (`015`) actualizado automáticamente; un fallo muestra el modal de error localizado sin perder lo escrito en el formulario.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `1. Contexto` y `HU-1` hablan de "duración de referencia" / "duración" como atributo separado de la "recompensa en tiempo", mientras que `CA-1.1` presenta un único selector de unidad de duración y un único campo numérico de recompensa en Tiempo; no queda claro si el selector de unidad expresa la unidad de la recompensa en Tiempo otorgada o cuánto dura ejecutar la tarea.
   RESPUESTA: Aclarado en toda la spec que el selector de unidad (`horas`, `días`, `semanas`, `meses`) define la unidad de la recompensa en Tiempo que otorga la tarea (mientras el tiempo real dedicado a realizarla se cronometra en `017`).
2. [RESUELTA] `RF-2` (`CA-2.1` y `CA-2.2`) no especifica si la descripción de la tarea es obligatoria u opcional, ni los límites máximos de longitud para nombre y descripción.
   RESPUESTA: Nombre obligatorio recortado de `2` a `50` caracteres útiles (con primera letra en mayúscula) y descripción confirmada como opcional de `0` a `200` caracteres recortados (donde solo espacios se guarda vacía).
3. [RESUELTA] `CA-2.1` solo exige que las recompensas en Tiempo y en KidsCoins no estén vacías, sin especificar si ambas deben ser estrictamente mayores que cero o si se admite `0` en alguna de ellas, ni cuál es su límite máximo.
   RESPUESTA: Coherente con `011` y `013`: exigir enteros positivos limitando la recompensa en Tiempo a `1–999` y en KidsCoins a `1–99.999`, manteniendo deshabilitado el botón mientras no se cumpla.

### (2) Contradicciones entre requisitos
4. [RESUELTA] El comportamiento actual descrito en `6. Casos límite` envía la unidad de duración usando el texto traducido del idioma activo (por ejemplo, `"Horas"`, `"Hours"`, `"Heures"`), lo cual contradice `RNF-1` (operatividad consistente en los 4 idiomas) y rompe los flujos `014` (`CA-3.1` y `CA-4.2`) y `015` (`CA-3.2`) cuando la familia cambia el idioma de la aplicación en `007`.
   RESPUESTA: Guardar la unidad en formato canónico en inglés independiente del idioma activo (`hours`, `days`, `weeks`, `months`) con la equivalencia estándar de `013` (`CA-3.1`).
5. [RESUELTA] `CA-3.1` exige asociar la tarea al correo del padre/tutor, pero `RF-2` y `RF-3` no definen qué ocurre si dicho correo no se encuentra disponible localmente al pulsar crear.
   RESPUESTA: Validar al abrir la pantalla que exista el correo del padre; si falta por sesión corrupta o si la sesión expira sin renovación, limpiar sesión local y redirigir a `001` (`CA-1.1` y `CA-3.4`).
6. [RESUELTA] `CA-3.2` regresa al listado de tareas tras crear con éxito, pero `015` (`CA-1.1`) no fuerza actualización al reaparecer, pudiendo no mostrar la tarea recién creada sin intervención manual del usuario.
   RESPUESTA: Al regresar a `015` tras crear con éxito la tarea, el listado se refresca automáticamente desde el servicio remoto (`CA-3.2` y `015` `CA-1.2`).

### (3) Casos límite no cubiertos
7. [RESUELTA] No se contempla el caso en que el nombre de la tarea contenga únicamente espacios en blanco, lo cual superaría `CA-2.1` ("esté vacío") y habilitaría el envío.
   RESPUESTA: Recortar espacios iniciales y finales antes de validar; solo espacios equivale a longitud `0` y mantiene el botón deshabilitado (`CA-2.1`).
8. [RESUELTA] No se especifica si se permiten tareas con nombres duplicados dentro del catálogo de la misma familia.
   RESPUESTA: Impedir nombres de tarea duplicados en la familia (sin distinguir mayúsculas ni minúsculas) mostrando un aviso toast localizado y conservando el formulario (`CA-2.3`).
9. [RESUELTA] No se especifica qué ocurre al pegar contenido no numérico desde el portapapeles en los campos de Tiempo y KidsCoins ni frente a doble pulsación del botón de crear tarea.
   RESPUESTA: Filtrar cualquier carácter no numérico incluso al pegar desde el portapapeles (`CA-1.3`) y bloquear el botón "Crear tarea" frente a doble pulsación durante la carga (`CA-3.1`).

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] Enviar textos visibles localizados como identificador de unidad de negocio incumple la separación de **Idioma y localización** de `IA/CONSTITUTION.md` (los identificadores y valores internos deben estar en inglés canónico, separando representación de negocio y traducción visual en `en`, `es`, `fr`, `it`).
    RESPUESTA: Exigido en `CA-3.1` y `RNF-1` separar los identificadores canónicos internos en inglés (`hours`, `days`, `weeks`, `months`) de su traducción visual en los 4 idiomas.
11. [RESUELTA] El caso límite *"Descripción vacía"* deja explícitamente la decisión sin tomar ("debe confirmarse si puede enviarse vacía o si debe ser obligatoria"), vulnerando *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Confirmada explícitamente la descripción como campo opcional (`0` a `200` caracteres recortados, `CA-1.2` y `CA-2.2`).
