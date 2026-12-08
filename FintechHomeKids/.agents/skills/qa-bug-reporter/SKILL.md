---
name: qa-bug-reporter
description: Actúa como QA Engineer en FintechHomeKids para analizar un reporte de fallo en lenguaje natural, cruzarlo contra su spec.md (CA incumplido) y el historial [x] de tasks.md (tarea padre T-NNN-XX), y registrar un BUG-NNN-XX trazable con test de regresión requerido sin modificar código Swift.
---

# Skill: `qa-bug-reporter` (FintechHomeKids SDD — QA Engineer)

Traduce un reporte de incidencia en lenguaje natural en un ítem `BUG-<NNN>-XX` (o `BUG-CORE-XX`) perfectamente trazado dentro del `tasks.md` del flujo correspondiente, vinculándolo a la tarea donde se construyó y al criterio de aceptación (`CA`) que incumple.

## Reglas innegociables

1. **Solo registro y diagnóstico documental (Cero cambios en código Swift):** prohibido editar archivos `.swift`, `.xcstrings` o archivos de proyecto. Solo puedes escribir en el `tasks.md` del flujo (o en `IA/TASKS_CORE.md` si es un bug transversal, y en `spec.md` únicamente si el usuario aprueba cubrir un vacío funcional detectado).
2. **Ahorro estricto de tokens:**
   - Lee únicamente la tabla **Mapa Rápido** de `IA/AGENTS.md`, el `tasks.md` del flujo afectado y las secciones `1–8` (`start_line: 1, end_line: 85`) de su `spec.md`.
   - Solo inspecciona archivos `.swift` de la carpeta objetivo si en `tasks.md` aún no existe una tarea `[x]` padre cuya línea `Resultado:` indique qué archivos intervienen.
   - **Nunca** leas `IA/SPECIFICATION.md`, `IA/PROMPTS_GUIDE.md` ni specs de otros módulos no implicados.
3. **Control Git:** prohibido ejecutar `git commit` o `git push` sin OK explícito posterior del usuario.

---

## Flujo de ejecución paso a paso

### Paso 1 — Identificar flujo afectado y validar claridad del reporte
1. Cruza la descripción del usuario con el **Mapa Rápido** de `IA/AGENTS.md` para determinar:
   - El flujo `<NNN>-fhk-<modulo>-<flujo>` afectado (o `IA/TASKS_CORE.md` si el fallo pertenece a un componente base de `FHKDesignSystem`, `FHKCore`, `FHKDomain` o `FHKInfrastructure`).
2. **Solo si falta información crítica** para entender el fallo (por ejemplo: rol activo Padre/Tutor vs. Hijo/Menor, paso disparador o comportamiento esperado), formula **1 sola pregunta breve** y espera respuesta. Si el reporte ya es claro, continúa directamente sin preguntar.

### Paso 2 — Cruzar contra `spec.md` (`CA` incumplido) y `tasks.md` (Tarea padre)
1. Lee las secciones `1–8` de `IA/specs/<NNN>-.../spec.md`:
   - Localiza el **`RF-X` y `CA-X.Y (EARS)` exacto** que el fallo está violando.
   - **Detección de vacío en Spec ("Falso Bug"):** si el escenario reportado **no estaba contemplado en ningún `CA` ni en `Casos límite`** de la `spec.md`, avisa explícitamente al usuario: *"Este comportamiento no estaba especificado en `spec.md`; ¿quieres que añada primero el `CA` correspondiente en `spec.md` y luego registre la tarea/bug en `tasks.md`?"* y espera su confirmación.
2. Lee `IA/specs/<NNN>-.../tasks.md`:
   - Calcula el siguiente número correlativo libre **`BUG-<NNN>-<XX>`** (ej. `BUG-006-01`, `BUG-006-02`...) o **`BUG-CORE-<XX>`**.
   - Busca en el historial de tareas completadas (`- [x] **T-<NNN>-XX**`) cuál implementó o modificó esa parte funcional y extrae los archivos listados en su línea `Resultado:` para usarlos en `Alcance técnico`.
   - Si el bug ocurre sobre código legado anterior al uso de `tasks.md` (no hay tarea `[x]` relacionada), usa `Relacionado con: Código base` e inspecciona únicamente los nombres de archivos de la carpeta `Código objetivo` del flujo para rellenar `Alcance técnico` con precisión.

### Paso 3 — Registrar el `BUG-<NNN>-<XX>` en `tasks.md`
Añade el bug al final de `tasks.md` respetando exactamente esta plantilla:

```markdown
- [ ] **BUG-<NNN>-<XX>** *(Relacionado con: `T-<NNN>-<YY>` | Incumple: `CA-X.Y`)*: <Descripción concisa del comportamiento erróneo actual frente al comportamiento esperado>.
  - Alcance técnico: <Archivos `.swift` exactos a revisar y archivo de tests en `FHK<Feature>Tests`>.
  - Detalle: <Qué condición o estado debe corregirse cuidando no romper los demás `CA` del `RF-X`>.
  - Hecho: Fallo corregido cumpliendo `CA-X.Y`, `FintechHomeKids-Dev` compilando sin errores y nuevo `@Test` de regresión con Swift Testing pasando en verde (junto con el 100% de tests del ViewModel/Repositorio afectado).
```

### Paso 4 — Confirmar registro, reportar tokens y detenerse
Muestra al usuario el bloque `BUG-<NNN>-<XX>` registrado (indicando tarea padre y `CA` vinculado), recuérdale que cuando quiera resolverlo solo debe escribir `Usa task-developer-runner BUG-<NNN>-<XX>`, cierra con estas 2 líneas calculadas en memoria (`🟢 NORMAL <= 6.500` · `🟡 MEDIO 6.501–11.000` · `🔴 ALTO > 11.000`; desglosando los `.md`/`.swift` leídos y la causa **solo** si es `🔴 ALTO`) y **detente**:
```text
CONSUMO TOTAL TOKENS: ~x.xxx
NIVEL DE CONSUMO: 🟢 NORMAL
```
