# SPECIFICATION.md — FintechHomeKids

Guía oficial para **redactar, modificar y auditar especificaciones funcionales (`spec.md`)** en **FintechHomeKids** (`FHK`).

> **Regla de consumo de tokens:** Este documento debe leerse **únicamente** cuando la tarea consista en crear, editar o auditar una `spec.md` (junto con `IA/CONSTITUTION.md`). Durante tareas de **implementación de código, planificación en `tasks.md`, refactorización, corrección de bugs o tests**, la IA **NO** debe cargar este archivo; le basta con `IA/CONSTITUTION.md`, `IA/AGENTS.md`, el `tasks.md` del flujo y las secciones `1` a `8` de su `spec.md`.

---

## 1. Propósito y reglas innegociables

1. **NO escribir código en ningún momento** durante la fase de especificación (ni archivos Swift, ni prototipos técnicos, ni cambios de proyecto).
2. **Solo el QUÉ y el POR QUÉ:** una especificación describe el problema, los actores, las reglas de negocio, el comportamiento esperado, los errores desde la perspectiva del usuario y criterios de aceptación verificables.
3. **Cero detalles técnicos:** queda prohibido mencionar stack tecnológico, arquitectura, capas (`FHKDomain`, `FHKInfrastructure`), nombres de archivos, clases/structs (`*Screen`, `*ScreenVM`, `ViewState`), endpoints, DTOs, bases de datos o librerías. Todo eso pertenece a la fase posterior de **Plan / `tasks.md`**.
4. **La spec manda:** durante la implementación (`IA/CONSTITUTION.md`), no se implementa ningún comportamiento fuera de lo especificado. Ante cualquier ambigüedad o duda abierta (`[NECESITA ACLARACIÓN]`), el trabajo debe detenerse para consultar al usuario.

---

## 2. Organización y granularidad: una spec por flujo

Sí: debe crearse **una especificación independiente por cada flujo funcional acotado**, en lugar de una única especificación gigante para todo un módulo. Esto mantiene el alcance claro, facilita revisar casos límite y permite planificar e implementar de forma incremental.

### Ruta y convención de nombres

Cada carpeta de flujo bajo `IA/specs/` contiene dos archivos complementarios con responsabilidades separadas:

```text
IA/specs/<NNN>-fhk-<modulo>-<flujo>/
├── spec.md    # Especificación funcional pura (QUÉ y POR QUÉ, cero detalles técnicos)
└── tasks.md   # Backlog e historial técnico del flujo (T-<NNN>-XX y BUG-<NNN>-XX)
```

- `<NNN>`: número secuencial de 3 dígitos (`001`, `002`, `003`, ...).
- `<modulo>`: módulo funcional en minúsculas sin el prefijo `FHK` (`auth`, `home`, `members`, `goals`, `rewards`, `tasks`, `core`, `design-system`).
- `<flujo>`: nombre breve y descriptivo del flujo en *kebab-case*.
- *Nota:* durante la creación/auditoría de `spec.md`, `tasks.md` solo se inicializa con su cabecera limpia (sin tareas técnicas hasta que `spec.md` esté `APROBADA`).

| Ejemplo de ruta | Alcance cubierto |
| :--- | :--- |
| `IA/specs/001-fhk-auth-login/spec.md` | Inicio de sesión de usuario existente |
| `IA/specs/002-fhk-tasks-create/spec.md` | Creación de una nueva tarea por parte del padre/tutor |
| `IA/specs/003-fhk-tasks-complete/spec.md` | Realización y validación de tarea con PIN |
| `IA/specs/004-fhk-rewards-collect/spec.md` | Cobro de recompensas hacia ahorros, metas o canje |

### Visibilidad en Xcode con Tuist

Tanto `IA/SPECIFICATION.md` como todos los documentos `.md` bajo `IA/` quedan referenciados automáticamente en el proyecto de Xcode mediante `Project.swift`:

```swift
additionalFiles: [
    .glob(pattern: .relativeToRoot("IA/**/*.md"))
]
```

> **Importante:** al crear una nueva carpeta bajo `IA/specs/` (`spec.md` + `tasks.md`), se debe ejecutar `tuist generate` (o el scheme `Generate Project`) para que el `.xcodeproj` regenerado muestre los nuevos documentos en el árbol del proyecto en Xcode, y registrar la nueva entrada en la tabla **Mapa Rápido `Spec / Tasks ↔ Módulo ↔ Código`** de `IA/AGENTS.md`.

