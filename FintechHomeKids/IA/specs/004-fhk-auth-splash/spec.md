# 004 — Auth: Arranque, validación de versión y enrutado inicial

## 1. Contexto y objetivo
Garantizar que cada apertura en frío de FintechHomeKids verifique si la versión instalada es compatible, cargue la configuración remota inicial (idiomas habilitados, opciones de barra inferior y tiempo de vigencia de datos locales) con valores de respaldo definidos y dirija al usuario hacia selección inicial de idioma o inicio de sesión (manual o biométrico), preservando eventuales enlaces profundos recibidos al abrir la aplicación.

## 2. Usuarios
- **Cualquier usuario al abrir la aplicación en frío:** Usuario nuevo sin idioma elegido, usuario recurrente sin sesión guardada o usuario con sesión previa guardada que se reautenticará en inicio de sesión.

## 3. Historias de usuario
- **HU-1:** Como usuario que abre la aplicación, quiero que el sistema prepare mi idioma y valide mi estado inicial para dirigirme automáticamente a selección de idioma o a inicio de sesión (con soporte biométrico si ya inicié sesión antes).
- **HU-2:** Como responsable de producto, quiero avisar o bloquear el acceso cuando la versión instalada esté desactualizada para garantizar compatibilidad y seguridad.

## 4. Requisitos funcionales

### RF-1: Carga inicial en paralelo, tiempo máximo y respaldo de configuración
Al abrirse la aplicación en frío, el sistema consulta simultáneamente el estado de versión y los parámetros remotos dentro de un límite de espera acotado.
- **CA-1.1 (EARS):** Cuando la aplicación se abra en frío, el sistema debe mostrar la identidad visual de carga mientras consulta de forma concurrente la información de versión para iOS y la configuración remota, aplicando un tiempo máximo de espera de 10 segundos.
- **CA-1.2 (EARS):** Cuando la configuración remota se obtenga correctamente, el sistema debe guardar los idiomas habilitados, los elementos habilitados de la barra inferior y el tiempo de vigencia de datos locales.
- **CA-1.3 (EARS):** Si falla la obtención de la configuración remota y existe una configuración previa guardada en el dispositivo, entonces el sistema debe conservar dicha configuración previa; si es una primera instalación sin configuración previa, entonces debe aplicar como respaldo por defecto los cuatro idiomas habilitados (`en`, `es`, `fr`, `it`), barra inferior oculta (sin elementos) y un tiempo de vigencia de datos locales de 5 minutos.
- **CA-1.4 (EARS):** Cuando la aplicación regrese desde segundo plano sin haberse cerrado, el sistema no debe volver a ejecutar la pantalla de arranque.

### RF-2: Evaluación de versión y pantalla de actualización
El sistema determina si el usuario puede continuar con la versión actual o debe actualizar la aplicación.
- **CA-2.1 (EARS):** Si no es posible obtener la información de versión o se supera el tiempo máximo de espera de 10 segundos, entonces el sistema debe mostrar la vista de servicio no disponible con opción para reintentar.
- **CA-2.2 (EARS):** Cuando la versión actual esté al día, el sistema debe continuar automáticamente con la verificación de idioma y enrutado inicial.
- **CA-2.3 (EARS):** Cuando exista una versión más reciente opcional o recomendada, el sistema debe mostrar la pantalla de actualización con las notas de versión y la acción hacia la tienda, permitiendo continuar sin actualizar para seguir el flujo normal.
- **CA-2.4 (EARS):** Cuando la actualización sea obligatoria, el sistema debe mostrar la pantalla de actualización indicando la nueva versión y la acción hacia la tienda sin permitir continuar hacia la aplicación (descartando también cualquier enlace profundo recibido).
- **CA-2.5 (EARS):** Si las notas de versión vienen vacías, entonces el sistema debe mostrar un texto genérico localizado de mejoras; si el enlace a la tienda falta o no puede abrirse en el dispositivo, entonces al intentar actualizar debe mostrar un aviso localizado indicando buscar la actualización directamente en App Store.

