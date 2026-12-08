# 013 — Rewards: Creación de recompensa familiar

## 1. Contexto y objetivo
Permitir que el padre o tutor defina una nueva recompensa familiar única indicando su nombre, la cantidad y unidad de tiempo requerida para canjearla (con equivalencia estandarizada en horas) y la cantidad equivalente en KidsCoins, de modo que los hijos puedan canjearla por cualquiera de las dos vías cuando dispongan de saldo suficiente.

## 2. Usuarios
- **Padre/Tutor autenticado:** Introduce los datos válidos de la recompensa y confirma su alta en el catálogo familiar.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero crear una recompensa personalizada estableciendo simultáneamente ambos costos equivalentes —en tiempo y en KidsCoins— para motivar a mis hijos a completar sus tareas y canjear premios por cualquiera de las dos vías.

## 4. Requisitos funcionales

### RF-1: Validación de sesión y captura de datos de la recompensa
- **CA-1.1 (EARS):** Al abrir la pantalla de creación de recompensa, si el correo del padre no está disponible localmente por sesión incompleta o corrupta, entonces el sistema debe limpiar la sesión local, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).
- **CA-1.2 (EARS):** El sistema debe mostrar instrucciones iniciales, un campo para el nombre de la recompensa, un campo numérico entero exclusivo para la cantidad de tiempo requerida (`1` a `999`) acompañado de un selector de unidad de duración (`horas`, `días`, `semanas` o `meses`) y un campo numérico entero exclusivo para la cantidad de KidsCoins requerida (`1` a `99.999`).
- **CA-1.3 (EARS):** El sistema debe filtrar la entrada de los campos de tiempo y KidsCoins (incluyendo pegado desde el portapapeles) para admitir únicamente dígitos enteros positivos sin signos, letras ni decimales.

### RF-2: Validación del formulario y unicidad del nombre
- **CA-2.1 (EARS):** Al evaluar el nombre de la recompensa, el sistema debe recortar los espacios iniciales y finales; mientras el nombre recortado tenga menos de 2 caracteres o más de 50 caracteres (considerando longitud `0` si solo contiene espacios), no se haya seleccionado unidad de duración, el tiempo requerido no sea un entero entre `1` y `999` o los KidsCoins requeridos no sean un entero entre `1` y `99.999`, el sistema debe mantener deshabilitado el botón de crear recompensa.
- **CA-2.2 (EARS):** Cuando el nombre recortado tenga entre 2 y 50 caracteres, exista una unidad de duración seleccionada y tanto el tiempo (`1–999`) como los KidsCoins (`1–99.999`) sean enteros válidos, el sistema debe habilitar el botón de crear recompensa.
- **CA-2.3 (EARS):** Si al pulsar crear recompensa el nombre recortado (sin distinguir mayúsculas ni minúsculas) ya coincide con otra recompensa existente en la cuenta familiar, entonces el sistema debe impedir el alta y mostrar un aviso toast localizado de nombre duplicado conservando los datos del formulario.

### RF-3: Envío, formato canónico de unidad y retroalimentación
- **CA-3.1 (EARS):** Cuando el formulario sea válido y el nombre sea único, al pulsar crear recompensa el sistema debe mostrar un estado de carga, bloquear el botón contra pulsaciones repetidas y registrar la recompensa asociando el correo del padre, el nombre recortado con la primera letra en mayúscula, el valor de KidsCoins y el tiempo requerido expresado con un identificador canónico de unidad independiente del idioma activo (`hours`, `days`, `weeks`, `months`), cuya equivalencia estándar a horas es `1 hora = 1 h`, `1 día = 24 h`, `1 semana = 168 h` (`7 días`) y `1 mes = 720 h` (`30 días`).
- **CA-3.2 (EARS):** Cuando la creación finalice con éxito, el sistema debe mostrar un modal de éxito que, al confirmar continuar, cierre el modal y regrese al listado anterior (`012`, donde se actualizará automáticamente el catálogo).
- **CA-3.3 (EARS):** Si la creación falla por error remoto o de conectividad, entonces el sistema debe mostrar un modal de error con el mensaje específico localizado del fallo ocurrido (o el mensaje general localizado de creación fallida como respaldo) y botón continuar para cerrarlo permaneciendo en el formulario sin perder los datos.
- **CA-3.4 (EARS):** Si durante el envío la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos visibles (instrucciones, marcadores de posición, opciones de duración, carga, avisos toast y modales) deben observar el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Integridad y usabilidad de entrada):** Los campos de tiempo y KidsCoins deben presentar teclado numérico y rechazar caracteres no numéricos al teclear o pegar.
- **RNF-3 (Trazabilidad):** Los errores reportables ocurridos al crear la recompensa deben enviarse a analítica.

## 6. Casos límite
- **Valores cero, fuera de rango o pegado de texto no numérico:** Se filtran caracteres no numéricos y el botón permanece deshabilitado para `0` o valores fuera de `1–999` (Tiempo) y `1–99.999` (KidsCoins).
- **Nombre vacío, solo espacios o fuera de 2–50 caracteres:** El botón de crear recompensa permanece deshabilitado.
- **Nombre de recompensa duplicado en la familia:** Se impide el registro y se muestra aviso toast localizado conservando los campos.
- **Sesión sin correo del padre o sesión expirada irrecuperable:** Se limpia la sesión local y se redirige a Inicio de sesión (`001`).
- **Cancelación al salir de pantalla:** Si el usuario abandona la pantalla durante el guardado, la operación cancelada finaliza silenciosamente.

