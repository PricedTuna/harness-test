# Arquitectura — Bookmark Manager API

> Proyecto **NestJS 11** pequeño. Principio rector: **simplicidad por feature**.
> Un módulo por feature, dependencias en una sola dirección y cero
> sobre-ingeniería. Este archivo es la fuente de verdad para el checkpoint
> C3 de `CHECKPOINTS.md` (`src/` solo contiene lo previsto aquí).

## 1. Flujo de dependencias

```
HTTP → Controller (DTOs) → Service (reglas de negocio) → Repository (TypeORM) → PostgreSQL
```

- **Controller**: solo se ocupa del HTTP. Valida entrada (DTO), delega en el
  Service y mapea respuestas. No contiene lógica de negocio.
- **Service**: toda la regla de negocio. No conoce Express/Nest (no toca
  `req`/`res`).
- **Entity / Repository**: acceso a datos y mapeo de la tabla.

Regla de capas: un Service **nunca** importa el Controller de otro módulo.
Los módulos exponen solo lo que otros pueden usar vía `exports`.

## 2. Estructura de carpetas

```
src/
├── main.ts                      # bootstrap: ValidationPipe global, filters, listen
├── app.module.ts                # importa los 4 módulos
├── common/                      # código compartido, sin lógica de feature
│   ├── decorators/              # @CurrentUser()
│   ├── guards/                  # JwtAuthGuard
│   ├── filters/                 # GlobalExceptionFilter
│   └── pipes/                   # config de validación global
├── auth/
│   ├── auth.module.ts           # @Global() — expone estrategia JWT y guard
│   ├── auth.controller.ts       # POST /auth/register, POST /auth/login
│   ├── auth.service.ts          # hash de password, emisión de JWT
│   ├── entities/user.entity.ts  # entidad User (la posee auth)
│   └── dto/                     # register.dto.ts, login.dto.ts
├── categories/
│   ├── categories.module.ts
│   ├── categories.controller.ts # GET/POST/PATCH/DELETE /categories
│   ├── categories.service.ts
│   ├── entities/category.entity.ts
│   └── dto/                     # create-category.dto.ts, update-category.dto.ts
└── bookmarks/
    ├── bookmarks.module.ts
    ├── bookmarks.controller.ts  # GET/POST /bookmarks, GET/PATCH/DELETE /bookmarks/:id
    ├── bookmarks.service.ts
    ├── entities/bookmark.entity.ts
    └── dto/                     # create-bookmark.dto.ts, update-bookmark.dto.ts

test/
├── jest-e2e.json
├── auth.e2e-spec.ts
├── categories.e2e-spec.ts
└── bookmarks.e2e-spec.ts
```

Solo existen estos módulos: `AuthModule`, `CategoriesModule`, `BookmarksModule`
y la carpeta `common/` (no es módulo). La entidad `User` vive en `auth/`
porque es dominio del auth (registro/login).

## 3. Responsabilidades por módulo

- **AuthModule** — registro, login, estrategia Passport JWT y `JwtAuthGuard`.
  Es `@Global()`: cualquier feature puede usar el guard sin importar el módulo.
- **CategoriesModule** — CRUD de categorías, siempre acotado al usuario
  autenticado (`userId`).
- **BookmarksModule** — CRUD de bookmarks con filtros (`categoryId`, `tag`,
  `search`). Para validar que una `categoryId` es del usuario, registra
  `TypeOrmModule.forFeature([Bookmark, Category])` y consulta el repository
  de `Category` directamente; no acopla a `CategoriesService`.
- **common/** — `JwtAuthGuard`, `@CurrentUser()`, `GlobalExceptionFilter` y
  la configuración del `ValidationPipe`. No depende de ninguna feature.

## 4. Puntos de integración (`main.ts`)

- `ValidationPipe` global con `whitelist: true`, `forbidNonWhitelisted: true`,
  `transform: true`.
- `GlobalExceptionFilter` como único formato de error:
  `{ statusCode, message, error }`.
- `app.listen(process.env.PORT ?? 3000)`.

## 5. Configuración y entorno

- `@nestjs/config` con `.env` + `.env.example` commiteado.
- Variables: `PORT`, `DATABASE_URL`, `JWT_SECRET`, `JWT_EXPIRES_IN`.
- `.env` jamás se commitea (está en `.gitignore`).
- Los tests e2e usan una base de datos aislada vía `.env.test.local`.

## 6. Base de datos

- PostgreSQL + TypeORM (decidido en la feature `project_setup`).
- Migraciones versionadas; corren con un comando documentado en el README.
- Relaciones: `User 1:N Category`, `User 1:N Bookmark`,
  `Category N:1 User`, `Bookmark N:1 Category` (`categoryId` nullable).

## 7. Tests

- **Unitarios** (`*.spec.ts`): colocados junto al código, por módulo.
- **E2E** (`test/*.e2e-spec.ts`): supertest contra la app real y una DB de
  test aislada; un archivo por feature (`auth`, `categories`, `bookmarks`).
- Comandos: `pnpm test`, `pnpm test:e2e`, y `./init.sh` como puerta final.

## 8. Anti-patrones

- ❌ Un controller con lógica de negocio.
- ❌ Un Service que devuelve `res.status(...)` o conoce la request.
- ❌ Features que acceden a la DB de otra feature sin pasar por repository.
- ❌ Módulos con dependencias circulares (A → B → A).
- ❌ `any` sin justificación, `console.log` de debug.
