# 010 — Goals: Listado de metas familiares

## 1. Contexto y objetivo
Permitir que el padre o tutor consulte el catálogo de metas familiares que ha creado (tanto basadas en tiempo como en KidsCoins), ordenadas de la más reciente a la más antigua, visualice claramente el objetivo y unidad localizada de cada una y pueda acceder al flujo de creación de nuevas metas.

## 2. Usuarios
- **Padre/Tutor autenticado:** Revisa las metas configuradas para la familia, fuerza o recibe su actualización automática tras nuevas altas y accede a crear nuevas metas.

## 3. Historias de usuario
- **HU-1:** Como padre/tutor, quiero ver todas las metas que he definido para mi familia junto con su requisito localizado en tiempo o KidsCoins para mantener organizado el catálogo de objetivos.
- **HU-2:** Como padre/tutor, quiero acceder fácilmente mediante un único botón `+` a crear una nueva meta tanto cuando la lista está vacía como cuando ya tengo metas creadas.

## 4. Requisitos funcionales

### RF-1: Carga del catálogo de metas, actualización y manejo de errores
Al abrir la pantalla o regresar tras crear una meta, el sistema obtiene las metas familiares y gestiona errores sin confundirlos con estados vacíos.
- **CA-1.1 (EARS):** Cuando el usuario entre al listado de metas, el sistema debe mostrar un estado de carga y consultar las metas de la cuenta familiar reutilizando datos locales vigentes cuando corresponda.
- **CA-1.2 (EARS):** Cuando el usuario regrese al listado después de haber creado una meta en `011`, el sistema debe actualizar automáticamente las metas desde el servicio remoto para reflejar la nueva meta de inmediato.
- **CA-1.3 (EARS):** Cuando el usuario realice el gesto de deslizar hacia abajo (`pull-to-refresh`), tanto en estado vacío como con metas cargadas, el sistema debe forzar la recarga desde el servicio remoto.
- **CA-1.4 (EARS):** Si falla la carga inicial sin metas previas visibles, entonces el sistema debe mostrar una vista de error localizada con botón para reintentar (nunca el estado vacío ni una lista en blanco); si falla una recarga (`pull-to-refresh`) habiendo metas ya cargadas en pantalla, entonces debe conservar visibles dichas metas y mostrar un aviso toast de error localizado.
- **CA-1.5 (EARS):** Si durante la consulta la sesión ha expirado definitivamente y no puede renovarse, entonces el sistema debe limpiar las credenciales locales, mostrar un aviso localizado y redirigir a la pantalla de inicio de sesión (`001`).

### RF-2: Estado vacío y listado ordenado de metas informativas
La interfaz se adapta según existan metas creadas o no, presentando tarjetas legibles y localizadas.
- **CA-2.1 (EARS):** Cuando la consulta finalice con éxito y la familia no tenga metas creadas, el sistema debe mostrar el estado vacío con un mensaje orientativo invitando a crear la primera meta y el único botón `+` centrado bajo dicho mensaje.
- **CA-2.2 (EARS):** Cuando existan metas creadas, el sistema debe mostrarlas ordenadas de más reciente a más antigua mediante tarjetas puramente informativas (sin acción al tocarlas), presentando para cada una: su nombre en mayúsculas (limitado a un máximo de 2 líneas con truncado limpio sin solapar la ilustración animada), el valor numérico objetivo con formato legible, la unidad de medida localizada con concordancia singular/plural (`1` frente a valores mayores que `1`), la descripción informativa según sea por tiempo o por KidsCoins y su animación correspondiente.

### RF-3: Acceso único a creación de metas
- **CA-3.1 (EARS):** El sistema debe presentar siempre un único botón `+` de creación en pantalla (centrado bajo el mensaje orientativo cuando la lista está vacía y flotante en la esquina inferior cuando existen metas) y, al pulsarlo, navegar a la pantalla de creación de metas (`011`).

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Títulos, mensajes vacíos, unidades de medida (con concordancia singular y plural), estados de carga/error y textos descriptivos de cada tipo de meta deben mostrarse en el idioma activo (inglés base, español, francés o italiano).
- **RNF-2 (Trazabilidad):** Los errores reportables durante la consulta de metas deben registrarse en analítica sin mostrar información técnica al usuario.

## 6. Casos límite
- **Cancelación al salir de pantalla:** Si el usuario vuelve atrás durante la carga inicial, la operación cancelada finaliza silenciosamente.
- **Fallo en carga inicial frente a fallo en `pull-to-refresh`:** En carga inicial muestra vista dedicada de error con botón Reintentar; en `pull-to-refresh` conserva las metas ya mostradas y notifica mediante aviso toast.
- **Regreso tras crear una nueva meta (`011`):** El listado se refresca automáticamente mostrando la nueva meta en primer lugar sin exigir `pull-to-refresh` manual.
- **Nombres largos o valor objetivo igual a `1`:** Los nombres extensos en mayúsculas se truncan limpiamente a un máximo de 2 líneas sin invadir la animación, y las unidades se muestran en singular cuando el valor es `1`.
- **Sesión caducada e irrecuperable:** Limpia credenciales locales y redirige a Inicio de sesión (`001`).

