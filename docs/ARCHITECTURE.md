# Architecture

## Pattern

Feature-first Clean Architecture

```
Presentation
↓

Application

↓

Domain

↓

Repository

↓

Datasource

↓

Storage/API
```

---

# State Management

Riverpod

---

# Navigation

GoRouter

---

# Local Storage

Isar

Stores

- Books
- Progress
- Notes
- Highlights
- Bookmarks
- Conversations
- Summaries
- Reading Statistics

---

# Secure Storage

flutter_secure_storage

Stores

- API Keys
- Provider Tokens
- Selected Provider
- Selected Model

---

# Network

Dio

Used only for

- OpenAI
- Gemini
- Anthropic
- Groq
- OpenRouter
- DeepSeek
- Together AI
- Custom OpenAI Compatible APIs

---

# Folder Structure

```
lib/

core/

config/

theme/

utils/

services/

navigation/

database/

shared/

features/

home/

library/

reader/

notes/

bookmarks/

highlights/

chat/

summary/

settings/

search/

providers/

models/

repositories/

main.dart
```

---

# Layer Responsibilities

## Presentation

Widgets

Pages

Riverpod Providers

Controllers

---

## Domain

Entities

Use Cases

Repository Interfaces

---

## Data

Repositories

Models

API Clients

Database

---

## Core

Utilities

Logger

Error Handler

Theme

Constants

Extensions

Helpers

---

# AI Architecture

```
AIProvider

↓

OpenAIProvider

AnthropicProvider

GeminiProvider

GroqProvider

DeepSeekProvider

TogetherProvider

OpenRouterProvider

CustomProvider
```

Every provider implements

- chat()
- summarize()
- explain()
- translate()
- quiz()
- flashcards()

The UI must never depend on provider-specific APIs.

---

# Principles

- SOLID
- DRY
- Composition over inheritance
- Feature-first
- Dependency inversion
- Testable architecture
- Offline-first
note: this is only mobile app . no backend infolved