# FintechHomeKids (`FHK`) — iOS App

Aplicación nativa iOS de **educación financiera familiar** construida con **Swift 6**, **SwiftUI (`@Observable`)**, arquitectura modular gestionada con **Tuist** y desarrollada bajo **SDD (*Spec-Driven Development*)** asistido por Skills especializadas de IA.

- **Repositorio oficial:** `https://github.com/leonodev/fintechKids-ios-app.git`
- **Plataforma mínima:** iOS `17.0+` · Swift `6.0` (concurrencia estricta)
- **Idiomas soportados (`Localizable.xcstrings`):** Inglés (`en` base), Español (`es`), Francés (`fr`) e Italiano (`it`)

---

## 1. ¿Qué es FintechHomeKids?

**FintechHomeKids** conecta a **Padres/Tutores** e **Hijos/Menores** en torno a hábitos reales de esfuerzo, ahorro y planificación financiera:

- **Padres / Tutores:** registran miembros de la familia, asignan tareas recompensadas con **KidsCoins** o **Tiempo**, definen metas de ahorro y catálogo de recompensas, y aprueban pagos o validaciones mediante **PIN parental de 4 dígitos**.
- **Hijos / Menores:** inician y completan tareas (incluyendo tareas cronometradas), acumulan saldo, destinan ganancias a sus metas de ahorro o canjean recompensas (incluyendo el flujo especial de *Golden Ticket*).

---

## 2. Arquitectura Modular y Estructura del Proyecto

El proyecto sigue una **arquitectura limpia modular por capas y features aisladas**, generada íntegramente mediante **Tuist** (`Project.swift` + `Tuist/ProjectDescriptionHelpers/`).

```text
FintechHomeKids/
├── AGENTS.md                        # Router de contexto SDD y protocolo de Doble Candado Git
├── README.md                        # Documentación general del proyecto
├── Project.swift                    # Manifiesto principal de módulos y schemes (Tuist)
├── Tuist.swift & Tuist/             # Dependencias SPM (Package.swift) y helpers de generación
├── Configurations/                  # Archivos .xcconfig por entorno (Dev, QA, Prod)
├── .agents/skills/                  # 4 Skills SDD especializadas para desarrollo asistido por IA
│   ├── spec-generator/              # Analista Funcional / Producto (spec.md + Auditoría QA)
│   ├── tasks-planner/               # Tech Lead / Arquitecto iOS (desglose y Gap Analysis en tasks.md)
│   ├── task-developer-runner/       # Senior iOS Developer (Swift 6 + 100 % Swift Testing)
│   └── qa-bug-reporter/             # QA Engineer (registro trazable BUG-NNN-XX)
├── IA/                              # Ecosistema documental SDD
│   ├── CONSTITUTION.md              # Reglas arquitectónicas, de seguridad y Git innegociables
│   ├── AGENTS.md                    # Mapa Spec ↔ Módulo ↔ Código, entornos OpenAPI y convenciones
│   ├── SPECIFICATION.md             # Estándar EARS y plantilla de 9 secciones para spec.md
│   ├── PROMPTS_GUIDE.md             # Manual exclusivo para humanos: prompts, ejemplos y semáforo tokens
│   ├── TASKS_CORE.md                # Backlog técnico transversal (T-CORE-XX / BUG-CORE-XX)
│   ├── assets/sdd-workflow.svg      # Diagrama visual del flujo de trabajo SDD con IA
│   └── specs/001..017-.../          # Pares spec.md (funcional) + tasks.md (backlog por flujo)
└── Targets/
    ├── FintechHomeKids/             # App host, MainApp, DICompositionRoot, router raíz, push/deeplinks
    ├── FHKCore/
    │   ├── FHKCore/                 # Base: ViewModel protocol, NavigationRouter, inject, FHKAppError, seguridad
    │   └── FHKDesignSystem/         # UI Kit propio: tokens (FHKColor, FHKSpace), componentes, Lotties, fuentes
    ├── FHKDomain/                   # Entidades (*Entity), *Params y contratos Sendable (.test / .preview)
    ├── FHKInfrastructure/           # Repositorios *+Live.swift, FHKAPI.Builder, FHKPath, DTOs, Supabase, Firebase
    └── Features/                    # Features desacopladas (Sources + Resources + Tests + Example App)
        ├── FHKAuth/                 # 001 Login · 002 Register · 003 ForgotPassword · 004 Splash · 005 Language
        ├── FHKHome/                 # 006 Home Dashboard · 007 Profile
        ├── FHKMembers/              # 008 Register Member · 009 Member Detail
        ├── FHKGoals/                # 010 Goals List · 011 Create Goal
        ├── FHKRewards/              # 012 Rewards List · 013 Create Reward · 014 Collect & Golden Ticket
        └── FHKTasks/                # 015 Tasks List · 016 Create Task · 017 Start Timed Task & PIN
```

