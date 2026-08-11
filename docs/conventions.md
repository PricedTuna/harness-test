# Convenciones — Bookmark Manager API

> Reglas de estilo para escribir código en este repositorio. Lo que no diga
> este archivo lo decide eslint + prettier (`pnpm lint`, `pnpm format`):
> **singleQuote** y **trailingComma: all**. No pelees contra ellos.

## 1. Naming

| Qué                          | Convención          | Ejemplos                                  |
|------------------------------|---------------------|-------------------------------------------|
| Archivos                     | kebab-case          | `bookmarks.service.ts`                    |
| Clases / interfaces / tipos  | PascalCase          | `BookmarksService`, `CreateBookmarkDto`   |
| Funciones / métodos / vars   | camelCase           | `getBookmarks()`, `categoryId`            |
| Constantes                   | UPPER_SNAKE_CASE    | `JWT_EXPIRES_IN`, `MAX_TAG_LENGTH`        |
| Módulos / Services / Ctrl.   | `<Feature>Plural>`  | `BookmarksModule`, `BookmarksController`  |
| Entidades                    | singular            | `Bookmark`, `Category`, `User`            |
| DTOs                         | `Create/Update<Ent>`| `CreateBookmarkDto`, `UpdateBookmarkDto`  |
| Tests e2e                    | `<feature>.e2e-spec.ts` | `bookmarks.e2e-spec.ts`               |
| Tests unitarios              | `<archivo>.spec.ts` | `bookmarks.service.spec.ts`               |
| Columnas / query params      | camelCase           | `createdAt`, `categoryId`, `search`       |

- Los identificadores de código van en **inglés** (documentación en español).
- Un archivo = una exportación principal del mismo nombre de la clase.
- Los `spec.ts` van **colocados junto al código** que prueban; los `*.e2e-spec.ts`
  siempre en `test/`.

## 2. TypeScript

- Firmas públicas siempre tipadas; nunca inferir tipos "hacia fuera".
- Prohibido `any` sin justificación documentada; preferir `unknown`.
- Nullabilidad explícita: `categoryId: string | null`, nunca campos
  `string` falsamente obligatorios.
- Preferir `readonly` en props que no mutan y `const` por defecto.
- Sin imports ni variables muertas (lo pilla eslint).

## 3. Endpoints

- Recursos en **plural** y kebab-case para palabras compuestas.
- Params y query en camelCase: `GET /bookmarks?categoryId=&tag=&search=`.
- Verbos solo vía método HTTP. Códigos de respuesta:
  - `201` creación · `200` lectura/update · `200/204` delete
  - `400` validación · `401` sin token/credenciales malas
  - `404` recurso inexistente **o ajeno** (nunca `403`: no filtras existencia)
  - `409` conflicto (email duplicado)

## 4. Validación y errores

- DTOs con `class-validator` y `class-transformer` (`@IsEmail`, `@IsUrl`,
  `@MinLength(8)`, etc.). El `ValidationPipe` global rechaza campos extra
  (`forbidNonWhitelisted`).
- Los mensajes de validación van en **inglés** (respuestas de API).
- Lanzar excepciones de `@nestjs/common` con semántica correcta
  (`BadRequestException`, `NotFoundException`, `ConflictException`,
  `UnauthorizedException`). Nunca lanzar errores crudos de infraestructura.
- Nunca exponer stack traces ni detalles internos en la respuesta; el
  `GlobalExceptionFilter` homogeneiza el formato
  `{ statusCode, message, error }`.

## 5. Auth

- JWT en header `Authorization: Bearer <token>`.
- Endpoint protegido → `@UseGuards(JwtAuthGuard)` + `@CurrentUser()` para
  obtener el usuario autenticado. Nunca confiar en un `userId` del body.
- Aislamiento de datos: toda consulta filtra por el `userId` del token;
  recurso de otro usuario = `404`.

## 6. Entidades (TypeORM)

- `id` como **UUID** (`@PrimaryGeneratedColumn('uuid')`).
- Timestamps con `@CreateDateColumn` / `@UpdateDateColumn`
  (`createdAt`, `updatedAt`).
- `password`: `select: false` en la columna + hash con bcrypt/argon2.
  Jamás se loguea ni aparece en respuestas JSON.
- `tags` como array de strings.

## 7. Tests

- `describe` con el nombre de la feature; `it` con frases cortas en inglés
  del comportamiento esperado, p. ej.
  `it('returns 404 when bookmark belongs to another user')`.
- Un test verifica **un resultado concreto** (status + body), no solo que
  no lance excepción.
- e2e: una app Nest real + supertest + DB de test aislada. Nada de mocks
  globales de repositorios.

## 8. Reglas de cierre

- `./init.sh` verde antes de declarar cualquier tarea `done`.
- Sin `console.log` de debug, sin TODOs huérfanos, sin archivos temporales.
- Cada feature con `"sdd": true` deja su trazabilidad
  `R<n> → test` en `progress/impl_<name>.md`.
