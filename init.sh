#!/usr/bin/env bash
# init.sh — Verificación e inicialización del entorno (NestJS + pnpm + Jest)
#
# Este script lo ejecuta el agente al COMENZAR una sesión y antes de
# declarar cualquier tarea como `done`. Si falla, la sesión no debe avanzar.
#
# Salida esperada: códigos de salida claros y bloques marcados con [OK]/[FAIL].
#
# Nota: cuando las features añadan PostgreSQL (feature `docker_setup`),
# `pnpm test:e2e` requerirá una base de datos de test levantada.

set -u
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

ok()    { printf "${GREEN}[OK]${NC}    %s\n" "$1"; }
warn()  { printf "${YELLOW}[WARN]${NC}  %s\n" "$1"; }
fail()  { printf "${RED}[FAIL]${NC}  %s\n" "$1"; }

EXIT_CODE=0

echo "── 1. Verificando entorno ─────────────────────────────"

# Node disponible
if ! command -v node >/dev/null 2>&1; then
  fail "node no está instalado"
  exit 1
fi
ok "node -> $(node --version)"

# Versión mínima 20 (requerida por NestJS 11)
NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]')
if [ "$NODE_MAJOR" -lt 20 ]; then
  fail "Se requiere Node >= 20"
  exit 1
fi
ok "Versión de Node compatible"

# pnpm disponible
if ! command -v pnpm >/dev/null 2>&1; then
  fail "pnpm no está instalado (usa Corepack: corepack enable)"
  exit 1
fi
ok "pnpm -> $(pnpm --version)"

# Dependencias instaladas
if [ ! -d "node_modules" ]; then
  fail "node_modules no existe. Ejecuta 'pnpm install' antes de continuar."
  exit 1
fi
ok "node_modules presente"

if [ ! -f "pnpm-lock.yaml" ]; then
  fail "Falta pnpm-lock.yaml. Ejecuta 'pnpm install' para generarlo."
  exit 1
fi
ok "pnpm-lock.yaml presente"

echo ""
echo "── 2. Verificando archivos base del arnés ──────────────"

for f in AGENTS.md feature_list.json progress/current.md docs/architecture.md docs/conventions.md docs/verification.md CHECKPOINTS.md; do
  if [ ! -f "$f" ]; then
    fail "Falta archivo base: $f"
    EXIT_CODE=1
  else
    ok "Existe $f"
  fi
done

echo ""
echo "── 3. Validando feature_list.json y specs ─────────────"

node <<'NODE'
const fs = require('fs');
const path = require('path');
const valid = new Set(['pending', 'spec_ready', 'in_progress', 'done', 'blocked']);
const requiresSpec = new Set(['spec_ready', 'in_progress', 'done']);
let failed = false;

try {
  const raw = JSON.parse(fs.readFileSync('feature_list.json', 'utf8'));
  const features = Array.isArray(raw) ? raw : raw.features;
  if (!Array.isArray(features)) {
    throw new Error('feature_list.json debe ser un array o tener un campo "features"');
  }

  const inProgress = features.filter((f) => f.status === 'in_progress');
  if (inProgress.length > 1) {
    console.log(`[FAIL]  Hay ${inProgress.length} features en in_progress (máximo 1)`);
    failed = true;
  }

  for (const f of features) {
    if (!valid.has(f.status)) {
      console.log(`[FAIL]  Estado inválido en feature ${f.id}: ${f.status}`);
      failed = true;
    }
    if (f.sdd && requiresSpec.has(f.status)) {
      const specDir = path.join('specs', f.name);
      for (const fname of ['requirements.md', 'design.md', 'tasks.md']) {
        if (!fs.existsSync(path.join(specDir, fname))) {
          console.log(`[FAIL]  feature ${f.id} (${f.name}) en ${f.status} sin ${specDir}/${fname}`);
          failed = true;
        }
      }
    }
  }

  if (!failed) {
    console.log(`[OK]    feature_list.json válido (${features.length} features)`);
    console.log(`[OK]    Specs presentes para features sdd con estado no-pending`);
  }
} catch (e) {
  console.log(`[FAIL]  feature_list.json o specs inválidos: ${e.message}`);
  process.exit(1);
}

if (failed) process.exit(1);
NODE

if [ $? -ne 0 ]; then EXIT_CODE=1; fi

echo ""
echo "── 4. Build, lint y tests ─────────────────────────────"

if [ $EXIT_CODE -eq 0 ]; then
  if pnpm build >/dev/null 2>&1; then
    ok "pnpm build"
  else
    fail "pnpm build falló"
    EXIT_CODE=1
  fi

  if pnpm exec eslint "{src,apps,libs,test}/**/*.ts" >/dev/null 2>&1; then
    ok "eslint sin errores"
  else
    fail "eslint reporta errores"
    EXIT_CODE=1
  fi

  if pnpm test --runInBand 2>&1; then
    ok "Tests unitarios pasan"
  else
    fail "Hay tests unitarios rotos"
    EXIT_CODE=1
  fi

  if pnpm test:e2e --runInBand 2>&1; then
    ok "Tests e2e pasan"
  else
    fail "Hay tests e2e rotos"
    EXIT_CODE=1
  fi
else
  warn "Se omiten build/lint/tests por fallos previos."
fi

echo ""
echo "── 5. Resumen ──────────────────────────────────────────"

if [ $EXIT_CODE -eq 0 ]; then
  ok "Entorno listo. Puedes empezar a trabajar."
else
  fail "Entorno NO está listo. Resuelve los errores antes de avanzar."
fi

exit $EXIT_CODE
