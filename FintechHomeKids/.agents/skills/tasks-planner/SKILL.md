---
name: tasks-planner
description: Traduce una spec funcional aprobada (spec.md) en tareas técnicas atómicas dentro de su tasks.md (ya sea planificando un flujo nuevo por capas o auditando brechas contra código Swift existente), sin modificar código de producción.
---

# Skill: `tasks-planner` (FintechHomeKids SDD)

Convierte los requisitos funcionales (`RF`) y criterios de aceptación (`CA` en EARS) de una `spec.md` aprobada en un backlog técnico ejecutable (`T-<NNN>-XX`) dentro de su `tasks.md`, aplicando **ahorro estricto de tokens**.

## Reglas innegociables

1. **Solo planificación (Cero cambios en código Swift):** prohibido crear, editar o borrar archivos `.swift`, `.xcstrings` o archivos de proyecto. Solo puedes escribir en el `tasks.md` del flujo solicitado (o en `IA/TASKS_CORE.md` si el usuario pide planificar una tarea transversal).
2. **Candado de Auditoría QA:** antes de planificar, comprueba que la `spec.md` tenga `Estado de auditoría QA: APROBADA` y `0` ítems `[NECESITA ACLARACIÓN]`. Si la spec está `PENDIENTE` o tiene dudas abiertas, **detente sin escribir tareas** e indica al usuario qué puntos QA faltan por cerrar.
3. **Ahorro de tokens:**
   - Lee únicamente `IA/CONSTITUTION.md`, `IA/AGENTS.md`, las secciones `1–8` de la `spec.md` objetivo (`start_line: 1, end_line: 85` hasta la cabecera `APROBADA` de la Sección 9) y su `tasks.md` actual.
   - **Nunca** leas `IA/SPECIFICATION.md`, `IA/PROMPTS_GUIDE.md` ni otras carpetas de `IA/specs/` salvo dependencia directa explícita.
4. **Control Git:** prohibido ejecutar `git commit` o `git push` sin OK explícito posterior del usuario.

---

## Flujo de ejecución paso a paso

### Paso 1 — Autodetectar Flujo (por lenguaje natural o ID), `tasks.md` y último correlativo
1. **Resolución automática sin obligar al usuario a saber el ID:**
   - Si el usuario indica el número (`014`), resuélvelo directo en el **Mapa Rápido** de `IA/AGENTS.md`.
   - Si el usuario **NO indica el número** y describe el flujo en lenguaje natural (ej. *"cuando un miembro cobra una tarea y la cambia por una recompensa"*), cruza esa descripción contra las 17 filas del **Mapa Rápido** de `IA/AGENTS.md` (sin escanear carpetas) para identificar tú mismo el `<NNN>-fhk-<modulo>-<flujo>` exacto. Solo si la petición abarca o es ambigua entre 2 flujos distintos, haz **1 pregunta breve de confirmación** antes de continuar.
   - Si el usuario incluye un filtro de alcance (ej. *"analiza SOLAMENTE cambiar por recompensa"*), acota toda la lectura y las tareas creadas **exclusivamente** a los `RF`/`CA` y métodos Swift de ese subflujo, ignorando el resto de la pantalla.
2. Lee `tasks.md` para preservar intacto cualquier historial existente (`[x]` o `[ ]`) y detectar el siguiente número correlativo libre `T-<NNN>-<XX>` (ej. si existe `T-014-02`, empezar en `T-014-03`; si está vacío, empezar en `T-014-01`).

### Paso 2 — Determinar el Modo de Planificación

Comprueba si la carpeta de código objetivo en `Targets/Features/...` ya existe y tiene implementación:

