# AI PDF Reader

A premium AI-powered PDF reader for mobile. Combines the reading experience of Kindle, the document interaction of Adobe Acrobat, and the AI capabilities of NotebookLM and ChatGPT.

## Overview

AI PDF Reader is an offline-first mobile application. All user data stays on the device. Only LLM requests are sent to the selected AI provider. No backend services are required.

## Features

- **Library** - Import, search, sort, filter, and organize PDFs
- **Reader** - Smooth scrolling, zoom, TOC, resume reading, progress tracking
- **AI** - Summarization, explanation, rewriting, translation, quiz generation, flashcards, and interactive chat
- **Notes** - Markdown notes at book and page level
- **Highlights** - Multi-color highlights with export and search
- **Bookmarks** - Named bookmarks with quick navigation
- **Search** - Search across books, notes, highlights, conversations, and PDF contents
- **Analytics** - Reading time, streaks, goals, and statistics
- **Settings** - Theme, reader preferences, AI provider configuration, API keys, and models

## Supported AI Providers

- OpenAI
- Anthropic (Claude)
- Google Gemini
- Groq
- DeepSeek
- Together AI
- OpenRouter
- Custom OpenAI-compatible APIs

## Tech Stack

- Flutter
- Riverpod (state management)
- GoRouter (navigation)
- Isar (local database)
- Dio (HTTP client)
- flutter_secure_storage (encrypted key storage)
- Freezed (immutable models)

## Getting Started

See the [Setup Guide](.docs/SETUP.md) for installation instructions.

## Documentation

All project documentation is in the [.docs/](.docs/) directory:

- [PRD](.docs/PRD.md) - Product Requirements Document
- [Architecture](.docs/ARCHITECTURE.md) - Architecture Guide
- [Implementation](.docs/implementation.md) - Implementation Roadmap
- [Setup](.docs/SETUP.md) - Setup and Installation Guide
- [Contributing](.docs/CONTRIBUTING.md) - Contribution Guide

## License

Private project. All rights reserved.