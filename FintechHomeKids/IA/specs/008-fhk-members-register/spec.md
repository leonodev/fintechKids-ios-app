# 008 — Members: Registro de miembros familiares

## 1. Contexto y objetivo
Permitir que el padre o tutor dé de alta a uno o varios miembros (hijos o menores) dentro de su familia —hasta un máximo de 10 miembros por cuenta familiar—, asignándoles un nombre único dentro de la familia y un avatar representativo, revisando la lista temporal antes de enviarla y registrándolos en conjunto.

## 2. Usuarios
- **Padre/Tutor autenticado:** Agrega miembros válidos a una lista temporal, elige su avatar, puede eliminar miembros aún no enviados y confirma el registro de los miembros añadidos.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero agregar a uno o varios hijos con su nombre y avatar antes de confirmar para dar de alta a mi familia de una sola vez.
- **HU-2:** Como padre/tutor, quiero poder quitar a un miembro de la lista temporal si me equivoqué antes de guardarlo definitivamente y evitar perder la lista por pulsar atrás accidentalmente.

## 4. Requisitos funcionales

### RF-1: Validación inicial de sesión y alta temporal de miembro con nombre y avatar
El sistema verifica la integridad familiar al entrar y permite componer cada miembro en un modal con reglas claras de nombre, unicidad y cupo familiar.
- **CA-1.1 (EARS):** Al abrir la pantalla de registro de miembros, si faltan en el dispositivo el correo del padre o el nombre de la familia por sesión incompleta o corrupta, entonces el sistema debe limpiar la sesión local, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).
- **CA-1.2 (EARS):** Mientras la suma de miembros ya registrados en la familia más los miembros de la lista temporal sea inferior a 10, el sistema debe mantener habilitada la acción de añadir miembro; cuando alcance el máximo de 10 miembros familiares, debe deshabilitar la acción de añadir más miembros mostrando un aviso informativo localizado.
- **CA-1.3 (EARS):** Cuando el usuario pulse añadir miembro, el sistema debe abrir un modal con un campo para el nombre del miembro, una galería horizontal de avatares seleccionables (con un avatar preseleccionado por defecto, permitiendo que distintos miembros usen el mismo avatar) y un botón de añadir.
- **CA-1.4 (EARS):** Al evaluar el nombre del miembro en el modal, el sistema debe recortar los espacios iniciales y finales; mientras el nombre recortado tenga menos de 2 caracteres o supere los 30 caracteres (considerando longitud `0` si solo contiene espacios), debe mantener deshabilitado el botón de añadir.
- **CA-1.5 (EARS):** Si el usuario intenta añadir un nombre cuyo valor recortado (sin distinguir mayúsculas ni minúsculas) ya existe en la lista temporal actual o entre los miembros previamente registrados de la familia, entonces el sistema debe impedir añadirlo y mostrar un aviso localizado de nombre duplicado manteniendo abierto el modal para corregirlo.
- **CA-1.6 (EARS):** Cuando el nombre sea válido y único y el usuario pulse añadir en el modal, el sistema debe bloquear pulsaciones repetidas, incorporar el miembro con su nombre recortado a la lista temporal, restablecer el formulario del modal y cerrarlo.

### RF-2: Gestión de la lista previa al envío y protección al retroceder
El padre/tutor puede revisar y depurar la lista antes de enviar el registro sin descartarla por accidente.
- **CA-2.1 (EARS):** El sistema debe mostrar en pantalla cada miembro añadido a la lista temporal con su nombre, su avatar y una acción de borrado.
- **CA-2.2 (EARS):** Cuando el usuario pulse eliminar en un miembro de la lista temporal, el sistema debe mostrar un modal de confirmación antes de retirarlo; al confirmarse, debe remover al miembro de la lista y cerrar el modal.
- **CA-2.3 (EARS):** Cuando la lista temporal contenga al menos un miembro pendiente de registrar y el usuario pulse volver atrás, el sistema debe mostrar un modal de confirmación advirtiendo que se descartarán los miembros no registrados; si la lista temporal está vacía, debe regresar directamente sin pedir confirmación.