---

## 3. Flujo de trabajo obligatorio para redactar y auditar una spec

Cuando se solicite especificar una nueva funcionalidad o flujo, la IA debe seguir exactamente estos pasos:

1. **Leer el contexto del proyecto:**
   - Leer `IA/CONSTITUTION.md`, `IA/SPECIFICATION.md` e `IA/AGENTS.md` (para revisar el catálogo de specs existentes).
   - Revisar únicamente las specs vecinas en `IA/specs/` que tengan relación directa con el flujo nuevo.
2. **Eliminar ambigüedades mediante preguntas (máximo 6, de UNA en UNA):**
   - Formular **una sola pregunta por turno** y esperar la respuesta del usuario antes de hacer la siguiente.
   - No superar **6 preguntas** en total.
   - Enfocar las preguntas en:
     - Roles y permisos involucrados (p. ej., Padre/Tutor frente a Hijo/Menor).
     - Reglas de negocio y validaciones (límites, monedas como KidsCoins o Tiempo, aprobación parental/PIN).
     - Comportamiento ante errores (datos inválidos, falta de conexión, sesión expirada, permisos denegados).
     - Casos límite (listas vacías, duplicados, interrupción del flujo, doble envío).
     - Qué queda explícitamente **fuera de alcance** del flujo actual o MVP.
3. **Generar el archivo `spec.md` (con su `tasks.md` vacío) y pasar la Auditoría QA:**
   - Con las respuestas recibidas, crear `IA/specs/<NNN>-fhk-<modulo>-<flujo>/spec.md` respetando la estructura obligatoria de la Sección 4 (e inicializar su `tasks.md` con cabecera limpia).
   - Revisar la `spec.md` con criterio de QA profesional y registrar en la sección **9. Clarificaciones y Auditoría QA** una lista numerada dividida en cuatro bloques: **(1) Ambigüedades restantes**, **(2) Contradicciones entre requisitos**, **(3) Casos límite no cubiertos** y **(4) Conflictos con `IA/CONSTITUTION.md`**.
   - En la fase de detección QA solo se detectan hallazgos marcados con `[NECESITA ACLARACIÓN]` y espacio `RESPUESTA:`, **sin proponer soluciones**. Cuando el usuario responda, las decisiones se consolidan en los `RF` / `CA (EARS)` / `Casos límite` de la misma `spec.md`, el punto pasa a `[RESUELTA]` y se coloca en la primera línea de la Sección 9 la cabecera `> **Estado de auditoría QA:** APROBADA (...)` (lo que permite a la IA omitir la lectura del historial de la Sección 9 durante la implementación).

---

## 4. Estructura obligatoria de cada `spec.md`

Todo archivo `IA/specs/<NNN>-fhk-<modulo>-<flujo>/spec.md` debe contener exactamente las siguientes secciones:

```markdown
# <NNN> — <Nombre del módulo y flujo>

## 1. Contexto y objetivo
Descripción breve del problema que resuelve este flujo, el valor que aporta a la familia y por qué es necesario ahora.

## 2. Usuarios
Listado de los roles que interactúan con este flujo (por ejemplo: Padre/Tutor, Hijo/Menor, Usuario no autenticado) y qué puede hacer cada uno.

## 3. Historias de usuario
- **HU-1:** Como [rol], quiero [acción o capacidad] para [beneficio o resultado esperado].
- **HU-2:** Como [rol], quiero [acción o capacidad] para [beneficio o resultado esperado].

## 4. Requisitos funcionales

### RF-1: <Nombre corto del requisito>
Descripción concisa del requisito.
- **CA-1.1 (EARS):** Cuando <evento>, el sistema debe <respuesta>.
- **CA-1.2 (EARS):** Si <condición de error>, entonces el sistema debe <respuesta>.

### RF-2: <Nombre corto del requisito>
...

## 5. Requisitos no funcionales
- **RNF-1 (Localización):** Todos los textos visibles al usuario deben estar disponibles en inglés (base), español, francés e italiano.
- **RNF-2 (Usabilidad y accesibilidad):** ...
- **RNF-3 (Privacidad y seguridad funcional):** ...
- **RNF-4 (Rendimiento percibido):** ...

## 6. Casos límite
- Descripción de escenarios extremos (estado vacío, valores límite, pérdida de conexión, cancelación a mitad del flujo, doble pulsación, cambio de rol/idioma, etc.) y el comportamiento esperado en cada uno.

## 7. Fuera de alcance
- Lista explícita de capacidades o flujos relacionados que NO forman parte de esta especificación.

## 8. Criterios de finalización
- Condiciones concretas y verificables para considerar el flujo terminado desde el punto de vista funcional y de validación.

## 9. Clarificaciones y Auditoría QA

> **Estado de auditoría QA:** `PENDIENTE` | `APROBADA` (cuando es `APROBADA`, todas las respuestas ya están consolidadas en las secciones 1–8 y la IA omite leer el detalle histórico inferior durante la implementación).

### (1) Ambigüedades restantes
1. [NECESITA ACLARACIÓN] <Hallazgo detectado sin proponer solución.>
   RESPUESTA:

### (2) Contradicciones entre requisitos
2. [NECESITA ACLARACIÓN] <Hallazgo detectado sin proponer solución.>
   RESPUESTA:

### (3) Casos límite no cubiertos
3. [NECESITA ACLARACIÓN] <Hallazgo detectado sin proponer solución.>
   RESPUESTA:

### (4) Conflictos con `IA/CONSTITUTION.md`
4. [NECESITA ACLARACIÓN] <Hallazgo detectado sin proponer solución.>
   RESPUESTA:
```

