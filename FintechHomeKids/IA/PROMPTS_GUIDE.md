<!-- AI-IGNORE: Documento exclusivo para el desarrollador humano. Prohibida su lectura por agentes de IA. -->
# PROMPTS_GUIDE.md — Manual del Desarrollador: Las 4 Skills SDD, `tasks.md` y Ahorro de Tokens

> **0 Tokens para la IA:** Este archivo es exclusivamente de consulta humana. Está excluido en `.geminiignore` y prohibida su lectura en `AGENTS.md` e `IA/AGENTS.md` para que ningún agente gaste tokens leyéndolo.

---

## 1. Glosario Rápido de Siglas en SDD

| Sigla | Significado | Ejemplo real en `FintechHomeKids` |
| :--- | :--- | :--- |
| **`HU`** | **Historia de Usuario** *(quién quiere qué y para qué)* | `HU-2`: *"Como padre/tutor, quiero confirmar con mi PIN parental el pago de una recompensa..."* |
| **`RF`** | **Requisito Funcional** *(capacidad o bloque funcional)* | `RF-3`: *"Visualización de miembros, recompensas cobradas (con pago por PIN) y metas"* |
| **`CA`** | **Criterio de Aceptación** *(regla individual verificable en formato EARS)* | `CA-3.5`: *"Cuando el padre/tutor pulse el botón de pago..., el sistema debe presentar el modal de PIN de 4 dígitos..."* |
| **`RNF`** | **Requisito No Funcional** *(idiomas, accesibilidad, seguridad, rendimiento)* | `RNF-1`: *"Localización en `en`, `es`, `fr`, `it`"* |
| **`T-<NNN>-XX`** | **Tarea técnica de un flujo** *(en `IA/specs/<NNN>-.../tasks.md`)* | `T-006-01`: Primera tarea técnica de la spec `006` (`FHKHome`) |
| **`BUG-<NNN>-XX`** | **Bug vinculado a una tarea y a un `CA`** *(en `IA/specs/<NNN>-.../tasks.md`)* | `BUG-006-01`: Incidencia detectada sobre `T-006-01` |
| **`T-CORE-XX` / `BUG-CORE-XX`** | **Tarea o Bug transversal** *(en `IA/TASKS_CORE.md`)* | Trabajo compartido en `FHKCore`, `FHKDesignSystem`, `FHKDomain` o `FHKInfrastructure` |

---

## 2. Mapa de Decisión Rápida: ¿Qué Skill Debo Usar en Cada Momento?

Tienes **4 Skills** en `.agents/skills/`, cada una con un rol especializado. Usa esta tabla para elegir en 3 segundos cuál invocar:

| Situación real del día a día | Skill que debes usar | ¿Modifica código Swift? | ¿Qué archivos toca? |
| :--- | :--- | :---: | :--- |
| Negocio pide una **pantalla/flujo nuevo** o **cambiar reglas de negocio** de una pantalla actual | **`spec-generator`** | No | `spec.md`, `tasks.md` (vacío) e `IA/AGENTS.md` |
| Ya tengo una `spec.md` aprobada y quiero **crear las tareas técnicas** (o saber **qué le falta a mi código actual** frente a la spec) | **`tasks-planner`** | No | Solo `tasks.md` |
| Quiero **programar, compilar y testear al 100 %** una única tarea (`T-*`) o resolver un bug ya registrado (`BUG-*`) | **`task-developer-runner`** | **Sí** | Archivos `.swift`, `.xcstrings`, `Tests` y marca `[x]` en `tasks.md` |
| QA, Negocio o yo encontramos **un fallo / bug** y quiero registrarlo vinculado a su tarea padre y a su `CA` antes de tocar código | **`qa-bug-reporter`** | No | Solo `tasks.md` *(y avisa si falta en `spec.md`)* |

> **Regla fácil para recordar el orden:**
> 1. **Qué construir** → `spec-generator`
> 2. **Cómo dividirlo en tareas** → `tasks-planner`
> 3. **Programar 1 tarea o 1 bug** → `task-developer-runner`
> 4. **Documentar un fallo nuevo** → `qa-bug-reporter` (y luego `task-developer-runner` para arreglarlo)

---

## 3. Guía Detallada de cada Skill (Cuándo Usarla + Ejemplos Reales)

---

### 3.1 `spec-generator` — Rol: Analista Funcional / Producto
- **Ubicación:** `.agents/skills/spec-generator/SKILL.md`
- **Qué hace:** Transforma una petición de negocio en lenguaje natural en una especificación funcional formal (`spec.md`) en notación EARS, haciendo una entrevista guiada de **1 pregunta por turno** (máximo 6), inicializando su `tasks.md` limpio, ejecutando la **Auditoría QA (Sección 9)** y actualizando la tabla de `IA/AGENTS.md` cuando queda `APROBADA`.
- **Cuándo SÍ usarla:**
  - Cuando Negocio pide un flujo o pantalla que no existe (creará `018+`).
  - Cuando Negocio cambia una regla funcional o añade una capacidad nueva a un flujo ya existente (`001`–`017`).
