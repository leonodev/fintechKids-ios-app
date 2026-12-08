# AGENTS.md — FintechHomeKids

> **Principios innegociables:** Lee siempre `IA/CONSTITUTION.md` junto con este archivo. Las reglas de `IA/CONSTITUTION.md` mandan sobre cualquier decisión técnica o funcional.

## Protocolo de consumo de contexto y Gestión de Tareas (SDD)

1. **No escanees `IA/specs/` a ciegas:** usa el **Mapa `Spec ↔ Módulo ↔ Código`** inferior para ir en un solo paso a `spec.md`, `tasks.md` y la carpeta Swift exacta.
2. **Lectura parcial de `spec.md` aprobadas:** cuando `Estado de auditoría QA` es `APROBADA`, lee `start_line: 1, end_line: 85` (secciones `1` a `8`) y **omite el historial `[RESUELTA]` de la Sección 9** (~45 % de ahorro de tokens).
3. **Separación estricta de documentos:**
   - **NO leas `IA/SPECIFICATION.md`** en tareas de código, planificación de `tasks.md`, bugs o tests (exclusivo para redactar/auditar `spec.md`).
   - **NO leas `IA/PROMPTS_GUIDE.md`** (guía exclusiva para el desarrollador humano).
4. **Reglas obligatorias para `tasks.md` y `IA/TASKS_CORE.md`:**
   - **Ubicación e IDs:** cada flujo tiene su backlog en `IA/specs/<NNN>-fhk-<modulo>-<flujo>/tasks.md` con IDs `T-<NNN>-<XX>` y `BUG-<NNN>-<XX>` (ej. `T-006-01`, `BUG-006-01`). Las tareas transversales (`FHKCore`, `FHKDesignSystem`, `FHKDomain`, `FHKInfrastructure`) viven en `IA/TASKS_CORE.md` (`T-CORE-<XX>`, `BUG-CORE-<XX>`).
   - **Ejecución de UNA sola tarea:** cuando el usuario ordene realizar un ID (ej. *"Vamos a realizar `T-006-01`"*), ejecuta **exclusivamente** ese ítem. **Queda prohibido** ejecutar la siguiente tarea `[ ]` sin instrucción explícita del usuario.
   - **Resolución de Bugs vinculados (`BUG-*`):** todo bug indica `(Relacionado con: T-... | Incumple: CA-...)`. Lee la línea `Resultado:` de esa tarea padre en el mismo `tasks.md` para abrir directamente los archivos Swift implicados sin búsquedas exploratorias, corrige el fallo y añade siempre el `@Test` de regresión correspondiente.
   - **Cierre e historial inmutable (`[ ]` → `[x]`):** nunca borres tareas pasadas. Cambia `- [ ]` a `- [x]` **solo** tras verificar el 100 % de su condición `Hecho:` (compilación limpia + tests en verde + localización `en/es/fr/it`) y añade debajo una única línea concisa de trazabilidad:
     `  - Resultado: Completado (<archivos clave modificados y suite de tests validada>).`

---

## Proyecto y Arquitectura

**FintechHomeKids** (`FHK`) es una app iOS de educación financiera familiar: los padres registran hijos, crean tareas recompensadas con **KidsCoins** o **Tiempo**, definen metas de ahorro y recompensas; los hijos completan tareas y reclaman premios hacia ahorros, metas o canje (incluyendo *Golden Ticket*).

- **Repositorio Git (`origin`):** `https://github.com/leonodev/fintechKids-ios-app.git` (raíz Git en el directorio padre `fintechKids-ios-app/`, workspace iOS en `FintechHomeKids/`).
- **Stack:** iOS `17.0+`, Swift `6.0` (concurrencia estricta, `Sendable`, `@MainActor`, `async/await`, `throws(FHKAppError)`), SwiftUI + `@Observable` (Observation), **Tuist** (`Project.swift`, `Tuist.swift`, `Tuist/Package.swift`, `Tuist/ProjectDescriptionHelpers/`).
- **Inyección de dependencias:** *struct witnesses* con `FLibInjections` (`inject.<dependencia>` con variantes `.live`, `.test` y `.preview`).

### Módulos (`Targets/`)

