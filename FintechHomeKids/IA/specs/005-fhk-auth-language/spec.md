# 005 — Auth: Selección inicial de idioma

## 1. Contexto y objetivo
Permitir que el usuario seleccione por primera vez el idioma en el que desea utilizar FintechHomeKids de entre los idiomas soportados habilitados por configuración remota (con respaldo completo garantizado), previsualizando el idioma elegido al tocar su bandera antes de confirmarlo para avanzar al inicio de sesión.

## 2. Usuarios
- **Usuario nuevo o sin idioma configurado:** Visualiza las opciones de idioma disponibles mediante banderas representativas, toca explícitamente una opción viendo la interfaz traducirse en vivo y confirma para continuar al inicio de sesión.

## 3. Historias de usuario
- **HU-1:** Como usuario que abre la aplicación por primera vez, quiero elegir mi idioma preferido de forma visual e intuitiva viendo cómo cambian los textos antes de confirmar para usar toda la aplicación en el idioma que entiendo.

## 4. Requisitos funcionales

### RF-1: Carga, filtrado y respaldo de idiomas habilitados
El sistema muestra únicamente idiomas válidos soportados por la aplicación y nunca deja la pantalla sin opciones seleccionables.
- **CA-1.1 (EARS):** Al abrir la pantalla, el sistema debe cargar la lista de idiomas habilitados filtrando exclusivamente aquellos que pertenezcan a los cuatro idiomas soportados (`en`, `es`, `fr`, `it`), ignorar cualquier código desconocido y registrar la visualización de la pantalla en analítica.
- **CA-1.2 (EARS):** Si tras dicho filtrado la lista de idiomas habilitados queda vacía, entonces el sistema debe registrar la incidencia de configuración en analítica y mostrar como respaldo los cuatro idiomas soportados (`en`, `es`, `fr`, `it`).

### RF-2: Selección explícita, vista previa en vivo y confirmación secuencial
El usuario debe tocar explícitamente una bandera (incluso si solo hay un idioma habilitado) antes de poder avanzar.
- **CA-2.1 (EARS):** Al abrir la pantalla y mientras el usuario no haya tocado ninguna bandera de idioma (incluso cuando solo exista un único idioma habilitado), el sistema debe mostrar los textos visibles y etiquetas de accesibilidad en inglés (`en`) y mantener deshabilitado el botón de continuar.
- **CA-2.2 (EARS):** Cuando el usuario toque una bandera de idioma, el sistema debe resaltarla visualmente, actualizar en vivo los textos visibles y etiquetas de accesibilidad de la pantalla al idioma seleccionado (como vista previa sin guardarlo aún como definitivo) y habilitar el botón de continuar.
- **CA-2.3 (EARS):** Cuando el usuario pulse continuar, el sistema debe deshabilitar el botón para impedir pulsaciones repetidas, completar secuencialmente el guardado definitivo del idioma seleccionado y su registro en analítica y, una vez aplicado, navegar a la pantalla de inicio de sesión (`001`).
- **CA-2.4 (EARS):** Si falla el guardado permanente del idioma seleccionado al pulsar continuar, entonces el sistema debe mantener activo el idioma elegido durante la sesión actual, registrar el error en analítica y navegar igualmente a la pantalla de inicio de sesión (`001`) sin bloquear al usuario.

### RF-3: Información contextual de versión y entorno
- **CA-3.1 (EARS):** El sistema debe mostrar en pantalla la versión actual de la aplicación en todos los entornos.
- **CA-3.2 (EARS):** Donde la aplicación se ejecute en los entornos de Desarrollo o QA, el sistema debe mostrar el indicador visual de entorno; donde se ejecute en Producción, el sistema debe ocultar dicho indicador.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos visibles y etiquetas de accesibilidad (sin textos fijos en un único idioma) deben estar localizados en inglés (base), español, francés e italiano, iniciando en inglés (`en`) y reaccionando en vivo al idioma tocado.
- **RNF-2 (Accesibilidad):** Cada bandera de idioma debe incluir etiqueta y pista de accesibilidad localizadas descriptivas en formato botón, y los elementos decorativos (animación) deben ocultarse al lector de pantalla.
- **RNF-3 (Trazabilidad):** Debe registrarse en analítica la apertura de la pantalla, cualquier incidencia de configuración o guardado y la confirmación final del idioma elegido.

## 6. Casos límite
- **Configuración remota vacía o solo con códigos desconocidos:** Se ignoran los códigos no soportados y se muestran como respaldo las cuatro banderas oficiales (`en`, `es`, `fr`, `it`), evitando cualquier bloqueo de interfaz.
- **Un único idioma habilitado:** Se muestra únicamente esa bandera sin selección inicial, exigiendo que el usuario la toque explícitamente para habilitar el botón de continuar.
- **Cambio de selección antes de confirmar:** El usuario puede alternar entre distintas banderas tantas veces como quiera viendo la traducción en vivo; solo se guarda definitivamente y se envía a analítica la última selección al pulsar continuar (si la aplicación se cierra antes de confirmar, en el próximo arranque volverá a mostrarse esta pantalla en `en`).
- **Error al guardar permanentemente el idioma:** Se mantiene activo el idioma seleccionado durante la sesión actual, se registra el error en analítica y se avanza a inicio de sesión sin bloquear el flujo.
- **Doble pulsación en continuar:** El botón se bloquea inmediatamente al pulsarse hasta completar el cambio de idioma y la navegación secuencial hacia inicio de sesión.