---

## 5. Notación EARS en español para criterios de aceptación

Todos los criterios de aceptación de los requisitos funcionales (`RF-x`) deben redactarse usando **notación EARS** (*Easy Approach to Requirements Syntax*) en español, para evitar ambigüedades y facilitar las pruebas:

| Tipo de patrón | Plantilla en español | Ejemplo aplicado a FintechHomeKids |
| :--- | :--- | :--- |
| **Ubicuo** (siempre activo) | `El sistema debe <respuesta del sistema>.` | `El sistema debe mostrar el saldo actual de KidsCoins con su etiqueta correspondiente.` |
| **Por evento** (disparador) | `Cuando <evento o acción del usuario>, el sistema debe <respuesta del sistema>.` | `Cuando el padre confirma la creación de la tarea con datos válidos, el sistema debe registrarla como disponible para el hijo asignado.` |
| **Por estado** (condición continua) | `Mientras <estado activo>, el sistema debe <respuesta del sistema>.` | `Mientras la tarea esté pendiente de validación parental, el sistema debe impedir que el hijo la cobre nuevamente.` |
| **Opcional** (según rol o ajuste) | `Donde <condición de rol o característica>, el sistema debe <respuesta del sistema>.` | `Donde el perfil activo corresponda a un hijo, el sistema debe ocultar la opción de editar el valor de la recompensa.` |
| **No deseado** (error o anomalía) | `Si <condición de error o falla>, entonces el sistema debe <respuesta del sistema>.` | `Si el PIN parental ingresado es incorrecto, entonces el sistema debe informar el error al usuario y mantener la tarea sin aprobar.` |
| **Complejo** (estado + evento) | `Mientras <estado activo>, cuando <evento>, el sistema debe <respuesta del sistema>.` | `Mientras el envío esté en curso, cuando el usuario pulse nuevamente el botón de guardar, el sistema debe ignorar la pulsación adicional.` |

---

## 6. Checklist antes de aprobar una especificación

Antes de pasar a la fase de **Plan (`tasks.md`)** e implementación, verificar que la `spec.md` cumple con lo siguiente:

- [ ] No contiene código ni referencias a stack, arquitectura, capas, frameworks o nombres de archivos.
- [ ] Está ubicada en `IA/specs/<NNN>-fhk-<modulo>-<flujo>/spec.md` (junto a su `tasks.md` inicializado) y cubre un único flujo bien acotado.
- [ ] Incluye las 9 secciones obligatorias de la plantilla.
- [ ] Todos los `RF-x` tienen criterios de aceptación en notación EARS en español.
- [ ] Se contemplan errores, validaciones, permisos por rol y casos límite.
- [ ] El apartado **Fuera de alcance** delimita claramente qué no se construirá en esta iteración.
- [ ] La sección **9. Clarificaciones y Auditoría QA** fue ejecutada, marca `Estado de auditoría QA: APROBADA` y no quedan puntos `[NECESITA ACLARACIÓN]` sin consolidar en las secciones `1–8`.
- [ ] Se registró la nueva spec en el mapa de `IA/AGENTS.md` y se ejecutó `tuist generate` si se añadieron nuevas carpetas o archivos bajo `IA/specs/`.