| Módulo | Ruta | Tipo | Responsabilidad |
| :--- | :--- | :--- | :--- |
| `FintechHomeKids` | `Targets/FintechHomeKids` | App principal | `MainApp`, `FHKAppDelegate`, `DICompositionRoot`, resolver de `RoutesDestination`, deep links y push. |
| `FHKCore` | `Targets/FHKCore/FHKCore` | Static Framework + `Tests` | Protocolo `FHKCore.ViewModel`, `NavigationRouter`, `RoutesDestination`, alias `inject`, `FHKAppError`, `FHKEnvironmentType`, `JailbreakManager`, `CachedData`, wrappers de storage/seguridad/analítica. |
| `FHKDesignSystem` | `Targets/FHKCore/FHKDesignSystem` | Static Framework + `Example` | Componentes UI (`FHKScreenContainer`, `FHKButtonPrimary`, `CardView`, `ToastView`, modales, badges), tokens (`FHKColor`, `FHKSpace`, `FHKSize`), fuentes `PangramSans`, `Lotties`, `FHKPreview`, helpers `.localized`. |
| `FHKDomain` | `Targets/FHKDomain` | Static Framework | Entidades (`*Entity`), parámetros (`*Params`), errores de dominio y contratos de repositorios (`struct` `Sendable` + `.test`/`.preview`). |
| `FHKInfrastructure` | `Targets/FHKInfrastructure` | Static Framework | Implementaciones `*+Live.swift` (cachés en `actor`), `FHKAPI.Builder` (retry + refresh JWT vía `FHKTokenRefresher`), `FHKPath`, DTOs, mappers, `FHKSupabaseAPI` y Firebase. |
| `FHKAuth` | `Targets/Features/FHKAuth` | Feature + `Tests` + `Example` | Splash, Idioma, Login, Registro, Recuperar contraseña (`FHKAuth.xctestplan`). |
| `FHKHome` | `Targets/Features/FHKHome` | Feature + `Tests` + `Example` | Panel principal (Home) y Perfil. |
| `FHKMembers` | `Targets/Features/FHKMembers` | Feature + `Tests` + `Example` | Registro y detalle de miembros. |
| `FHKGoals` | `Targets/Features/FHKGoals` | Feature + `Tests` + `Example` | Listado y creación de metas. |
| `FHKRewards` | `Targets/Features/FHKRewards` | Feature + `Tests` + `Example` | Listado, creación, cobro de recompensas y Golden Ticket. |
| `FHKTasks` | `Targets/Features/FHKTasks` | Feature + `Tests` + `Example` | Listado, creación, cronómetro/inicio de tareas y validación de PIN. |

### Mapa Rápido `Spec / Tasks ↔ Módulo ↔ Código`

Cada carpeta bajo `IA/specs/` contiene `spec.md` (funcional) y `tasks.md` (backlog `T-<ID>-XX` / `BUG-<ID>-XX`). Tareas transversales en `IA/TASKS_CORE.md`.

| ID | Carpeta en `IA/specs/` (`spec.md` y `tasks.md`) | Módulo | Carpeta de Código (`Targets/Features/...`) |
| :--- | :--- | :--- | :--- |
| `001` | `001-fhk-auth-login/` | `FHKAuth` | `FHKAuth/Sources/Login/` (`FHKLoginScreen`) |
| `002` | `002-fhk-auth-register/` | `FHKAuth` | `FHKAuth/Sources/Register/` (`FHKRegisterScreen`) |
| `003` | `003-fhk-auth-forgot-password/` | `FHKAuth` | `FHKAuth/Sources/ForgotPassword/` (`FHKForgotScreen`) |
| `004` | `004-fhk-auth-splash/` | `FHKAuth` | `FHKAuth/Sources/Splash/` (`FHKSplashScreen`) |
| `005` | `005-fhk-auth-language/` | `FHKAuth` | `FHKAuth/Sources/Language/` (`FHKLanguageScreen`) |
| `006` | `006-fhk-home-dashboard/` | `FHKHome` | `FHKHome/Sources/Home/` (`FHKHomeScreen`) |
| `007` | `007-fhk-home-profile/` | `FHKHome` | `FHKHome/Sources/Profile/` (`FHKProfileScreen`) |
| `008` | `008-fhk-members-register/` | `FHKMembers` | `FHKMembers/Sources/Register/` (`FHKRegisterMembersScreen`) |
| `009` | `009-fhk-members-detail/` | `FHKMembers` | `FHKMembers/Sources/Detail/` (`FHKMemberDetailScreen`) |
| `010` | `010-fhk-goals-list/` | `FHKGoals` | `FHKGoals/Sources/List/` (`FHKGoalListScreen`) |
| `011` | `011-fhk-goals-create/` | `FHKGoals` | `FHKGoals/Sources/Create/` (`FHKGoalCreateScreen`) |
| `012` | `012-fhk-rewards-list/` | `FHKRewards` | `FHKRewards/Sources/List/` (`FHKRewardListScreen`) |
| `013` | `013-fhk-rewards-create/` | `FHKRewards` | `FHKRewards/Sources/Create/` (`FHKRewardCreateScreen`) |
| `014` | `014-fhk-rewards-collect/` | `FHKRewards` | `FHKRewards/Sources/Collect/` (`FHKRewardCollectScreen`, `FHKRewardGoldenTicketScreen`) |
| `015` | `015-fhk-tasks-list/` | `FHKTasks` | `FHKTasks/Sources/List/` (`FHKTasksScreen`) |
| `016` | `016-fhk-tasks-create/` | `FHKTasks` | `FHKTasks/Sources/Create/` (`FHKTaskCreateScreen`) |
| `017` | `017-fhk-tasks-start/` | `FHKTasks` | `FHKTasks/Sources/Start/` (`FHKTaskStartScreen`) |

