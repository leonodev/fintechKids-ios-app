---
name: task-developer-runner
description: Actúa como Senior iOS Developer en FintechHomeKids para implementar y validar una única tarea o bug (T-NNN-XX, BUG-NNN-XX o T-CORE-XX) desde su tasks.md, compilando en Xcode, generando tests con Swift Testing al 100% en ViewModels y Repositorios y marcando [x] sin ejecutar otras tareas ni hacer git commit.
---

# Skill: `task-developer-runner` (FintechHomeKids SDD — Senior iOS Developer)

Ejecuta de principio a fin **un único ítem técnico** (`T-<NNN>-XX`, `BUG-<NNN>-XX`, `T-CORE-XX` o `BUG-CORE-XX`) definido en `tasks.md` o `IA/TASKS_CORE.md`, garantizando calidad de código Swift 6, localización completa, compilación limpia y tests en verde.

## Reglas innegociables

1. **Ejecución de UN solo ID:** implementa exclusivamente el ID solicitado por el usuario. **Queda estrictamente prohibido** continuar con la siguiente tarea `[ ]` del archivo sin orden explícita en un nuevo turno.
2. **Candados previos:**
   - Si el ID solicitado ya está marcado como `- [x]`, **detente sin tocar código** y avisa al usuario.
   - Si la tarea pertenece a una `spec.md`, verifica que su Sección 9 marque `APROBADA`. Si durante la implementación surge una contradicción o vacío funcional respecto a los `CA`, **detente y consulta al usuario** (*"La spec manda"*).
3. **Ahorro estricto de tokens:**
   - Lee únicamente `IA/CONSTITUTION.md`, `IA/AGENTS.md`, el `tasks.md` correspondiente y las secciones `1–8` (`start_line: 1, end_line: 85`) de la `spec.md` asociada.
   - **Nunca** leas `IA/SPECIFICATION.md`, `IA/PROMPTS_GUIDE.md` ni otras carpetas de `IA/specs/`.
   - Si el ítem es un **`BUG-*`**, lee la línea `Resultado:` de su tarea padre (`Relacionado con: T-...`) para abrir directamente los archivos `.swift` y de tests implicados sin hacer búsquedas exploratorias.
4. **Control de proyecto y BLOQUEO ABSOLUTO DE GIT COMMIT:**
   - Prohibido editar manualmente `.xcodeproj`, `.xcworkspace` o `Derived/` (si se crean/mueven/borran archivos, usar `tuist generate`).
   - Prohibido eliminar código comentado legado (p. ej. en `FHKRewardCollectScreen` / `FHKRewardCollectScreenVM`) salvo que la tarea lo pida expresamente.
   - **NUNCA, BAJO NINGUNA CIRCUNSTANCIA, ejecutes `git commit`, `git commit --amend` ni `git push` al terminar la tarea.** Deja siempre los cambios sin commitear para revisión humana hasta que el desarrollador te dé el OK explícito en un mensaje posterior.

---

## Flujo de ejecución paso a paso

### Paso 1 — Localizar la tarea y acotar alcance
1. Con el ID recibido (ej. `T-006-01` o `BUG-006-01`), usa el **Mapa Rápido** de `IA/AGENTS.md` para abrir directamente `IA/specs/<NNN>-.../tasks.md` (o `IA/TASKS_CORE.md` si es `*-CORE-*`).
2. Extrae de la tarea:
   - Los `RF` y `CA` exactos a cumplir (o el `CA` incumplido y tarea padre si es `BUG-*`).
   - Las rutas autorizadas en `Alcance técnico` (no modifiques módulos fuera de ese alcance salvo que detectes un bloqueo de compilación, avisando al usuario).
   - La condición de salida `Hecho:`.

