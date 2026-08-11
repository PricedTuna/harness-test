# Verificación — Cómo demostrar que el trabajo funciona

> Regla de oro: **el agente no dice "funciona", lo demuestra**.
> Toda feature termina con evidencia ejecutable, no con afirmaciones.

## Niveles de verificación

### Nivel 1 — Tests unitarios (obligatorio)

Toda clase o función pública en `src/` tiene al menos un test unitario
(`*.spec.ts`, colocado junto al código que prueba) que:

1. Cubre el camino feliz.
2. Cubre al menos un camino de error si el código puede fallar.

Comando:
```bash
pnpm test
```

### Nivel 2 — Tests e2e de la API (obligatorio para features de API)

Las features que añaden endpoints se verifican con supertest contra la app
Nest real, no contra mocks:

```typescript
// test/auth.e2e-spec.ts
import { Test } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { AppModule } from './../src/app.module';

describe('Auth (e2e)', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const moduleFixture = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();
    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('POST /auth/register responde 201', () => {
    return request(app.getHttpServer())
      .post('/auth/register')
      .send({ email: 'a@b.com', password: 'secret123' })
      .expect(201);
  });
});
```

Comando:
```bash
pnpm test:e2e
```

Los e2e corren contra una base de datos de test aislada
(p. ej. `.env.test.local` apuntando a una PostgreSQL de pruebas),
nunca contra datos reales.

### Nivel 3 — Smoke test manual (opcional pero recomendado)

Antes de cerrar la sesión, levanta la API y golpea un endpoint end-to-end
con datos temporales:

```bash
pnpm start:dev &
sleep 5
curl -s http://localhost:3000/bookmarks \
  -H "Authorization: Bearer $TOKEN"
kill %1
```

### Nivel 4 — Trazabilidad de requirements (obligatorio para features con `"sdd": true`)

Cada `R<n>` de `specs/<name>/requirements.md` debe poder mapearse a al
menos un test concreto en `src/**/*.spec.ts` o `test/*.e2e-spec.ts`.
El reviewer rechaza si falta cobertura.

El implementer documenta el mapa en `progress/impl_<name>.md`:

```markdown
## Trazabilidad
- R1 → `test/auth.e2e-spec.ts` → "registro exitoso"
- R2 → `test/auth.e2e-spec.ts` → "email duplicado"
- R3 → `test/auth.e2e-spec.ts` → "payload inválido"
```

## Anti-patrones (no hacer)

- ❌ "He añadido el endpoint, debería funcionar." → falta test ejecutable.
- ❌ Test que solo verifica que no lanza excepción. → tiene que comprobar
  el resultado concreto (status code y body).
- ❌ Marcar la feature como `done` sin pasar `./init.sh`.

## Verificación final antes de cerrar

```bash
./init.sh           # debe terminar con [OK] Entorno listo
```

Si `./init.sh` está rojo, **no** marques nada como `done`. Anota el bloqueo
en `progress/current.md` con estado `blocked` en `feature_list.json`.
