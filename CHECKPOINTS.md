# CHECKPOINTS — Evaluación del estado final

> En sistemas multi-agente no se evalúa el camino, se evalúa el destino.
> Estos son los checkpoints objetivos que un juez (humano o IA) puede usar
> para decidir si el proyecto está sano.

## C1 — El arnés está completo

- [x] Existen los 4 archivos base: `AGENTS.md`, `init.sh`, `feature_list.json`,
      `progress/current.md`.
- [x] Existen los 3 docs: `docs/architecture.md`, `docs/conventions.md`,
      `docs/verification.md`.
- [x] `./init.sh` termina con exit code 0.

## C2 — El estado es coherente

- [x] Como mucho una feature en `in_progress` en `feature_list.json`.
- [x] Toda feature `done` tiene tests asociados que pasan
      (`pnpm test` / `pnpm test:e2e`).
- [x] `progress/current.md` está vacío o describe la sesión activa
      (no contiene basura de sesiones anteriores).

## C3 — El código respeta la arquitectura

- [x] `src/` solo contiene los módulos previstos en `docs/architecture.md`.
- [x] Las dependencias están declaradas en `package.json` y bloqueadas en
      `pnpm-lock.yaml`; `node_modules/`, `dist/` y `coverage/` están en
      `.gitignore`.
- [x] No hay `console.log()` sueltos para debug, ni TODOs sin contexto.

## C4 — La verificación es real

- [x] Cada módulo de `src/` tiene al menos un test unitario `*.spec.ts`
      colocado junto al código que prueba.
- [x] Las features de API tienen al menos un test e2e `*.e2e-spec.ts` en
      `test/` que ejercita la app real con supertest (no mocks globales).
- [x] `pnpm test` y `pnpm test:e2e` muestran > 0 tests y todos verdes.

## C5 — La sesión se cerró bien

- [x] No hay archivos sin trackear sospechosos (`*.tmp`, `dist/`,
      `coverage/`, `.env` fuera del `.gitignore`).
- [x] `progress/history.md` tiene una entrada por la última sesión.
- [x] La última feature trabajada está reflejada en su estado correcto.

## C6 — Spec Driven Development

- [x] Toda feature con `"sdd": true` en estado `spec_ready`, `in_progress`
      o `done` tiene su carpeta `specs/<name>/` con los 3 archivos:
      `requirements.md`, `design.md`, `tasks.md`.
- [x] `requirements.md` usa EARS estricto (ver `docs/specs.md`).
- [x] Toda feature `done` con `"sdd": true` tiene todas sus tasks marcadas
      `[x]` en `tasks.md`.
- [x] Cada `R<n>` de `requirements.md` está cubierto por al menos un test
      concreto en `src/**/*.spec.ts` o `test/*.e2e-spec.ts`.

---

**Cómo usar este archivo:** un agente revisor (`.opencode/agent/reviewer.md`)
recorre cada checkbox, marca `[x]` o `[ ]`, y rechaza el cierre de sesión
si quedan boxes vacíos en C1-C6.