## 7. Fuera de alcance
- Cambio de idioma posterior desde dentro de la sesión autenticada (cubierto en la spec `007` de Perfil).
- Selección de moneda o región independiente del idioma.

## 8. Criterios de finalización
- Se muestran únicamente banderas dentro de (`en`, `es`, `fr`, `it`), cayendo al respaldo de los 4 idiomas si la lista filtrada está vacía.
- La pantalla inicia en inglés (`en`) sin selección previa (aunque haya un solo idioma) con el botón de continuar deshabilitado, traduce en vivo textos y accesibilidad al tocar una bandera, y solo en Desarrollo/QA muestra el indicador de entorno.
- Al confirmar, el botón se bloquea y el idioma queda aplicado antes de abrir la pantalla de inicio de sesión (`001`).

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] No está especificado en qué idioma se muestran los textos propios de esta pantalla (título, botón de continuar y etiquetas de accesibilidad de `RNF-2`) antes de que el usuario haya confirmado por primera vez un idioma, ni si se traducen en vivo al tocar una bandera antes de pulsar continuar.
   RESPUESTA: Iniciar la pantalla en inglés base (`en`) —coherente con `004`— y traducir en vivo el título, botón Continuar y etiquetas de accesibilidad (sin textos fijos) al idioma de la bandera tocada, guardándolo definitivamente al pulsar Continuar.
2. [RESUELTA] `CA-3.1` exige mostrar "el indicador de entorno correspondiente", sin especificar si dicho indicador debe ocultarse en el entorno de Producción o mostrarse en todos los entornos.
   RESPUESTA: Mostrar el indicador de entorno solo en Desarrollo y QA (ocultándolo en Producción), y mantener visible el número de versión en todos los entornos.
3. [RESUELTA] El caso límite *"Error al aplicar el cambio de idioma"* indica registrar el error sin colgar la aplicación, pero no define si ante ese fallo se impide navegar a inicio de sesión mostrando un aviso o si se continúa con un idioma de respaldo.
   RESPUESTA: Si falla el guardado permanente, mantener activo el idioma elegido durante la sesión actual, registrar la incidencia en analítica y navegar a Inicio de sesión (`001`) sin bloquear al usuario.

### (2) Contradicciones entre requisitos
4. [RESUELTA] `CA-1.2` exige "mantener la pantalla operativa sin bloquear la interfaz" cuando la lista de idiomas obtenida está vacía, pero `CA-2.1` exige mantener deshabilitado el botón de continuar mientras no se toque una opción de idioma; si no hay opciones para tocar, el usuario queda bloqueado permanentemente en esta pantalla (tal como admite contradictoriamente `6. Casos límite`).
   RESPUESTA: Si tras filtrar códigos desconocidos la lista queda vacía, mostrar como respaldo los 4 idiomas soportados (`en`, `es`, `fr`, `it`) registrando el aviso en analítica, de modo que siempre existan opciones seleccionables.

### (3) Casos límite no cubiertos
5. [RESUELTA] En `CA-2.3` no se especifica el orden secuencial obligatorio entre persistir el idioma y navegar al inicio de sesión, pudiendo producirse una condición de carrera donde la pantalla de inicio de sesión se abra antes de haberse aplicado el idioma elegido.
   RESPUESTA: Bloquear el botón Continuar al pulsarse y esperar secuencialmente a que finalice la aplicación/guardado del idioma antes de navegar a Inicio de sesión (`001`).
6. [RESUELTA] No se especifica qué ocurre si la configuración remota devuelve un código de idioma desconocido que no forma parte de los cuatro idiomas soportados (`en`, `es`, `fr`, `it`).
   RESPUESTA: Ignorar cualquier código remoto fuera de (`en`, `es`, `fr`, `it`) y aplicar el respaldo de los 4 idiomas si la lista resultante queda vacía.
7. [RESUELTA] No se contempla el caso en que la configuración remota devuelva únicamente un idioma habilitado (si igualmente obliga a seleccionarlo manualmente o lo preselecciona).
   RESPUESTA: Aunque solo haya un idioma habilitado, iniciar sin selección y exigir que el usuario toque la bandera para habilitar Continuar.

### (4) Conflictos con `IA/CONSTITUTION.md`
8. [RESUELTA] El caso límite *"Configuración remota vacía"* indica que "debe contemplarse un respaldo seguro" sin definir cuál es dicho respaldo, infringiendo *"La spec manda"* de `IA/CONSTITUTION.md`.
   RESPUESTA: Respaldo definido explícitamente en `CA-1.2`: mostrar los 4 idiomas soportados (`en`, `es`, `fr`, `it`).