### Reglas de Aislamiento y Patrón de Presentación

1. **Aislamiento estricto de capas (`IA/CONSTITUTION.md`):**
   - `FHKDomain` no importa `FHKInfrastructure`, `FHKDesignSystem` ni ningún módulo de `Features/*`.
   - Los módulos `Features/*` **no se importan entre sí** ni conocen `FHKInfrastructure`; toda navegación entre pantallas de distintos módulos se resuelve a través de `NavigationRouter<RoutesDestination>` en `FHKCore`.
2. **Tríada por flujo de interfaz:**
   - `<Feature><Flow>Screen.swift`: vista SwiftUI declarativa envuelta en `FHKScreenContainer`, usando componentes y tokens de `FHKDesignSystem` y `#Preview` con `FHKPreview`.
   - `<Feature><Flow>ScreenVM.swift`: `@Observable final class` conformando `FHKCore.ViewModel` (`@MainActor func action(_ action: Action) async`) y resolviendo dependencias vía *struct witnesses* con `FLibInjections` (`inject.<dependencia>`).
   - `<Feature><Flow>ViewState.swift`: `struct` `@MainActor` con el estado tipado de la vista (`enum State: Equatable`) y propiedades localizadas computadas.
3. **Concurrencia y manejo de errores:** Swift 6 estricto (`Sendable`, `async/await`, *typed throws* `throws(FHKAppError)`, cero *force-unwraps* `!` y cero `Combine` en lógica nueva).

---

## 3. Entornos iOS y Contrato Backend REST (FastAPI / OpenAPI)

El backend REST está publicado en Render (más entorno local `main.py`) y expone su contrato OpenAPI en `/api/v1/openapi.json` (alineado con `Targets/FHKInfrastructure/Sources/Network/FHKPath.swift`):

| Entorno | Scheme Xcode / Bundle ID | Despliegue Backend | Base URL | Contrato IA / Docs Humanos |
| :--- | :--- | :--- | :--- | :--- |
| **Development** | `FintechHomeKids-Dev` (`com.fleon.fintechKids.dev`) | Automático desde `develop` | `https://fintechkids-backend-dev.onrender.com` | `/api/v1/openapi.json` · `/docs` · `/redoc` |
| **Stage / QA** | `FintechHomeKids-QA` (`com.fleon.fintechKids.qa`) | Manual desde `develop` | `https://fintechkids-backend-stage.onrender.com` | `/api/v1/openapi.json` · `/docs` · `/redoc` |
| **Production** | `FintechHomeKids-Prod` (`com.fleon.fintechKids`) | Automático desde `main` | `https://fintechkids-backend.onrender.com` | `/api/v1/openapi.json` · `/docs` · `/redoc` |
| **Local** | `FHKEnvironmentType.localhost` | Local (`main.py`) | `http://localhost:8000` | `/api/v1/openapi.json` · `/docs` · `/redoc` |

---

## 4. Puesta en Marcha, Compilación y Tests

> **Importante:** Nunca edites manualmente `.xcodeproj`, `.xcworkspace` ni `Derived/`. Toda la estructura del proyecto se gestiona con **Tuist**.