### RF-3: Registro definitivo de miembros
El envío definitivo solo está permitido cuando hay al menos un miembro en la lista temporal.
- **CA-3.1 (EARS):** Mientras la lista temporal de miembros añadidos esté vacía, el sistema debe mantener deshabilitado el botón de registrar miembros.
- **CA-3.2 (EARS):** Cuando la lista temporal contenga al menos un miembro y el usuario pulse registrar miembros, el sistema debe mostrar un estado de carga, bloquear el botón de registro y las acciones de añadir o eliminar para impedir envíos duplicados, y enviar el alta de los miembros de la lista.
- **CA-3.3 (EARS):** Cuando el registro finalice con éxito, el sistema debe limpiar la lista temporal y mostrar un modal de éxito que, al confirmarse, regrese a la pantalla anterior.
- **CA-3.4 (EARS):** Si el registro falla (total o parcialmente), entonces el sistema debe mostrar un modal informativo con el mensaje de error localizado y, cuando el usuario confirme dicho modal, descartar la lista temporal y regresar a la pantalla anterior (donde el panel principal refrescará el estado real de los miembros existentes).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos informativos, avisos de cupo o duplicidad, placeholders, modales de confirmación, carga y resultados deben mostrarse en el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Trazabilidad):** Los errores reportables ocurridos durante el registro deben enviarse a analítica respetando la privacidad de los nombres de los menores.

## 6. Casos límite
- **Nombre compuesto únicamente por espacios o fuera de 2–30 caracteres útiles:** Tras recortar espacios extremos, no alcanza la longitud válida y mantiene deshabilitado el botón de añadir en el modal.
- **Nombre repetido o cupo máximo de 10 miembros alcanzado:** No permite añadir duplicados (sin distinguir mayúsculas/minúsculas) y bloquea nuevas altas al llegar a 10 miembros totales en la familia.
- **Sesión local sin correo o nombre de familia al abrir la pantalla:** Se limpia la sesión corrupta y se redirige de inmediato a Inicio de sesión (`001`).
- **Pulsar atrás con miembros en la lista temporal:** Solicita confirmación antes de descartar la lista y salir.
- **Error o fallo parcial al registrar el lote:** Al confirmar el modal de error, se descarta la lista temporal y se regresa a la pantalla anterior, donde el refresco automático muestra únicamente los miembros realmente persistidos.
- **Cancelación al salir con petición en curso:** Si la escena se cierra mientras se envía la petición, la operación cancelada finaliza silenciosamente.

## 7. Fuera de alcance
- Edición de miembros ya registrados previamente en la cuenta familiar.
- Eliminación de miembros ya registrados en la cuenta familiar desde esta pantalla.
- Subida de fotografías personalizadas desde cámara o galería en lugar de avatares predefinidos.

## 8. Criterios de finalización
- Se valida la integridad familiar al entrar, se aceptan nombres únicos recortados de 2 a 30 caracteres (permitiendo repetir avatares) hasta un máximo de 10 miembros totales por familia, y se pide confirmación tanto al borrar un ítem como al pulsar atrás con lista no vacía.
- El botón de registro definitivo solo se habilita cuando hay al menos un miembro añadido y bloquea acciones repetidas durante la carga.
- Al finalizar el envío (con modal de éxito o tras confirmar el modal de error), se limpia la lista temporal y se regresa a la pantalla anterior.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] No se definen reglas de formato ni límites de longitud mínima y máxima para el nombre del miembro en `RF-1`.
   RESPUESTA: Recortar espacios iniciales y finales y exigir entre 2 y 30 caracteres útiles (un nombre compuesto solo por espacios cuenta como vacío y mantiene deshabilitado el botón de añadir).