- **Cuándo NO usarla:**
  - Cuando la `spec.md` ya contempla el requisito y solo quieres dividir o programar tareas (usa `tasks-planner` o `task-developer-runner`).
  - Cuando es un retoque puramente estético (padding, color) que no cambia reglas funcionales.

#### Ejemplo A — Crear un flujo completamente nuevo (`018+`):
```text
Usa spec-generator: negocio pide que tanto el padre como el hijo puedan consultar el historial cronológico de KidsCoins y Tiempo ganados o canjeados por un miembro.
```
*Flujo en ese mismo chat:* Respondes sus preguntas de 1 en 1 → te genera `018-.../spec.md` + `tasks.md` + dudas QA de la Sección 9 → le respondes esas dudas QA en el chat → consolida todo en EARS, la marca `APROBADA` y la registra en `IA/AGENTS.md`. *(Recuerda correr luego el scheme `Generate Project` en Xcode).*

#### Ejemplo B — Ampliar reglas de una pantalla que ya existe (ej. Home `006`):
```text
Usa spec-generator sobre la spec 006: negocio pide añadir un botón en el Home para ocultar o mostrar con asteriscos los saldos de KidsCoins.
```

---

### 3.2 `tasks-planner` — Rol: Tech Lead / Arquitecto iOS
- **Ubicación:** `.agents/skills/tasks-planner/SKILL.md`
- **Qué hace:** Verifica que la `spec.md` esté `APROBADA` y traduce sus `RF` y `CA` en tareas técnicas atómicas (`- [ ] T-<NNN>-XX`) dentro de su `tasks.md`, respetando la arquitectura de capas de `FintechHomeKids` y **deteniéndose sin tocar código Swift** para que tú revises el plan.
- **Cuándo SÍ usarla:**
  - **En un flujo nuevo (`018+`):** Justo después de aprobar la spec con `spec-generator` *(abre un chat nuevo limpio para esto)*. Divide el trabajo por capas compilables (`Dominio/Infra` → `ViewModel + Tests 100%` → `UI SwiftUI + Rutas + 4 idiomas`).
  - **En un flujo ya existente (`001`–`017`, *Gap Analysis*):** Cuando quieres que audite el código Swift real de un módulo frente a su `spec.md` y cree tareas **únicamente** para los `CA` o tests que falten por cubrir.
- **Cuándo NO usarla:**
  - Si la `spec.md` todavía tiene dudas `[NECESITA ACLARACIÓN]` sin aprobar (la propia Skill te frenará).
  - Si ya tienes la tarea escrita en `tasks.md` y lo que quieres es programarla (para eso usa `task-developer-runner`).

#### Ejemplo A — Planificar desde cero una spec recién aprobada:
```text
Usa tasks-planner en 018
```

#### Ejemplo B — Auditar qué le falta al código actual de una pantalla existente (*Gap Analysis*):
```text
Usa tasks-planner en 006
```

#### Ejemplo C — Planificar tareas únicamente para un requisito recién añadido a una spec existente:
```text
Usa tasks-planner en 006 solo para el nuevo RF-5
```

---

### 3.3 `task-developer-runner` — Rol: Senior iOS Developer
- **Ubicación:** `.agents/skills/task-developer-runner/SKILL.md`
- **Qué hace:** Implementa en Swift 6 **un único ID** (`T-NNN-XX`, `BUG-NNN-XX`, `T-CORE-XX` o `BUG-CORE-XX`), añade las traducciones en los 4 idiomas (`en`, `es`, `fr`, `it`), compila en Xcode (`FintechHomeKids-Dev`), genera y ejecuta los tests unitarios con **Swift Testing** al **100 % de cobertura** sobre ViewModels y Repositorios implicados, y al quedar todo en verde cambia `- [ ]` a `- [x]` añadiendo la línea `Resultado: Completado (<archivos y tests>)`.
- **Candados automáticos:**
  - **Jamás ejecuta dos tareas seguidas:** Termina el ID pedido y se detiene.
  - **Jamás hace `git commit`:** Espera siempre tu revisión manual y tu OK explícito en otro mensaje.
  - **Si es un `BUG-*`:** Lee el `Resultado:` de la tarea padre para abrir directo los archivos `.swift` exactos sin gastar tokens buscando.
- **Cuándo SÍ usarla:**
  - Siempre que quieras codificar una tarea `[ ] T-...` o corregir un bug `[ ] BUG-...` que ya esté escrito en `tasks.md` o `IA/TASKS_CORE.md`.
