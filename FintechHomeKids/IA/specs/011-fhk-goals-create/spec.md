# 011 — Goals: Creación de meta familiar

## 1. Contexto y objetivo
Permitir que el padre o tutor cree nuevas metas familiares únicas configurando su nombre, la modalidad de logro (por Tiempo o por KidsCoins con equivalencia en euros) y un valor objetivo entero dentro de rangos seguros para que los hijos puedan asignar allí los frutos de sus tareas aprobadas.

## 2. Usuarios
- **Padre/Tutor autenticado:** Define los parámetros válidos de una nueva meta familiar y confirma su creación.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero crear una meta basada en tiempo acumulado (horas, días, semanas o meses) para fomentar constancia y ahorro temporal en mis hijos.
- **HU-2:** Como padre/tutor, quiero crear una meta basada en KidsCoins viendo su equivalencia aproximada en euros (`€`) para ayudar a mis hijos a visualizar el valor de su ahorro.

## 4. Requisitos funcionales

### RF-1: Validación de sesión y configuración de nombre y tipo de meta
El sistema valida la sesión al entrar y adapta dinámicamente el formulario según la modalidad seleccionada.
- **CA-1.1 (EARS):** Al abrir la pantalla de creación de meta, si el correo del padre no está disponible localmente por sesión incompleta o corrupta, entonces el sistema debe limpiar la sesión local, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).
- **CA-1.2 (EARS):** El sistema debe permitir introducir el nombre de la meta y seleccionar cómo se conseguirá entre dos modalidades: en Tiempo o en KidsCoins.
- **CA-1.3 (EARS):** Cuando el usuario seleccione la opción Tiempo, el sistema debe mostrar las unidades de duración disponibles (horas, días, semanas y meses) y un campo numérico entero exclusivo para el valor objetivo permitido entre `1` y `999`.
- **CA-1.4 (EARS):** Cuando el usuario seleccione la opción KidsCoins, el sistema debe mostrar el campo numérico entero exclusivo para la cantidad de KidsCoins objetivo permitida entre `1` y `99.999` junto con un texto en vivo que muestre su equivalencia aproximada en euros (`€`) a razón fija de `1 KidsCoin = 0,50 €`, formateada siempre con 2 decimales y separadores numéricos acordes al idioma activo (`en`, `es`, `fr`, `it`).
- **CA-1.5 (EARS):** Cuando el usuario cambie la selección entre Tiempo y KidsCoins, el sistema debe limpiar el valor numérico escrito y restablecer cualquier unidad de duración seleccionada previamente.

### RF-2: Validación preventiva del formulario y unicidad del nombre
El botón de acción principal sigue el patrón uniforme de la aplicación permaneciendo deshabilitado hasta que los campos requeridos sean válidos.
- **CA-2.1 (EARS):** Al evaluar el nombre de la meta, el sistema debe recortar los espacios iniciales y finales; mientras el nombre recortado tenga menos de 2 caracteres o supere los 50 caracteres (considerando longitud `0` si solo contiene espacios), no se haya seleccionado modalidad, falte la unidad de duración en modalidad Tiempo o el valor objetivo no sea un entero dentro del rango permitido (`1–999` en Tiempo o `1–99.999` en KidsCoins), el sistema debe mantener deshabilitado el botón de crear meta.
- **CA-2.2 (EARS):** Si al pulsar crear meta el nombre recortado (sin distinguir mayúsculas ni minúsculas) ya coincide con otra meta existente en la cuenta familiar, entonces el sistema debe impedir el alta y mostrar un aviso toast localizado de nombre duplicado manteniendo los datos en el formulario para corregirlos.

### RF-3: Creación de meta y confirmación
- **CA-3.1 (EARS):** Cuando el formulario sea válido y el nombre sea único, al pulsar crear meta el sistema debe mostrar un estado de carga, bloquear el botón contra pulsaciones repetidas y registrar la meta asociando el correo del padre, el nombre recortado con capitalización uniforme (primera letra en mayúscula tanto en Tiempo como en KidsCoins), la unidad de medida y el valor objetivo entero.
- **CA-3.2 (EARS):** Cuando la creación finalice con éxito, el sistema debe mostrar un modal de confirmación positiva que, al pulsarse continuar, regrese al listado anterior (`010`, donde se actualizará automáticamente el catálogo).
- **CA-3.3 (EARS):** Si la creación falla por error remoto o de conectividad, entonces el sistema debe mostrar un modal de error con el mensaje específico localizado del fallo ocurrido (o el mensaje general localizado de creación fallida como respaldo), permitiendo cerrarlo y conservando los datos introducidos en el formulario para reintentar.
- **CA-3.4 (EARS):** Si durante el envío la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a Inicio de sesión (`001`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos, opciones de modalidad/duración, equivalencia en euros con formato numérico regional, avisos toast y modales deben mostrarse en el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Integridad de entrada):** Los campos de valor numérico solo deben aceptar dígitos enteros positivos acotados a su rango máximo según modalidad (`999` en Tiempo y `99.999` en KidsCoins).
- **RNF-3 (Trazabilidad):** Los errores reportables ocurridos durante la creación deben enviarse a analítica.

## 6. Casos límite
- **Nombre vacío, solo espacios o fuera de 2–50 caracteres:** El botón de crear meta permanece deshabilitado.
- **Nombre de meta duplicado en la familia:** Se notifica mediante aviso toast localizado sin perder los datos del formulario.
- **Cambio de modalidad tras escribir un valor:** Se limpian el valor numérico escrito y la unidad de duración previa para evitar arrastrar cifras incompatibles.
- **Intento de pegar números superiores al máximo o no enteros:** Se rechazan o acotan para impedir valores fuera de `1–999` (Tiempo) o `1–99.999` (KidsCoins).
- **Sesión sin correo del padre o sesión expirada irrecuperable:** Limpia la sesión local y redirige a Inicio de sesión (`001`).
- **Cancelación al salir de pantalla:** Si el usuario abandona la pantalla durante el envío, la operación cancelada finaliza silenciosamente.

