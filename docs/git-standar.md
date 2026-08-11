# Git Standard

## Branches

- Toda nueva feature inicia con una rama nueva desde `main` (o `develop`, según el flujo del proyecto), con el nombre:
  ```
  feature/<nombre>
  ```
  Ejemplo: `feature/bookmark-create`, `feature/auth-login`

- Si se va a continuar trabajando en una feature ya iniciada, no se crea una rama nueva: se cambia a la rama existente.
  ```
  git checkout feature/<nombre>
  ```

## Commits

- Todos los commits siguen el estándar de [Conventional Commits](https://www.conventionalcommits.org/):
  ```
  <tipo>(<scope opcional>): <descripción>
  ```
  Tipos comunes: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`

  Ejemplos:
  ```
  feat(bookmarks): agregar endpoint POST /bookmarks
  test(auth): cubrir casos de login inválido
  fix(categories): corregir borrado en cascada
  ```

- Se hace un commit al finalizar cada tarea/subagente, no al final de toda la feature. Cada commit debe representar un avance funcional y verificable (tests pasando) de esa tarea puntual.

## Resumen del flujo

1. Nueva feature → crear rama `feature/<nombre>`
2. Continuar feature → `git checkout feature/<nombre>`
3. Cada subagente termina su tarea → commit con Conventional Commits
4. Feature completa → PR hacia la rama base