- **Cuándo NO usarla:**
  - Cuando el bug o la tarea aún no existe en `tasks.md` (primero créala con `tasks-planner`, `qa-bug-reporter` o a mano).

#### Ejemplo A — Programar una tarea de un flujo:
```text
Usa task-developer-runner T-006-01
```

#### Ejemplo B — Resolver un bug registrado (incluyendo su `@Test` de regresión):
```text
Usa task-developer-runner BUG-006-01
```

#### Ejemplo C — Programar una tarea transversal de `IA/TASKS_CORE.md`:
```text
Usa task-developer-runner T-CORE-01
```

**Cómo deja el `tasks.md` al terminar:**
```markdown
- [x] **T-006-01**: Implementar pago de recompensa cobrada con validación de PIN parental, basándose en `RF-3` (`CA-3.4`, `CA-3.5` y `CA-3.6`).
  - Alcance técnico: `Targets/Features/FHKHome/Sources/Home/` (y `FHKDomain` / `FHKInfrastructure` solo si falta el caso de uso o endpoint de marcar como pagada).
  - Detalle: Respetar bloqueo contra doble envío al validar el PIN de 4 dígitos y mantener cadenas en `Localizable.xcstrings` (`en`, `es`, `fr`, `it`).
  - Hecho: Cuando `FintechHomeKids-Dev` compile sin errores y se generen los tests en `FHKHomeTests` en verde con 100% de cobertura sobre los caminos del ViewModel y Repositorio implicados.
  - Resultado: Completado (`FHKHomeScreen.swift`, `FHKHomeScreenVM.swift`, `FHKHomeViewState.swift`, `FHKHomePaymentTests.swift`).
```

---

### 3.4 `qa-bug-reporter` — Rol: QA Engineer / Analista de Incidencias
- **Ubicación:** `.agents/skills/qa-bug-reporter/SKILL.md`
- **Qué hace:** Recibe tu descripción de un fallo en lenguaje natural, identifica sola qué flujo (`001`–`017` o `CORE`) está afectado, cruza el problema contra `spec.md` para hallar el **`CA` incumplido**, busca en el historial `[x]` de `tasks.md` cuál fue la **tarea padre (`T-NNN-XX`)** donde se tocó ese código, y deja redactado `- [ ] BUG-NNN-XX` con su `Alcance técnico` y test de regresión exigido (**sin tocar código Swift aún**).
- **Detección inteligente de "Falso Bug":** Si lo que falló en realidad **nunca estuvo definido en `spec.md`**, te avisa antes de continuar para actualizar primero el `CA` en la spec y que documentación y código nunca se divorcien.
- **Cuándo SÍ usarla:**
  - Cada vez que QA, Negocio o tú detectéis un comportamiento erróneo probando la app.
- **Cuándo NO usarla:**
  - Cuando no es un fallo sino una funcionalidad nueva pedida por Negocio (para eso usa `spec-generator`).

#### Ejemplo A — Reportar un bug funcional de una pantalla:
```text
Usa qa-bug-reporter: en el Home cuando cierro el modal de PIN tras un intento fallido y vuelvo a pulsar Pagar, siguen escritos los 4 dígitos anteriores en vez de abrirse limpio.
```
*Resultado en `006-.../tasks.md`:* Crea `BUG-006-01 (Relacionado con: T-006-01 | Incumple: CA-3.5)` apuntando directo a `FHKHomeScreenVM.swift`, `FHKHomeViewState.swift` y `FHKHomePaymentTests.swift`. Acto seguido, en ese mismo chat puedes lanzar `Usa task-developer-runner BUG-006-01`.

#### Ejemplo B — Reportar un bug transversal (Design System / Core / Red):
```text
Usa qa-bug-reporter: el componente FHKPinInput del DesignSystem no oculta el teclado numérico cuando el usuario pulsa fuera del campo.
```
*Resultado:* Lo registra como `BUG-CORE-01` dentro de `IA/TASKS_CORE.md`.

---

## 4. Cómo Combinar las 4 Skills en el Día a Día (3 Flujos Reales)

### Flujo 1 — De Petición de Negocio a Feature Terminada
1. **Chat 1 (Funcional):** `Usa spec-generator: negocio pide...` → respondes entrevista y QA → queda `APROBADA`.
2. **Chat 2 (Técnico — chat limpio):**
   - `Usa tasks-planner en 018` → revisas las tareas creadas en `018-.../tasks.md`.
   - `Usa task-developer-runner T-018-01` → validas compilación y tests.
   - `Usa task-developer-runner T-018-02` → validas compilación y tests.
   - `Usa task-developer-runner T-018-03` → validas compilación, UI y **tú decides cuándo dar el OK para `git commit`**.