## 7. Fuera de alcance
- Asignación inicial directa de la meta a un hijo específico durante la creación.
- Edición de metas ya creadas desde este formulario.
- Configuración personalizada por familia de la divisa o tasa de conversión (`1 KidsCoin = 0,50 €`).

## 8. Criterios de finalización
- El botón de crear meta permanece deshabilitado hasta contar con nombre válido (2–50 caracteres recortados), modalidad, unidad (en Tiempo) y valor entero en rango (`1–999` en Tiempo; `1–99.999` en KidsCoins con equivalencia en `€` a 2 decimales localizada), limpiando el valor al cambiar de modalidad.
- El nombre se guarda con capitalización uniforme (primera letra en mayúscula) impidiendo duplicados en la familia mediante aviso toast, y el envío bloquea dobles pulsaciones.
- Tras crear la meta con éxito se muestra el modal de confirmación y se regresa al listado actualizado; ante un error se muestra el mensaje localizado en modal conservando el formulario para reintentar.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `CA-1.3` y `HU-2` mencionan mostrar una "equivalencia aproximada (mitad del valor numérico introducido con decimales)" en "dinero real", pero no especifican qué divisa o símbolo monetario debe mostrarse, cuántos decimales ni el separador decimal según el idioma activo.
   RESPUESTA: Usar euros (`€`) con tasa fija `1 KidsCoin = 0,50 €`, mostrando siempre 2 decimales y separadores numéricos acordes al idioma activo (`en`, `es`, `fr`, `it`).
2. [RESUELTA] `CA-3.3` indica mostrar un modal de error cuando falla la creación, sin especificar si debe presentar el mensaje específico localizado del error ocurrido o un mensaje genérico único.
   RESPUESTA: Mostrar en el modal de error el mensaje localizado del error ocurrido (con respaldo al mensaje general localizado de creación fallida) conservando el formulario para reintentar.
3. [RESUELTA] No se define el formato de capitalización en que debe guardarse el nombre de la meta (actualmente las metas por Tiempo se transforman a mayúsculas y las de KidsCoins solo capitalizan la primera letra), ni los límites máximos de caracteres del nombre o del valor objetivo.
   RESPUESTA: Recortar espacios extremos, exigir entre 2 y 50 caracteres útiles y guardar siempre con capitalización uniforme (primera letra en mayúscula tanto en Tiempo como en KidsCoins).

### (2) Contradicciones entre requisitos
4. [RESUELTA] `RF-2` (`CA-2.1`–`CA-2.3`) y `8. Criterios de finalización` enumeran las validaciones previas omitiendo validar el nombre de la meta (permitiendo enviarlo vacío o solo con espacios), lo cual contradice el caso límite *"Nombre de meta vacío"* y `CA-3.1`.
   RESPUESTA: Incorporada en `CA-2.1` la validación obligatoria del nombre recortado (2 a 50 caracteres útiles; solo espacios equivale a vacío).
5. [RESUELTA] `RF-2` permite pulsar el botón de crear con datos incompletos mostrando avisos `toast`, lo que contradice el patrón de experiencia definido en los demás formularios de creación de la aplicación (`002`, `008`, `013` y `016`), donde el botón de acción principal permanece deshabilitado hasta que el formulario es válido.
   RESPUESTA: Unificado con `002`, `008`, `013` y `016`: mantener deshabilitado el botón "Crear meta" hasta que nombre válido, modalidad, unidad (si es Tiempo) y valor entero en rango estén completos (usando aviso toast para duplicidad de nombre).
6. [RESUELTA] `CA-3.1` exige registrar la meta con el correo del padre, pero ningún requisito define qué ocurre si el correo del padre no está disponible localmente al confirmar (a diferencia de `008` `CA-1.4`).
   RESPUESTA: Coherente con `008`: validar al abrir la pantalla que exista el correo del padre; si falta por sesión corrupta (o si la sesión expira sin renovación posible), limpiar la sesión local, avisar al usuario y redirigir a Inicio de sesión (`001`).

### (3) Casos límite no cubiertos
7. [RESUELTA] No se especifica si se permiten metas con nombres duplicados dentro de la misma cuenta familiar.
   RESPUESTA: Impedir nombres de meta duplicados en la misma cuenta familiar (comparando sin distinguir mayúsculas/minúsculas sobre el nombre recortado) mostrando aviso toast localizado.
8. [RESUELTA] No se especifica el límite superior numérico del campo de valor objetivo (prevención de desbordamiento entero o equivalencias monetarias desproporcionadas al pegar números muy largos).
   RESPUESTA: Limitar Tiempo a enteros de `1` a `999` y KidsCoins a enteros de `1` a `99.999`.
9. [RESUELTA] No se especifica protección frente a doble pulsación en el botón de crear meta antes de activarse el estado de carga.
   RESPUESTA: Bloquear el botón "Crear meta" frente a doble pulsación mientras dura el envío.

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] El caso límite *"Cambio de modalidad tras escribir un valor"* deja la regla sin decidir ("debe verificarse si el valor escrito se conserva o se limpia coherentemente"), y el caso límite *"Nombre de meta vacío"* carece de su `CA` correspondiente en `RF-2`, infringiendo ambos *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Reglas únicas cerradas en `CA-1.5` (limpiar valor y unidad de duración al cambiar entre Tiempo y KidsCoins) y `CA-2.1` (nombre obligatorio de 2 a 50 caracteres).