### RF-3: Idioma inicial, integridad de sesión y enrutado
Una vez superada la validación de versión, el sistema resuelve el idioma activo, verifica la integridad de eventuales datos de sesión y determina la pantalla destino.
- **CA-3.1 (EARS):** Mientras el usuario aún no haya seleccionado un idioma por primera vez, el sistema debe mostrar todos los textos del arranque, actualización o servicio no disponible en inglés (`en`).
- **CA-3.2 (EARS):** Si el usuario aún no ha seleccionado un idioma previamente (o falla su lectura), entonces el sistema debe navegar a la pantalla de selección inicial de idioma (`005`).
- **CA-3.3 (EARS):** Si el usuario tenía un idioma guardado que ya no figura entre los idiomas habilitados por la configuración remota vigente, entonces el sistema debe cambiar y persistir automáticamente inglés (`en`) como idioma activo sin redirigirlo a la pantalla de selección de idioma (`005`).
- **CA-3.4 (EARS):** Si existen datos de sesión previos en el dispositivo pero están incompletos (falta cualquiera de los datos obligatorios: credenciales de sesión, correo, nombre de familia o PIN parental), entonces el sistema debe limpiar dichos datos parciales antes de navegar a inicio de sesión (`001`).
- **CA-3.5 (EARS):** Cuando exista un idioma activo válido (tanto si no hay sesión previa como si existe una sesión previa íntegra), el sistema debe navegar a la pantalla de inicio de sesión (`001`), permitiendo allí el acceso biométrico con renovación de sesión cuando exista sesión previa íntegra o el inicio manual con credenciales.
- **CA-3.6 (EARS):** Donde la aplicación se haya abierto mediante un enlace profundo y la versión no requiera actualización obligatoria, el sistema debe conservar el destino del enlace profundo durante el arranque para resolverlo tras completar el enrutado y la autenticación correspondiente.

### RF-4: Reintento tras indisponibilidad
- **CA-4.1 (EARS):** Cuando el usuario pulse reintentar en la vista de servicio no disponible, el sistema debe reiniciar el proceso completo de arranque mostrando nuevamente el estado de carga y deshabilitando pulsaciones repetidas mientras carga.

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Los textos de carga, avisos de actualización y pantalla de servicio no disponible deben mostrarse en inglés (`en`, idioma base) antes de la primera selección de idioma, y en el idioma activo del usuario (`en`, `es`, `fr` o `it`) a partir de entonces.
- **RNF-2 (Resiliencia):** Un fallo aislado al obtener la configuración remota no debe bloquear el arranque si la verificación de versión responde dentro de los 10 segundos, operando con la configuración previa o el respaldo por defecto definido.
- **RNF-3 (Rendimiento percibido):** La consulta de versión y configuración remota deben ejecutarse en paralelo únicamente en aperturas en frío.

## 6. Casos límite
- **Sin conexión o red lenta (> 10 s) al abrir la aplicación:** Se muestra la vista de servicio no disponible con botón de reintento.
- **Fallo de configuración remota en primera instalación limpia:** Se aplican por defecto los 4 idiomas (`en`, `es`, `fr`, `it`), barra inferior oculta y vigencia local de 5 minutos, evitando que Selección de idioma (`005`) quede vacía.
- **Idioma previamente elegido deshabilitado remotamente:** Cae automáticamente a inglés (`en`) sin obligar a pasar otra vez por `005`.
- **Datos de sesión locales corruptos o incompletos:** Se limpian automáticamente para que `001` inicie en modo de autenticación manual limpia.
- **Apertura mediante enlace profundo con actualización obligatoria:** Prevalece el bloqueo de actualización obligatoria sin navegar al destino del enlace profundo.
- **Cancelación externa de tarea:** Si la operación se cancela al cerrarse la escena, finaliza silenciosamente sin pasar a estado de error.

## 7. Fuera de alcance
- Descarga o instalación automática de actualizaciones fuera de App Store.
- Salto directo al panel principal omitiendo la pantalla de inicio de sesión / biometría (`001`) en aperturas en frío.
- Re-ejecución de la pantalla de arranque al volver desde segundo plano.

## 8. Criterios de finalización
- Con versión al día en apertura en frío, el usuario sin idioma va a Selección de idioma (`005`) y el usuario con idioma va a Inicio de sesión (`001`, donde dispone de biometría si tiene sesión previa íntegra).
- Antes de elegir idioma se muestra todo en inglés (`en`), y si un idioma previo se deshabilita remotamente cae automáticamente a inglés (`en`) sin pasar por `005`.
- Si falla la configuración remota en primera instalación, se habilitan por defecto `en`, `es`, `fr`, `it`, barra inferior oculta y vigencia local de 5 minutos.
- Las notas de versión vacías y enlaces de tienda inválidos muestran respaldos localizados claros; tras 10 segundos sin respuesta de versión se muestra Servicio no disponible con reintento; los enlaces profundos se preservan salvo actualización obligatoria.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `APROBADA` (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1, 2, 3, 4, 5, 6, 7 y 8).