## 7. Fuera de alcance
- Edición o eliminación de metas existentes desde el listado.
- Asignación manual directa de una meta a un miembro específico desde esta pantalla.

## 8. Criterios de finalización
- Con metas existentes, se muestran ordenadas de más reciente a más antigua como tarjetas informativas con nombre truncado limpiamente (máx. 2 líneas), valor formateado, unidad localizada en singular/plural, tipo visual y un único botón `+` flotante.
- Sin metas existentes (tras carga exitosa), se muestra la vista vacía con el único botón `+` centrado bajo el mensaje orientativo.
- Al volver tras crear una meta en `011` o al usar `pull-to-refresh` se actualiza el catálogo, y los errores muestran vista de reintento (en carga inicial) o toast no destructivo (en `pull-to-refresh`).

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] `RF-1` carece de un criterio `CA` para fallos de carga y el caso límite *"Error al consultar las metas"* solo menciona "una experiencia de error clara", sin especificar si debe ser una vista de error con botón de reintentar o un modal informativo, ni qué ocurre cuando falla un `pull-to-refresh` habiendo ya metas en pantalla.
   RESPUESTA: Si falla la carga inicial sin metas previas, mostrar vista de error localizada con botón Reintentar; si falla un `pull-to-refresh` con metas ya visibles, conservar la lista y mostrar aviso toast localizado; y si la sesión expiró sin renovación posible, limpiar credenciales y redirigir a `001`.
2. [RESUELTA] `CA-2.2` no define el criterio de ordenación del listado de metas (por fecha de creación, alfabético o por tipo de meta).
   RESPUESTA: Ordenar las metas de más reciente a más antigua.
3. [RESUELTA] No se especifica si tocar una tarjeta de meta debe realizar alguna acción o si las tarjetas deben comportarse como elementos no interactivos (actualmente tienen un gesto de toque que solo registra una traza interna).
   RESPUESTA: Dejar las tarjetas de metas como puramente informativas (sin acción al tocarlas).

### (2) Contradicciones entre requisitos
4. [RESUELTA] El caso límite *"Error al consultar las metas"* prohíbe quedar en un estado vacío ambiguo ante un fallo, lo que contradice el comportamiento actual donde el estado de error renderiza el listado estándar vacío sin mostrar el mensaje de error preparado.
   RESPUESTA: Resuelto en `CA-1.4`: los fallos de carga inicial renderizan la vista dedicada de error con botón Reintentar, nunca el estado vacío ni una lista en blanco.
5. [RESUELTA] `CA-1.1` permite devolver datos almacenados previamente mientras que el caso límite *"Regreso tras crear una nueva meta"* exige reflejar la información actualizada de inmediato al volver desde `011`, sin que ni `010` ni `011` especifiquen forzar la actualización tras el alta.
   RESPUESTA: Al regresar tras crear una meta en `011`, actualizar automáticamente el listado desde el servicio remoto para mostrar la nueva meta al instante (`CA-1.2`).
6. [RESUELTA] En `CA-2.1` se habla de "el botón de creación destacado" en estado vacío, mientras que `CA-3.1` habla únicamente del "botón flotante `+`", sin aclarar si en estado vacío existen dos botones de creación simultáneos o uno solo.
   RESPUESTA: Siempre existe un único botón `+` en pantalla: centrado bajo el mensaje orientativo cuando está vacío y flotante en la esquina inferior cuando hay metas (`CA-2.1` y `CA-3.1`).

### (3) Casos límite no cubiertos
7. [RESUELTA] No se especifica el tratamiento visual en `CA-2.2` para nombres de meta muy largos al convertirse a mayúsculas ni para valores numéricos elevados.
   RESPUESTA: Formatear números grandes de forma legible y mostrar el nombre en mayúsculas en hasta 2 líneas con truncado limpio sin solapar la animación.
8. [RESUELTA] No se especifica la concordancia singular/plural localizada de la unidad de medida en `CA-2.2` cuando el valor objetivo es `1` en cualquiera de los cuatro idiomas soportados.
   RESPUESTA: Localizar la unidad de medida en los 4 idiomas con concordancia singular/plural (valor `1` frente a valores mayores que `1`).

### (4) Conflictos con `IA/CONSTITUTION.md`
9. [RESUELTA] En `CA-1.1` y `6. Casos límite` se mencionan detalles técnicos ("caché", "servidor"), contraviniendo la regla de cero detalles técnicos de `IA/SPECIFICATION.md` respaldada por `IA/CONSTITUTION.md`.
   RESPUESTA: Sustituidos "caché" y "servidor" por lenguaje funcional ("datos locales vigentes", "servicio remoto").