### Flujo 2 — Llega un Bug de QA Semanas Después
1. **Chat único de Bug:**
   - `Usa qa-bug-reporter: al pulsar cobrar recompensa dos veces rápido se envía duplicado...` → revisas el `BUG-014-01` creado en `014-.../tasks.md`.
   - `Usa task-developer-runner BUG-014-01` → corrige el código, añade el `@Test` de regresión, valida en verde y marca `[x]`.

### Flujo 3 — Ajuste Visual Rápido Sin Tocar Specs ni `tasks.md`
Si solo quieres ajustar un espaciado o color de `FHKDesignSystem` sin cambiar comportamiento:
```text
Ajuste solo visual (NO leas archivos de `IA/specs/`): en `Targets/Features/FHKHome/Sources/Home/FHKHomeScreen.swift` ajusta el espaciado del carrusel usando tokens `FHKSpace` de `FHKDesignSystem` y valida con `XcodeRefreshCodeIssuesInFile`.
```

---

## 5. Tres Reglas de Oro de Sesión para Ahorrar hasta un 70 % de Tokens

1. **Separa el Chat Funcional del Chat de Código, y agrupa por Módulo:**
   - **Abre chat nuevo** al terminar `spec-generator` antes de lanzar `tasks-planner` (así descartas los miles de tokens de la entrevista de negocio).
   - **Mantén el mismo chat** para correr `tasks-planner` + `T-006-01` + `T-006-02` del **mismo módulo** (aprovecha el *Prompt Caching* al 90 % sobre los archivos Swift ya abiertos).
   - **Abre chat nuevo** cuando cambies a otro módulo distinto (por ejemplo, al pasar de `006` `FHKHome` a `014` `FHKRewards`).
2. **Invoca siempre por ID (`006`, `T-006-01`, `BUG-006-01`, `T-CORE-01`):** El número `006` permite a las Skills ir en 1 solo paso a la carpeta exacta usando la tabla de `IA/AGENTS.md`, con cero búsquedas por el proyecto.
3. **Nunca copies y pegues el contenido de `spec.md` o `tasks.md` en el chat:** Basta con `Usa task-developer-runner T-006-01`. Pegar el texto hace que pagues esos tokens dos veces (en tu mensaje y al editar el archivo).

---

## 6. Semáforo de Consumo de Tokens

Al terminar cualquier trabajo, la IA imprimirá únicamente estas **2 líneas**:

```text
CONSUMO TOTAL TOKENS: ~8.400
NIVEL DE CONSUMO: 🟢 NORMAL
```
*(O `🟡 MEDIO` / `🔴 ALTO`).*

- En **`🟢 NORMAL`** y **`🟡 MEDIO`** no añade texto extra (para no gastar tokens explicando lo que ya está sano).
- **Solo cuando el nivel llega a `🔴 ALTO`**, la IA añade automáticamente `DESGLOSE CAUSA ALTO CONSUMO:` detallando exactamente qué archivos `.md` y `.swift` leyó, cuántas llamadas/reintentos hizo y qué disparó el consumo.

### Tabla de Referencia del Semáforo

| Tipo de Trabajo / Skill | 🟢 NORMAL | 🟡 MEDIO | 🔴 ALTO *(activa desglose automático)* |
| :--- | :---: | :---: | :---: |
| **Fix visual puntual** *(sin leer specs)* | **`1.500 – 4.500` tok** | `4.501 – 8.000` tok | **`> 8.000` tok** |
| **`qa-bug-reporter`** *(registrar 1 bug)* | **`3.000 – 6.500` tok** | `6.501 – 11.000` tok | **`> 11.000` tok** |
| **`spec-generator`** *(redactar + cerrar QA)* | **`4.500 – 9.500` tok** | `9.501 – 15.000` tok | **`> 15.000` tok** |
| **`tasks-planner`** *(flujo nuevo `018+`)* | **`4.000 – 8.500` tok** | `8.501 – 14.000` tok | **`> 14.000` tok** |
| **`tasks-planner`** *(`Gap Analysis` `001–017`)* | **`6.000 – 12.500` tok** | `12.501 – 20.000` tok | **`> 20.000` tok** |
| **`task-developer-runner`** *(resolver `BUG-*`)* | **`5.500 – 12.000` tok** | `12.001 – 20.000` tok | **`> 20.000` tok** |
| **`task-developer-runner`** *(ejecutar `T-*` + tests 100 %)* | **`7.000 – 15.000` tok** | `15.001 – 25.000` tok | **`> 25.000` tok** |

### Qué hacer si te aparece `🔴 ALTO`

1. **Si el desglose muestra muchos `.md` o `.swift` de distintas capas:** divide las siguientes tareas en `tasks.md` separando `Dominio/Infra`, `ViewModel + Tests` y `UI`.
2. **Si el desglose muestra varios reintentos de compilación/logs o llevas > 4 tareas en el mismo chat:** abre un **chat nuevo limpio** antes de lanzar el siguiente ID.
