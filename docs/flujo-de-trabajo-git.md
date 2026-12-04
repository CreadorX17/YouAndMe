# Flujo de trabajo con Git

Ramas pequeñas por tema y **muchos commits pequeños**, cada uno con una sola intención.

## Ramas

`main` siempre compila. Todo trabajo va en una rama con prefijo y se integra con `merge --no-ff`
para conservar el historial del tema.

| Prefijo | Uso |
|---|---|
| `feat/` | funcionalidad nueva |
| `fix/` | corrección de un fallo |
| `chore/` | mantenimiento, dependencias, configuración |
| `docs/` | documentación |
| `test/` | pruebas |
| `refactor/` | reorganizar sin cambiar comportamiento |

## Mensajes de commit

Formato `tipo: descripción corta en minúsculas e imperativo` (en inglés), por ejemplo:

```
feat: add mandatory and extra task kinds
fix: avoid duplicate penalties when reopening the app
chore: add go_router dependency
docs: describe penalty guarantees
test: cover penalty forgiveness during pause
```

Un commit = una idea. Si el mensaje necesita "y", probablemente son dos commits.

## Antes de integrar

```powershell
flutter analyze
flutter test
```