```bash
# 1. Instalar/resolver dependencias SPM (solo la primera vez o si cambia Tuist/Package.swift)
tuist install

# 2. Generar el proyecto y workspace de Xcode
tuist generate

# 3. Compilar la app en entorno Development desde terminal
xcodebuild build \
  -workspace FintechHomeKids.xcworkspace \
  -scheme FintechHomeKids-Dev \
  -destination 'generic/platform=iOS Simulator'
```

- **Mini-Apps de desarrollo aislado (`Example`):** cada módulo de feature y el Design System cuentan con su propio scheme ejecutable (`FHKDesignSystemExample`, `FHKAuthExample`, `FHKHomeExample`, `FHKMembersExample`, `FHKGoalsExample`, `FHKRewardsExample`, `FHKTasksExample`) para iterar pantallas rápido sin levantar toda la app.
- **Testing unitario (`Swift Testing`):** los tests utilizan el framework moderno `import Testing` (`@Suite`, `@Test`, `#expect`) inyectando dobles deterministas mediante `inject.withOverrides { ... }` y exigiendo **100 % de cobertura sobre caminos de ViewModels y Repositorios** en cada tarea entregada.

---

## 5. Metodología SDD (*Spec-Driven Development*) y Programación con IA

Este proyecto utiliza **Spec-Driven Development (SDD)** como estándar de ingeniería asistida por IA: **ningún código de producción se escribe a ciegas sin una especificación funcional aprobada (`spec.md`) y una tarea técnica atómica (`tasks.md`)**.

> **Manual completo de Prompts y Uso Diario:** Todos los prompts listos para copiar, ejemplos reales por escenario, reglas de ahorro de sesión y la tabla **Semáforo de Consumo de Tokens** se encuentran documentados en **[`IA/PROMPTS_GUIDE.md`](IA/PROMPTS_GUIDE.md)** *(documento exclusivo para desarrolladores humanos, excluido en `.geminiignore` para consumir `0` tokens de IA)*.

### Flujo de Trabajo End-to-End: Del Prompt a la Resolución Final

![Diagrama de Flujo de Trabajo SDD y Skills de IA en FintechHomeKids](IA/assets/sdd-workflow.svg)

### Resumen de las 4 Skills Especializadas (`.agents/skills/`)

Desde el chat de **Xcode Coding Assistant**, basta con invocar cada Skill por su nombre:

1. **`spec-generator` *(Analista Funcional / Producto)*:** entrevista de negocio (1 pregunta por turno, máx. 6), redacción de `spec.md` en formato EARS, inicialización de `tasks.md`, **Auditoría QA (Sección 9)** y registro en `IA/AGENTS.md` sin tocar código Swift.
2. **`tasks-planner` *(Tech Lead / Arquitecto iOS)*:** verifica que la `spec.md` esté `APROBADA`, consulta quirúrgicamente el `openapi.json` si hay endpoints nuevos y genera tareas atómicas `[ ] T-<NNN>-XX` en `tasks.md` (tanto para flujos nuevos como *Gap Analysis* sobre código existente).
3. **`qa-bug-reporter` *(QA Engineer)*:** analiza fallos reportados en lenguaje natural, los cruza contra el `CA` incumplido en `spec.md` y el `Resultado:` de la tarea padre `[x]` en `tasks.md`, y registra `[ ] BUG-<NNN>-XX` exigiendo `@Test` de regresión.
4. **`task-developer-runner` *(Senior iOS Developer)*:** implementa **un único ID** (`T-*` o `BUG-*`), localiza en los 4 idiomas, compila `FintechHomeKids-Dev`, ejecuta **Swift Testing al 100 %** en ViewModels y Repositorios, marca `[x]` con trazabilidad, imprime el reporte de consumo (`CONSUMO TOTAL TOKENS` + `NIVEL DE CONSUMO`) y **se detiene respetando el Doble Candado Git**:
   - **Candado Git #1:** jamás ejecuta `git commit` automáticamente al finalizar una tarea; espera siempre el OK explícito del desarrollador tras revisar los cambios.
   - **Candado Git #2:** al recibir el OK para subir cambios, verifica `git branch --show-current` y vuelve a pedir confirmación explícita de la rama activa antes de ejecutar `git push`.