### Paso 2 — Implementar en Swift 6 respetando la arquitectura `FHK`
1. **Concurrencia y calidad Swift 6:** código en inglés con prefijo `FHK`, 4 espacios de indentación, `@MainActor` en UI/VM/ViewState, tipos `Sendable` entre capas, `async/await`, errores tipados `throws(FHKAppError)`, **cero force-unwraps (`!`)** y **cero Combine** en flujos nuevos.
2. **Separación de responsabilidades:**
   - `*Screen.swift`: puramente declarativa con `FHKScreenContainer`, componentes/tokens de `FHKDesignSystem` (`FHKColor`, `FHKSpace`, `FHKSize`), `.observeLanguage()`, `@Router` y `#Preview` envuelto en `FHKPreview`.
   - `*ScreenVM.swift`: `@Observable final class ...: FHKCore.ViewModel` con `enum Action: Equatable`, `@MainActor func action(_ action: Action) async` e inyección vía `inject.<dependencia>`.
   - `*ViewState.swift`: `@MainActor public struct` con `enum State: Equatable`, estado de pantalla y textos localizados computados.
   - `FHKDomain` / `FHKInfrastructure` (solo si está en `Alcance técnico`):
     - Contratos `struct` `Sendable` con variantes `.test`/`.preview` en `FHKDomain` e implementaciones `*+Live.swift` con `FHKAPI.Builder` + `FHKPath` registradas en `DICompositionRoot`.
     - **Contrato exacto contra OpenAPI:** antes de crear o modificar un caso en `FHKPath.swift` o un `*RequestDto` / `*ResponseDto`, consulta el esquema real del endpoint filtrando únicamente ese path y sus `components.schemas` en `https://fintechkids-backend-dev.onrender.com/api/v1/openapi.json` (o el entorno indicado en `IA/AGENTS.md`), **sin volcar el `openapi.json` completo** y sin inventar nunca campos ni métodos HTTP.
3. **Localización en 4 idiomas:** toda cadena visible nueva debe registrarse en el `Resources/Localizable.xcstrings` del módulo con clave `snake_case` en inglés y traducciones completas para `en`, `es`, `fr` e `it`.
4. **Tuist:** si creaste o eliminaste algún archivo `.swift`, ejecuta `tuist generate` antes de compilar.

### Paso 3 — Cobertura 100 % con Swift Testing y Compilación en Xcode
1. **Tests unitarios (`import Testing`):**
   - Crea o amplía la suite en `Targets/Features/FHK<Feature>/Tests/` (o el target de tests correspondiente) usando `@Suite`, `@Test`, `#expect` e `inject.withOverrides { ... }` (y `CallTracker` si aplica, siguiendo el estándar de `FHKAuthTests`).
   - Cubre al **100 %** todos los caminos lógicos nuevos o modificados en **ViewModels y Repositorios** (camino feliz, validaciones, errores `FHKAppError`, casos límite de los `CA` y protección contra doble envío).
   - Si es un **`BUG-*`**, incluye obligatoriamente el `@Test` de regresión que fallaba antes del fix y ahora pasa en verde.
2. **Validación técnica real:**
   - Verifica diagnósticos rápidos con `XcodeRefreshCodeIssuesInFile` en los archivos editados.
   - Compila el proyecto con `BuildProject` sobre el scheme `FintechHomeKids-Dev` (o el scheme del módulo) verificando **0 errores y 0 warnings nuevos**.
   - Ejecuta los tests con `RunSomeTests` (o `xcodebuild test` si el scheme de ese módulo aún no está expuesto en el test plan activo) y confirma que **todos pasan en verde**.

### Paso 4 — Marcar `[x]` con trazabilidad, reportar tokens y DETENERSE SIN COMMIT
Solo cuando el 100 % de `Hecho:` esté verificado en verde:
1. Edita el `tasks.md` (sin borrar ningún historial previo) cambiando `- [ ]` por `- [x]` **únicamente** en el ID ejecutado y añadiendo debajo la línea de trazabilidad:
   ```markdown
     - Resultado: Completado (`<Archivo1.swift>`, `<Archivo2.swift>`, `<SuiteTests.swift>`).
   ```
2. Entrega un resumen conciso de los cambios y tests validados, cierra con estas 2 líneas calculadas en memoria (`🟢 NORMAL <= 15.000` · `🟡 MEDIO 15.001–25.000` · `🔴 ALTO > 25.000`; desglosando los `.md`/`.swift` leídos y la causa **solo** si es `🔴 ALTO`):
   ```text
   CONSUMO TOTAL TOKENS: ~x.xxx
   NIVEL DE CONSUMO: 🟢 NORMAL
   ```
3. **DETENTE INMEDIATAMENTE esperando la revisión del desarrollador humano (PROHIBIDO ejecutar la siguiente tarea y TERMINANTEMENTE PROHIBIDO hacer `git commit` o `git push` sin recibir primero el OK explícito del usuario en un mensaje posterior)**.