### Dependencias (`Tuist/Package.swift`), Entornos y Contrato Backend REST (FastAPI / OpenAPI)

- **SPM:** `FLib-Injections`, `FLib-Utils`, `FLib-Storage` (`leonodev`); `supabase-swift`; `firebase-ios-sdk` (`Analytics`, `Firestore`, `Crashlytics`, `Messaging`, `RemoteConfig`); backend REST FastAPI (`FHKPath`); `lottie-spm`, `swift-algorithms`, `swift-snapshot-testing`.
- **Entornos iOS (`Configurations/`) y URLs de Contrato Backend (Render + Local):**

| Entorno | Scheme / Bundle ID | Despliegue Backend | Base URL | OpenAPI JSON (fuente para IA) | Docs Humanos (`Swagger` / `ReDoc`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Development** *(por defecto)* | `FintechHomeKids-Dev` (`com.fleon.fintechKids.dev`) | Auto desde rama `develop` | `https://fintechkids-backend-dev.onrender.com` | `/api/v1/openapi.json` | `/docs` · `/redoc` |
| **Stage / QA** | `FintechHomeKids-QA` (`com.fleon.fintechKids.qa`, `releasePentestingSettings`) | Manual desde `develop` en Render | `https://fintechkids-backend-stage.onrender.com` | `/api/v1/openapi.json` | `/docs` · `/redoc` |
| **Production** | `FintechHomeKids-Prod` (`com.fleon.fintechKids`, `releasePentestingSettings`) | Auto desde rama `main` | `https://fintechkids-backend.onrender.com` | `/api/v1/openapi.json` | `/docs` · `/redoc` |
| **Local** (`main.py`) | `FHKEnvironmentType.localhost` | Localhost desarrollador | `http://localhost:8000` | `/api/v1/openapi.json` | `/docs` · `/redoc` |

- **Regla de consulta OpenAPI con ahorro de tokens (solo en tareas de red / `FHKInfrastructure`):**
  1. **Cero llamadas en tareas de UI/VM puro:** solo consulta el backend cuando una tarea requiera crear, auditar o depurar rutas en `Targets/FHKInfrastructure/Sources/Network/FHKPath.swift`, DTOs en `Sources/Dto/` o repositorios `*+Live.swift`.
  2. **Fuente por defecto y filtrado quirúrgico:** usa `https://fintechkids-backend-dev.onrender.com/api/v1/openapi.json` (salvo que el usuario pida explícitamente `localhost:8000`, `stage` o `prod`). **Nunca** vuelques el `openapi.json` completo ni el HTML de `/docs` al contexto: filtra únicamente `paths` y `components.schemas` del endpoint implicado (p. ej. con `python3` o `jq`). Ten en cuenta que en Render el primer request tras inactividad puede tardar unos segundos (*cold start*).
  3. **Prohibido inventar contratos:** todo path, método HTTP, query/header y propiedad de `*RequestDto` / `*ResponseDto` debe coincidir exactamente con `openapi.json`. Si un endpoint requerido por una `spec.md` aún no figura en `dev`, detente y avisa al usuario.

---

## Convenciones Técnicas de Implementación

- **Tríada por flujo UI (4 espacios de indentación, prefijo `FHK`):**
  - `<Feature><Flow>Screen.swift`: `View` declarativa con `@State private var viewModel`, `@Router private var router: NavigationRouter<RoutesDestination>`, `.observeLanguage()` y contenedor `FHKScreenContainer`. Previews envueltas en `FHKPreview { ... }` (y `.withPreviewRouter()` si navegan).
  - `<Feature><Flow>ScreenVM.swift`: `@Observable final class ...: FHKCore.ViewModel` con `enum Action: Equatable`, `@MainActor func action(_ action: Action) async` y dependencias vía propiedades computadas `inject.<dependencia>`.
  - `<Feature><Flow>ViewState.swift`: `@MainActor public struct ...ViewState` con `enum State: Equatable`, estado de formulario/lista y textos localizados computados.
- **Repositorios y Red:**
  - Contratos en `FHKDomain`: `struct` `Sendable` con closures `@Sendable (...) async throws(FHKAppError) -> ...` registrados en `extension DependenciesInjection` (`get(..., preview: .preview, testing: .test)`).
  - Implementaciones en `FHKInfrastructure/Sources/Implements/*+Live.swift` registradas en `DICompositionRoot.configure()`, usando `FHKAPI.Builder().setPath(...).setMethod(...).build().execute()`.
- **Localización:** `Resources/Localizable.xcstrings` por módulo (`en` base, `es`, `fr`, `it`), claves `snake_case` en inglés resueltas con `.localized`, `.localizedWithParams(...)` o `.localized(.module)` (`LOCALIZED_STRING_CATALOG_GENERATE_SYMBOLS = YES`, `ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS = YES`).
- **Restricción adicional de código legado:** no eliminar código comentado pendiente de refactor (p. ej. en `FHKRewardCollectScreen` / `FHKRewardCollectScreenVM`) salvo instrucción expresa.

---

## Comandos y Validación al Cerrar Tarea

- **Tuist (si se añadieron, movieron o borraron archivos/targets/specs):** `tuist install` (solo si cambió `Tuist/Package.swift`) y `tuist generate` (o scheme `Generate Project` en Xcode).
- **Compilación:** en Xcode usar herramientas MCP (`XcodeRefreshCodeIssuesInFile` para diagnóstico rápido y `BuildProject` sobre el scheme `FintechHomeKids-Dev` o `FHK<Feature>Example`). Por CLI: `xcodebuild build -workspace FintechHomeKids.xcworkspace -scheme FintechHomeKids-Dev -destination 'generic/platform=iOS Simulator'`.
- **Tests (Swift Testing):** usar `import Testing` (`@Suite`, `@Test`, `#expect`, `.tags(...)`), `CallTracker` e `inject.withOverrides { ... }`. Ejecutar con `RunSomeTests` / `RunAllTests` (referencia activa: scheme `FHKAuth` con `Targets/Features/FHKAuth/FHKAuth.xctestplan`; los targets `FHKHomeTests`, `FHKMembersTests`, `FHKGoalsTests`, `FHKRewardsTests` y `FHKTasksTests` están listos para poblar con Swift Testing).
- **Checklist final:** (1) `tuist generate` si cambió estructura de archivos, (2) compilación limpia sin warnings/errores nuevos, (3) tests del módulo en verde, (4) claves nuevas en `Localizable.xcstrings` para `en`, `es`, `fr`, `it`, (5) si la orden vino de un `tasks.md`, marcar `[x]` + línea `Resultado:` únicamente sobre el ID ejecutado, (6) **doble candado Git:** jamás hacer `git commit` sin OK humano previo, y al recibir OK para subir cambios, consultar `git branch --show-current` y volver a pedir confirmación explícita indicando el nombre de la rama actual antes de hacer `git push origin <rama>`, y (7) cerrar con `CONSUMO TOTAL TOKENS: ~x.xxx` + `NIVEL DE CONSUMO: 🟢 NORMAL | 🟡 MEDIO | 🔴 ALTO` (desglosando los `.md`/`.swift` leídos y la causa **solo** cuando sea `🔴 ALTO`).