#### Modo A — Flujo Nuevo (Carpeta Swift aún no existe, ej. `018+`)
1. Revisa puntualmente los contratos existentes en `Targets/FHKDomain`, `FHKPath.swift` en `Targets/FHKInfrastructure` y `RoutesDestination` en `Targets/FHKCore` solo para reutilizar entidades/endpoints sin duplicarlos.
2. **Verificación de endpoint en OpenAPI (solo si requiere llamadas de red nuevas):** consulta únicamente las rutas relevantes en `https://fintechkids-backend-dev.onrender.com/api/v1/openapi.json` (o `localhost:8000` / `stage` / `prod` si el usuario lo indica), filtrando solo `paths` sin volcar todo el JSON al contexto. Deja anotado el método HTTP y ruta `/api/v1/...` exacta en `Detalle:` de la tarea de infraestructura (y advierte si el endpoint aún no está publicado en `dev`).
3. Divide la construcción completa en **tareas pequeñas, incrementales y compilables por sí solas**, siguiendo este orden de capas:
   - **`T-<NNN>-01` (Dominio e Infraestructura):** entidades `*Entity`, `*Params`, contrato `struct` `Sendable` con `throws(FHKAppError)` y variantes `.test`/`.preview` en `FHKDomain`, `FHKPath` + DTOs + `*+Live.swift` con `FHKAPI.Builder` en `FHKInfrastructure`, registro en `DICompositionRoot` y tests unitarios del repositorio/mapper. *(Omitir esta tarea si `FHKDomain` y `FHKInfrastructure` ya cubren el 100 % de los datos requeridos).*
   - **`T-<NNN>-02` (Presentación Lógica y Cobertura 100 % VM):** `<Feature><Flow>ViewState.swift` y `<Feature><Flow>ScreenVM.swift` (`@Observable`, `FHKCore.ViewModel`, `inject.<dep>`) cubriendo todos los `CA` y casos límite, junto con su suite completa en `FHK<Feature>Tests` usando **Swift Testing** (`@Suite`, `@Test`, `#expect`, `inject.withOverrides`).
   - **`T-<NNN>-03` (UI SwiftUI, Navegación y Localización):** `<Feature><Flow>Screen.swift` con componentes/tokens de `FHKDesignSystem`, `FHKPreview`, conexión en `RoutesDestination` / `NavigationRouter` y todas las claves en `Resources/Localizable.xcstrings` para `en`, `es`, `fr`, `it`.

#### Modo B — Flujo ya Existente (*Gap Analysis*, ej. `001`–`017` o ampliación de spec)
1. Lee los archivos Swift actuales de la carpeta del flujo (`*Screen.swift`, `*ScreenVM.swift`, `*ViewState.swift`), los tests existentes en `Targets/Features/FHK<Feature>/Tests/` y el contrato de `FHKDomain` que consuma el ViewModel.
2. Si detectas que falta conectar una operación de red exigida por un `CA` (p. ej. un endpoint pendiente en `FHKPath.swift`), verifica la ruta exacta filtrando `https://fintechkids-backend-dev.onrender.com/api/v1/openapi.json` como indica `IA/AGENTS.md`.
3. Contrastando cada `RF-x` y `CA-x.y (EARS)` del alcance solicitado en `spec.md` contra el código real:
   - **Descarta** todo lo que ya esté correctamente implementado y cubierto por tests (y todo lo que el usuario haya pedido excluir explícitamente).
   - **Agrupa en tareas atómicas `T-<NNN>-XX`** únicamente las brechas reales: requisitos faltantes, validaciones/estados que contradigan un `CA`, textos sin localizar en los 4 idiomas o ausencia de cobertura al 100 % con Swift Testing en ViewModels y Repositorios.

### Paso 3 — Escribir las tareas en `tasks.md` con formato estándar
Añade las nuevas tareas al final de `IA/specs/<NNN>-.../tasks.md` respetando exactamente esta plantilla:

```markdown
- [ ] **T-<NNN>-<XX>**: <Título claro de la acción>, basándose en `RF-X` (`CA-X.Y`, `CA-X.Z`).
  - Alcance técnico: <Rutas exactas en `Targets/...` que se pueden tocar y qué capas NO tocar>.
  - Detalle: <Reglas técnicas clave: ruta OpenAPI `/api/v1/...` si aplica, Swift 6, bloqueo doble envío, manejo de `FHKAppError`, localización `en/es/fr/it`, etc.>.
  - Hecho: Cuando `FintechHomeKids-Dev` compile sin errores y los tests con Swift Testing en `<TargetTests>` pasen todos en verde con 100% de cobertura sobre los caminos nuevos/modificados de ViewModels y Repositorios.
```

### Paso 4 — Entregar resumen, reporte de tokens y esperar aprobación
Muestra al usuario qué flujo `<NNN>` detectaste, un resumen breve de las tareas creadas (ID, objetivo y `CA` cubiertos), indícale el comando exacto para ejecutar la primera (`Usa task-developer-runner T-<NNN>-<XX>`), cierra con estas 2 líneas calculadas en memoria (`🟢 NORMAL <= 12.500` · `🟡 MEDIO 12.501–20.000` · `🔴 ALTO > 20.000`; desglosando los `.md`/`.swift` leídos y la causa **solo** si es `🔴 ALTO`) y **detente**:
```text
CONSUMO TOTAL TOKENS: ~x.xxx
NIVEL DE CONSUMO: 🟢 NORMAL
```