### (1) Ambigüedades restantes
1. [RESUELTA] El caso límite *"Fallo al leer la configuración remota"* menciona continuar con "valores por defecto disponibles", pero no define cuáles son esos valores por defecto (idiomas habilitados, elementos de barra inferior y expiración) en una primera instalación sin datos previos.
   RESPUESTA: Si ya había una configuración previa guardada, conservarla; si es primera instalación sin datos previos, habilitar por defecto los 4 idiomas (`en`, `es`, `fr`, `it`), barra inferior oculta y vigencia local estándar de 5 minutos.
2. [RESUELTA] `CA-3.3` dirige al panel principal cuando "exista una sesión autenticada guardada", sin definir qué datos mínimos obligatorios determinan que esa sesión es válida e íntegra (por ejemplo, si existe credencial de acceso pero faltan el PIN parental o el nombre de familia exigidos en `001` `CA-2.2`).
   RESPUESTA: Una sesión previa íntegra exige credenciales de sesión, correo, nombre de familia y PIN parental; si están incompletos, se limpian para exigir login manual en `001`.
3. [RESUELTA] `CA-2.3` y `CA-2.4` exigen mostrar el enlace a la tienda y las notas de versión, sin definir qué ocurre si el enlace recibido está vacío/mal formado o si las notas de versión vienen vacías o en un solo idioma.
   RESPUESTA: Si faltan notas de versión, mostrar un texto genérico localizado de mejoras; si el enlace a la tienda falta o no puede abrirse, mostrar aviso localizado indicando buscar la actualización directamente en App Store.

### (2) Contradicciones entre requisitos
4. [RESUELTA] `CA-3.3` y `7. Fuera de alcance` envían directamente al panel principal sin validar ni renovar sesiones caducadas y además permiten saltar `001` (donde sí se exige biometría o credenciales); esto contradice el objetivo de acceso seguro de `001` (`RF-3`) y provoca que sesiones caducadas o revocadas entren directamente a `006` para fallar al cargar datos.
   RESPUESTA: En apertura en frío con sesión íntegra, dirigir a Inicio de sesión (`001`) para solicitar Face ID / Touch ID (o contraseña) y renovar sesión antes de entrar al panel principal.
5. [RESUELTA] `RNF-1` exige mostrar localizados los avisos de actualización y de servicio no disponible, pero `RF-2` se ejecuta antes de `RF-3` (`CA-3.1`); en una primera apertura donde el usuario aún no ha elegido idioma, no está definido en cuál de los cuatro idiomas deben mostrarse dichas pantallas.
   RESPUESTA: Usar siempre inglés (`en`) antes de la primera selección de idioma.

### (3) Casos límite no cubiertos
6. [RESUELTA] No se define el tiempo máximo de espera antes de considerar fallida la consulta de versión en conexiones degradadas para no mantener la pantalla de arranque bloqueada indefinidamente.
   RESPUESTA: Aplicar un tiempo máximo de espera de 10 segundos antes de mostrar "Servicio no disponible".
7. [RESUELTA] No se especifica cómo interactúa el arranque y la validación obligatoria de versión cuando la aplicación se abre mediante un enlace profundo (como los definidos en `001` `CA-4.4` y `012` `CA-1.3`).
   RESPUESTA: Validar primero versión e idioma en el arranque conservando el destino del enlace profundo para resolverlo justo después (salvo cuando exista actualización obligatoria, que bloquea el acceso).
8. [RESUELTA] No se especifica qué ocurre si el usuario tenía guardado un idioma activo que en una nueva carga de configuración remota (`CA-1.2`) pasa a no estar incluido entre los idiomas habilitados.
   RESPUESTA: Caer automáticamente a inglés (`en`) sin pasar nuevamente por Selección de idioma (`005`).
9. [RESUELTA] No se especifica si la validación de versión vuelve a ejecutarse cuando la aplicación regresa desde segundo plano tras un periodo prolongado sin haberse cerrado por completo.
   RESPUESTA: Ejecutar el flujo de arranque únicamente en apertura en frío (no en regresos desde segundo plano).

### (4) Conflictos con `IA/CONSTITUTION.md`
10. [RESUELTA] En `1. Contexto`, `CA-1.2`, `7. Fuera de alcance` y `8. Criterios de finalización` se mencionan términos técnicos ("expiración de caché", "token"), contraviniendo la regla de cero detalles técnicos de `IA/SPECIFICATION.md` respaldada por `IA/CONSTITUTION.md`.
    RESPUESTA: Sustituidos por "tiempo de vigencia de datos locales" y "credenciales de sesión".
11. [RESUELTA] Dejar sin especificar los valores por defecto ante fallo de configuración remota entra en conflicto con *"La spec manda"* de `IA/CONSTITUTION.md`.
    RESPUESTA: Definidos explícitamente en `CA-1.3` (`en`, `es`, `fr`, `it`, barra inferior oculta y vigencia local de 5 minutos).
