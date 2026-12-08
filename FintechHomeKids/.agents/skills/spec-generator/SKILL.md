---
name: spec-generator
description: Crea o amplía una especificación funcional SDD (spec.md) en FintechHomeKids a partir de una petición de negocio mediante entrevista guiada de una pregunta por turno (máx. 6), inicializa su tasks.md, ejecuta la Auditoría QA (Sección 9) y consolida su aprobación en IA/AGENTS.md sin tocar código Swift.
---

# Skill: `spec-generator` (FintechHomeKids SDD)

Automatiza de principio a fin la definición funcional de un nuevo requerimiento de negocio bajo **Spec-Driven Development (SDD)** con consumo mínimo de tokens.

## Reglas innegociables

1. **Cero código y cero tecnicismos en `spec.md`:** prohibido leer o editar archivos `.swift` o `Targets/`, y prohibido mencionar en `spec.md` arquitectura, capas (`FHKDomain`, `FHKInfrastructure`), vistas/ViewModels (`*Screen`, `*ScreenVM`), endpoints, DTOs o librerías. Solo el **QUÉ** y el **POR QUÉ** desde la perspectiva del usuario.
2. **Ahorro de tokens:** lee únicamente `IA/CONSTITUTION.md`, `IA/SPECIFICATION.md` y la tabla **Mapa Rápido** de `IA/AGENTS.md` (más las secciones `1–8` de una `spec.md` existente solo si se trata de ampliarla o hay dependencia funcional directa). **Nunca** leas `IA/PROMPTS_GUIDE.md`.
3. **Control Git:** prohibido ejecutar `git commit` o `git push` sin OK explícito posterior del usuario.

---

## Flujo de ejecución paso a paso

### Paso 1 — Clasificar el requerimiento y determinar ruta
Analiza la petición de negocio del usuario contra la tabla de `IA/AGENTS.md`:
- **Flujo o pantalla nueva:** calcula el siguiente número correlativo de 3 dígitos disponible en `IA/specs/` (ej. `018`) y define la ruta `IA/specs/<NNN>-fhk-<modulo>-<flujo>/`.
- **Ampliación de un flujo existente (`001`–`017`):** reutiliza la carpeta `IA/specs/<NNN>-.../` existente y lee únicamente las líneas `1` a `85` (secciones `1–8`) de su `spec.md` actual.
- Si hay duda razonable entre crear una spec nueva o ampliar una existente, inclúyela como la primera pregunta al usuario.

### Paso 2 — Entrevista funcional (DE UNA EN UNA, máximo 6 preguntas)
- Formula **únicamente 1 pregunta clara por turno** (etiquetada `Pregunta X (máx. 6): ...`) y **detente inmediatamente** hasta recibir la respuesta del usuario.
- No hagas preguntas obvias ni técnicas; enfócate solo en vacíos reales sobre:
  1. Permisos y visibilidad por rol (**Padre/Tutor** vs. **Hijo/Menor** vs. no autenticado).
  2. Reglas de negocio, validaciones y unidades (**KidsCoins**, **Tiempo**, **PIN parental de 4 dígitos**, límites).
  3. Comportamiento visible ante errores (datos inválidos, sin conexión, sesión expirada, bloqueo por intentos).
  4. Casos límite (estado vacío, cancelación a mitad del flujo, protección contra doble envío).
  5. Qué queda explícitamente **fuera de alcance** en esta entrega.
- Si con 3 o 4 preguntas ya no quedan ambigüedades clave, pasa directamente al Paso 3 sin rellenar preguntas innecesarias.

### Paso 3 — Generar `spec.md`, inicializar `tasks.md` y abrir Auditoría QA
Al recibir la última respuesta de la entrevista:
1. **Crear o actualizar `IA/specs/<NNN>-fhk-<modulo>-<flujo>/spec.md`** respetando estrictamente las 9 secciones de `IA/SPECIFICATION.md` y redactando todos los criterios `CA-x.y (EARS)` en español (`El sistema debe...`, `Cuando...`, `Mientras...`, `Donde...`, `Si..., entonces...`).
2. **Si es un flujo nuevo (`018+`), crear `IA/specs/<NNN>-fhk-<modulo>-<flujo>/tasks.md`** únicamente con su cabecera limpia (sin añadir tareas técnicas todavía):
   ```markdown
   # Tasks — <NNN> <Módulo>: <Título del flujo>

   - **Spec base:** `IA/specs/<NNN>-fhk-<modulo>-<flujo>/spec.md`
   - **Código objetivo:** `Targets/Features/FHK<Modulo>/Sources/<CarpetaFlujo>/`

   ---

   <!-- Añade aquí tareas (T-<NNN>-01) o bugs (BUG-<NNN>-01). La IA solo ejecutará el ID indicado explícitamente. -->
   ```
3. **Ejecutar la Auditoría QA en la Sección 9 de `spec.md`:**
   - Revisa la spec recién redactada con criterio de QA estricto y lista los hallazgos reales en los 4 bloques (`(1) Ambigüedades restantes`, `(2) Contradicciones entre requisitos`, `(3) Casos límite no cubiertos`, `(4) Conflictos con IA/CONSTITUTION.md`).
   - Marca cada hallazgo pendiente con `[NECESITA ACLARACIÓN]` y deja debajo `RESPUESTA:` **sin proponer soluciones** (`Estado de auditoría QA: PENDIENTE`).
   - Muestra al usuario el resumen de los puntos `[NECESITA ACLARACIÓN]` para que responda en el chat o en el archivo.

### Paso 4 — Consolidar respuestas QA, aprobar y actualizar Mapa Rápido
Cuando el usuario responda los puntos de la Sección 9:
1. Integra todas las decisiones directamente en las secciones `1` a `8` (`RF`, `CA (EARS)`, `Casos límite`, `Fuera de alcance`).
2. En la Sección 9, cambia `[NECESITA ACLARACIÓN]` por `[RESUELTA]` conservando la respuesta y actualiza la cabecera a:
   `> **Estado de auditoría QA:** APROBADA (0 puntos pendientes de aclaración; todas las respuestas han sido consolidadas en las secciones 1..8)`
3. Si se creó una spec nueva (`018+`), añade su fila al final de la tabla **Mapa Rápido `Spec / Tasks ↔ Módulo ↔ Código`** en `IA/AGENTS.md`.
4. Recomienda ejecutar el scheme **`Generate Project`** (`tuist generate`) si se creó una carpeta nueva y **abrir un chat nuevo limpio** para usar `tasks-planner`.
5. Cierra con el bloque de consumo estimado en memoria (`🟢 NORMAL <= 9.500` · `🟡 MEDIO 9.501–15.000` · `🔴 ALTO > 15.000`; desglosando los `.md` leídos y la causa **solo** si es `🔴 ALTO`):
   ```text
   CONSUMO TOTAL TOKENS: ~x.xxx
   NIVEL DE CONSUMO: 🟢 NORMAL
   ```
