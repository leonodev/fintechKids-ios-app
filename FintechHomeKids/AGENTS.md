# AGENTS.md — FintechHomeKids (Context Router)

Este repositorio (`https://github.com/leonodev/fintechKids-ios-app.git`, remote `origin`) sigue **Spec-Driven Development (SDD)**. Toda la documentación normativa vive en `IA/`.

> **PROTOCOLO DE DOBLE CANDADO GIT (`COMMIT` Y `PUSH`):**
> 1. **Cero commits automáticos:** Queda **TERMINANTEMENTE PROHIBIDO** ejecutar `git commit`, `git commit --amend` o `git push` al finalizar cualquier tarea, bug, planificación o fix. Detente siempre y espera el **OK explícito** del desarrollador humano en un mensaje posterior.
> 2. **Reconfirmación obligatoria de rama antes de `git push`:** Cuando el desarrollador te dé el OK para subir cambios, **NO ejecutes `git push` directamente**; primero verifica la rama activa (`git branch --show-current`) y **pregúntale de nuevo explícitamente**: *"¿Confirmas que deseas subir (`git push`) estos cambios a la rama actual `<rama_actual>` en `origin` (`https://github.com/leonodev/fintechKids-ios-app.git`)?"*. Solo ejecuta el `git push` tras recibir ese segundo OK (recuerda que `develop` y `main` disparan despliegues automáticos).

## Protocolo obligatorio de carga de contexto (Ahorro de tokens)

Carga **únicamente** los documentos necesarios según el tipo de solicitud (evita lecturas exploratorias masivas):

| Tipo de tarea | Qué leer antes de actuar | Qué NO leer (ahorro de tokens) |
| :--- | :--- | :--- |
| **Ejecutar una tarea o bug (`T-<NNN>-XX`, `BUG-<NNN>-XX`, `T-CORE-XX`)** | 1. `IA/CONSTITUTION.md` + `IA/AGENTS.md`<br>2. El `tasks.md` correspondiente (`IA/specs/<NNN>-.../tasks.md` o `IA/TASKS_CORE.md`)<br>3. Secciones `1–8` de `IA/specs/<NNN>-.../spec.md` (`end_line: 85` si la sección 9 marca `APROBADA`)<br>4. Si es un `BUG-*`, revisa la línea `Resultado:` de su tarea padre (`T-*`) para ir directo a los archivos `.swift` | - **PROHIBIDO** ejecutar otra tarea `[ ]` distinta al ID indicado<br>- **NO** leer `IA/SPECIFICATION.md`, `IA/PROMPTS_GUIDE.md` ni otros `tasks.md`/`spec.md` |
| **Planificar / Generar backlog en `tasks.md` desde una Spec** | 1. `IA/CONSTITUTION.md` + `IA/AGENTS.md`<br>2. Secciones `1–8` de la `spec.md` objetivo + su `tasks.md` + archivos `.swift` del módulo si es auditoría de brechas | - **NO** modificar código `.swift` mientras solo se planifican tareas<br>- **NO** leer `IA/SPECIFICATION.md` ni `IA/PROMPTS_GUIDE.md` |
| **Crear / Editar / Auditar QA de una `spec.md`** | 1. `IA/CONSTITUTION.md` + `IA/SPECIFICATION.md`<br>2. Specs vecinas en `IA/specs/` solo si hay dependencia funcional directa | - **NO** leer archivos `.swift`, `Targets/` ni `IA/PROMPTS_GUIDE.md` |
| **Fix puntual (compilación, UI menor, duda técnica aislada)** | 1. `IA/CONSTITUTION.md` + el archivo `.swift` afectado | - **NO** escanear `IA/specs/` completo ni `IA/SPECIFICATION.md` |

## Reporte obligatorio de consumo al finalizar cada respuesta de trabajo

Al cerrar cualquier entrega, estima en memoria (`1 token ≈ 4 caracteres`, **prohibido ejecutar comandos solo para contar**) e imprime **únicamente** estas 2 líneas al final:

```text
CONSUMO TOTAL TOKENS: ~x.xxx
NIVEL DE CONSUMO: 🟢 NORMAL | 🟡 MEDIO | 🔴 ALTO
```

- **Umbrales:** Fix puntual / reporte bug (`🟢 <= 6.500` · `🟡 6.501–11.000` · `🔴 > 11.000`) | Spec / Planificación (`🟢 <= 12.500` · `🟡 12.501–20.000` · `🔴 > 20.000`) | Ejecución tarea/bug con tests (`🟢 <= 15.000` · `🟡 15.001–25.000` · `🔴 > 25.000`).
- **Solo si el nivel es `🔴 ALTO`:** añade justo debajo `DESGLOSE CAUSA ALTO CONSUMO:` listando qué `.md` y `.swift` se leyeron, cuántas llamadas/reintentos se hicieron y por qué subió el consumo. En `🟢 NORMAL` y `🟡 MEDIO` **no añadas ningún desglose**.