2. [RESUELTA] No se especifica si se permiten nombres duplicados dentro del mismo lote temporal ni respecto a miembros ya registrados anteriormente en la familia.
   RESPUESTA: Impedir nombres duplicados en la misma familia comparando sin distinguir mayúsculas/minúsculas tanto frente a la lista temporal como frente a miembros ya registrados.
3. [RESUELTA] No se especifica si existe un límite máximo de miembros permitidos por envío o por cuenta familiar, ni si varios miembros pueden compartir el mismo avatar.
   RESPUESTA: Permitir que varios miembros compartan el mismo avatar y fijar un máximo de 10 miembros totales por familia.

### (2) Contradicciones entre requisitos
4. [RESUELTA] `CA-3.4` indica "cerrar/volver según la confirmación del usuario" y el comportamiento actual descrito en `6. Casos límite` cierra la pantalla navegando hacia atrás tras un error de registro, lo que destruye toda la lista temporal preparada por el padre e impide reintentar el envío (`HU-1`), además de diferir del resto de formularios de alta (`002`, `011`, `013`, `016`) que conservan los datos para reintentar.
   RESPUESTA: Mantener y formalizar como regla única el comportamiento de salir hacia atrás (`pop`) al confirmar el modal de error, descartando la lista temporal (`CA-3.4`).
5. [RESUELTA] `CA-1.3` y `CA-1.4` comprueban la existencia del correo del padre y nombre de familia recién al confirmar un miembro en el modal, permitiendo al usuario entrar en la pantalla y rellenar datos de miembros cuando la pantalla entera es inviable sin ese contexto familiar.
   RESPUESTA: Validar al abrir la pantalla (antes de usar el formulario): si faltan correo o nombre de familia por sesión corrupta, limpiar la sesión local, avisar al usuario y redirigir a Inicio de sesión (`001`) —coherente con `004` y `006`—.

### (3) Casos límite no cubiertos
6. [RESUELTA] No se especifica qué ocurre si el padre ha añadido varios miembros a la lista temporal y pulsa volver atrás en la barra de navegación sin haber pulsado registrar (si pierde la lista sin aviso o se solicita confirmación).
   RESPUESTA: Coherente con `002`: si hay al menos un miembro en la lista temporal sin registrar, mostrar un modal de confirmación antes de descartar y salir; si la lista está vacía, regresar directamente.
7. [RESUELTA] No se contempla el fallo parcial al registrar un lote de varios miembros (por ejemplo, si una parte del lote se da de alta y otra falla, qué estado queda al reintentar).
   RESPUESTA: Al cerrarse la pantalla tras confirmar el modal de error (`CA-3.4`), se descarta la lista temporal y el Panel principal (`006` `CA-1.2`) refresca automáticamente los miembros efectivamente persistidos, evitando reintentos duplicados.
8. [RESUELTA] No se especifica protección frente a doble pulsación en el botón de registrar miembros (`CA-3.2`) ni en el botón de añadir del modal (`CA-1.3`).
   RESPUESTA: Bloquear el botón Añadir del modal al pulsarlo y bloquear el botón Registrar miembros junto con las acciones de añadir/eliminar mientras el envío está en curso.

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] Las redacciones indecisas en `CA-3.4` ("cerrar/volver según la confirmación"), en el caso límite de espacios ("considerarse inválido o normalizarse") y en el caso límite de error ("debe evaluarse si conviene...") dejan decisiones funcionales sin cerrar, infringiendo *"La spec manda"* de `IA/CONSTITUTION.md`.
   RESPUESTA: Eliminadas todas las redacciones ambiguas y fijadas reglas únicas verificables en `CA-1.4` y `CA-3.4`.
10. [RESUELTA] En `7. Fuera de alcance` se menciona "servidor", término técnico no permitido en especificaciones funcionales según `IA/SPECIFICATION.md` y `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituido "servidor" por lenguaje funcional ("en la cuenta familiar").