## 7. Fuera de alcance
- Creación de recompensas definidas por un único costo (toda recompensa exige informar tanto Tiempo como KidsCoins).
- Edición o eliminación de recompensas existentes.
- Carga de imágenes o iconos personalizados para la recompensa.

## 8. Criterios de finalización
- El botón de creación permanece deshabilitado hasta completar nombre válido (2–50 caracteres recortados), unidad de duración, entero de tiempo (`1–999`) y entero de KidsCoins (`1–99.999`), filtrando pegados no numéricos y bloqueando dobles pulsaciones.
- La unidad se registra en formato canónico independiente del idioma (con equivalencia `1 d = 24 h`, `1 sem = 168 h`, `1 mes = 720 h`) y se impiden nombres duplicados en la familia.
- Al confirmar una creación válida se muestra modal de éxito y se regresa al listado actualizado; ante fallo se muestra modal con el mensaje localizado sin perder los datos del formulario.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-2.1` y `CA-2.2` solo exigen que los campos de tiempo y KidsCoins "tengan contenido", sin definir en los requisitos funcionales si ambos valores deben ser enteros estrictamente mayores que cero ni su límite máximo permitido.
   RESPUESTA: Coherente con `011`: exigir enteros positivos limitando Tiempo a `1–999` y KidsCoins a `1–99.999`, manteniendo deshabilitado el botón mientras no se cumpla.
2. [RESUELTA] `CA-3.3` indica mostrar un modal de error si falla la creación, sin especificar si el mensaje debe ser el detalle específico localizado del fallo o un mensaje genérico único.
   RESPUESTA: Mostrar en el modal de error el mensaje localizado del error ocurrido (con respaldo al mensaje general localizado de creación fallida) conservando el formulario.
3. [RESUELTA] No se definen límites de caracteres para el nombre de la recompensa ni si se permiten recompensas con nombres duplicados dentro de la misma familia.
   RESPUESTA: Recortar espacios extremos, exigir entre 2 y 50 caracteres útiles, guardar con la primera letra en mayúscula e impedir nombres duplicados en la familia (sin distinguir mayúsculas/minúsculas) mediante aviso toast localizado.
4. [RESUELTA] No se especifica el formato canónico en que se registra la unidad de duración seleccionada independientemente del idioma activo de la interfaz.
   RESPUESTA: Guardar la unidad en formato canónico independiente del idioma (`hours`, `days`, `weeks`, `months`).

### (2) Contradicciones entre requisitos
5. [RESUELTA] `HU-1` expresa que el padre quiere establecer "cuánto tiempo **o** cuántas KidsCoins cuesta", mientras que `CA-2.1` y `7. Fuera de alcance` obligan a informar **ambos** valores simultáneamente para poder crear cualquier recompensa.
   RESPUESTA: Aclarado en `HU-1` que toda recompensa define simultáneamente ambos costos equivalentes (en Tiempo y en KidsCoins) para que pueda canjearse por cualquiera de las dos vías.
6. [RESUELTA] `CA-1.1` permite crear recompensas con unidad en `horas`, `días`, `semanas` o `meses`, pero la spec `014` (`CA-3.1`) filtra las recompensas canjeables comparando su requisito "en horas", sin que ninguna spec defina la tabla de equivalencia exacta de días, semanas y meses a horas.
   RESPUESTA: Formalizada la tabla de equivalencia estándar a horas: `1 hora = 1 h`, `1 día = 24 h`, `1 semana = 168 h` (`7 días`) y `1 mes = 720 h` (`30 días`).

### (3) Casos límite no cubiertos
7. [RESUELTA] `RNF-2` solo exige presentar teclado numérico, pero `RF-2` no contempla el bloqueo o filtrado cuando el usuario pega desde el portapapeles letras, símbolos, signos negativos o decimales en los campos de tiempo y KidsCoins.
   RESPUESTA: Filtrar cualquier carácter no numérico incluso al pegar desde el portapapeles (`CA-1.3`).
8. [RESUELTA] No se contempla el caso en que el nombre de la recompensa contenga únicamente espacios en blanco, lo cual cumpliría literalmente `CA-2.2` ("tengan contenido") y habilitaría el botón de creación.
   RESPUESTA: Recortar espacios extremos antes de validar; solo espacios equivale a longitud `0` y mantiene el botón deshabilitado (`CA-2.1`).
9. [RESUELTA] No se especifica protección frente a doble pulsación rápida sobre el botón de crear recompensa.
   RESPUESTA: Bloquear el botón "Crear recompensa" frente a doble pulsación mientras dura la carga (`CA-3.1`).

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] El caso límite *"Valores cero o no numéricos"* reconoce explícitamente una regla sin definir ("Debe definirse si se exigen enteros estrictamente mayores a cero"), y *"Correo del padre no disponible"* deja abierto el momento ("antes o durante el envío"), vulnerando ambos el principio *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Cerradas ambas reglas: enteros obligatorios `1–999` / `1–99.999` (`CA-2.1`) y validación del correo del padre al abrir la pantalla (limpiando sesión y redirigiendo a `001` si falta o si la sesión expira sin renovación, `CA-1.1` y `CA-3.4`).
