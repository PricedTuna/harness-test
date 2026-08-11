# Harness de prueba — Multi-agente con SDD

> ⚠️ **Proyecto de prueba.** Esto es un *harness* (arnés) experimental creado
> para probar un flujo de trabajo multi-agente con **Spec Driven Development
> (SDD)**. No es un proyecto de producción: hay muchas cosas que podrían
> mejorarse y optimizarse. Su objetivo es ser una **base sencilla de leer y
> entender**.

## ¿Qué es esto?

Es un repositorio de **orquestación de agentes**, no una aplicación terminada.
Define cómo un agente líder descompone trabajo, cómo un *spec author* redacta
specs, cómo un *implementer* escribe código y cómo un *reviewer* aprueba o
rechaza, todo bajo un flujo con **puerta de aprobación humana**:

```
pending → [spec_author] → spec_ready → ⏸ HUMANO → in_progress → [implementer → reviewer] → done
```

Como ejercicio de prueba, la "app" que sirve de ejemplo es una API de
bookmarks (**NestJS + TypeORM + PostgreSQL**), descrita en `feature_list.json`
pero cuyo código aún no existe en el repo. El harness primero — el producto
después.

## ¿Para qué sirve (objetivo)?

1. **Probar el flujo SDD** con agentes: escribir specs antes de código,
   detenerse hasta la aprobación humana y no marcar nada como `done` sin
   pruebas verdes.
2. **Servir de plantilla base**: ser lo suficientemente simple para que
   cualquier agente (o humano) lo lea y entienda en minutos.
3. **Demostrar trazabilidad**: cada requirement (`R<n>`) tiene que poder
   mapearse a un test concreto. Nada de "debería funcionar".

## Estructura del repositorio

```
harness-test/
├── README.md                  # ← este archivo
├── AGENTS.md                  # Punto de entrada para agentes (mapa del repo)
├── init.sh                    # Verificación del entorno (exit code 0 = todo listo)
├── feature_list.json          # Lista de features con estado (pending → done)
├── CHECKPOINTS.md             # Criterios objetivos de "estado final correcto"
├── docs/
│   ├── architecture.md        # Arquitectura de la app de ejemplo (Bookmark API)
│   ├── conventions.md         # Reglas de estilo y naming
│   ├── specs.md               # Proceso SDD: EARS, los 3 archivos, puerta humana
│   ├── verification.md        # Cómo demostrar que el trabajo funciona
│   └── git-standar.md         # Branches (feature/<nombre>) y Conventional Commits
├── specs/<feature>/           # requirements.md + design.md + tasks.md (por feature SDD)
├── progress/
│   ├── current.md             # Estado de la sesión actual (bitácora en vivo)
│   └── history.md             # Bitácora append-only de sesiones pasadas
├── .opencode/
│   ├── agent/                 # Definiciones de los 4 agentes
│   │   ├── leader.md          #   Orquestador (nunca implementa)
│   │   ├── spec_author.md     #   Redacta specs (nunca escribe código)
│   │   ├── implementer.md     #   Implementa UNA feature según su spec
│   │   └── reviewer.md        #   Aprueba o rechaza (nunca edita código)
│   └── package.json           # Dependencias del plugin de opencode
└── src/ + tests/              # ← Código de la app (aún no existe; lo crea el flujo)
```

## Cómo funciona el flujo

1. El agente **leader** lee `AGENTS.md`, ejecuta `./init.sh` y detecta la
   primera feature `pending` con `"sdd": true` en `feature_list.json`.
2. Lanza al **spec_author**, que crea `specs/<feature>/` con los 3 archivos
   (`requirements.md` en notación EARS, `design.md` con decisiones técnicas y
   `tasks.md` como checklist ejecutable) y marca la feature como `spec_ready`.
3. **⏸ El flujo se detiene.** Un humano revisa el spec y lo aprueba (o pide
   cambios). Sin aprobación humana no se toca código.
4. El **implementer** ejecuta las tasks una a una, siempre acompañando el
   código con sus tests.
5. El **reviewer** verifica trazabilidad `R<n> ↔ test`, que todas las tasks
   estén `[x]`, y ejecuta `./init.sh`. Solo entonces la feature pasa a `done`.

Reglas duras: una sola feature a la vez, trabajar siempre en una rama
`feature/<nombre>` (nunca en `main`), y ningún `done` sin pruebas verdes.

## Cómo empezar

Este harness es agnóstico de la app subyacente, pero para la app de ejemplo
los requisitos son **Node ≥ 20** y **pnpm** (Corepack). Verificación completa:

```bash
./init.sh
```

El script valida el entorno, los archivos base del arnés, la coherencia de
`feature_list.json` y corre build + lint + tests. Si termina con
`[OK] Entorno listo.` (exit code 0), se puede empezar a trabajar.

> Nota: cuando la app de ejemplo avance hasta la feature `docker_setup`,
> los tests e2e requerirán una PostgreSQL de test levantada.

## La parte que es "de prueba" (lo que se puede mejorar)

Esto es un harness de demostración, así que se aceptan y esperan
imperfecciones. Entre las cosas que se podrían optimizar en una versión
"real":

- **Sin app implementada**: `src/` y `tests/` no existen. El harness es el
  producto real de momento; la Bookmark API es solo el vehículo de ejemplo.
- **Procesos manuales**: la puerta de aprobación humana, la creación de ramas
  y los commits dependen del líder/humano; todo es automatizable.
- **`init.sh` acoplado a pnpm/NestJS**: asume Node ≥ 20 y pnpm. Un harness
  genérico haría la verificación configurable por proyecto.
- **Convenciones en español**: los docs están en español mientras el código
  va en inglés (decisiones tomadas, pero podrían unificarse).
- **Sin CI**: no hay GitHub Actions ni gate de PR; los checkpoints se validan
  manualmente.
- **Trazabilidad aún manual**: el mapa `R<n> → test` se escribe a mano en
  `progress/impl_<name>.md`; se podría generar automáticamente.
- **Sin logs ni métricas**: no se mide cuánto tarda cada fase ni el acierto
  de los specs frente al resultado final.

Aun así, el objetivo se cumple: **es una base legible** para iterar.

## Documentación relacionada

- [AGENTS.md](./AGENTS.md) — mapa de entrada para agentes.
- [docs/specs.md](./docs/specs.md) — el proceso SDD en detalle.
- [docs/architecture.md](./docs/architecture.md) — arquitectura de la app de ejemplo.
- [CHECKPOINTS.md](./CHECKPOINTS.md) — cómo saber si el proyecto está sano.

---

*Creado como experimento: probar si un grupo de agentes puede construir una
app siguiendo SDD con supervisión humana mínima.*
