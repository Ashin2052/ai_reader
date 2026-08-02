# Contributing

## Getting Started

1. Fork the repository
2. Clone your fork
3. Create a new branch for your feature or bugfix
4. Make your changes
5. Run tests
6. Submit a pull request

## Code Style

- Follow the Dart style guide
- Use feature-first folder structure
- Maintain Clean Architecture patterns
- Write meaningful commit messages
- Add tests for new features

## Architecture Guidelines

### Layer Responsibilities

- **Presentation**: Widgets, Pages, Riverpod Providers, Controllers
- **Domain**: Entities, Use Cases, Repository Interfaces
- **Data**: Repositories, Models, API Clients, Database
- **Core**: Utilities, Logger, Error Handler, Theme, Constants, Extensions, Helpers

### State Management

Use Riverpod for all state management. Do not use provider-specific APIs in the UI layer.

### Navigation

Use GoRouter for all navigation. Define routes in `core/navigation/app_router.dart`.

### AI Provider Abstraction

Every AI provider must implement:

- `chat()`
- `summarize()`
- `explain()`
- `translate()`
- `quiz()`
- `flashcards()`

The UI must never depend on provider-specific APIs.

## Testing

- Write unit tests for use cases and repositories
- Write widget tests for UI components
- Write repository tests for database operations

Run tests with:

```bash
flutter test
```

## Documentation

- Update relevant `.docs/` files when making architectural or feature changes
- Keep PRD, ARCHITECTURE, and implementation.md in sync with the codebase
- Document new features in the implementation roadmap

## Offline-First

The app is offline-first. AI features require network access, but all local data (books, notes, highlights, bookmarks, progress) must work without connectivity.

## Security

- Never hardcode API keys
- Encrypt API keys using flutter_secure_storage
- No backend services - all data stays on the device
- Only LLM requests are sent to the selected AI provider