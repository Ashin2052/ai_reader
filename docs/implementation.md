# Implementation Roadmap

## Phase 1

Project Setup

- Flutter
- Material 3
- Riverpod
- GoRouter
- Isar
- Dio
- Freezed
- Logger

Deliverables

- Folder structure
- Navigation
- Theme
- Dependency injection

---

## Phase 2

Database

Implement

- Books
- Reading Progress
- Notes
- Highlights
- Bookmarks
- AI Conversations
- Reading Statistics

---

## Phase 3

Library

Features

- Import PDF
- Grid/List
- Search
- Sort
- Filter
- Favorites
- Collections

Implemented in the current baseline:

- PDF import with local metadata persistence
- Search by title
- Sort by title or recently added
- Favorites filter and toggle
- Delete with confirmation
- Open imported documents and resume saved progress

---

## Phase 4

Reader

Features

- PDF Viewer
- Resume Reading
- Search
- Zoom
- Outline
- TOC
- Reading Progress

Implemented in the current baseline:

- Local PDF rendering with page restoration
- Page-change progress persistence
- PDF load error and retry state
- Stored page-count metadata

---

## Phase 5

Bookmarks

- Create
- Delete
- Rename
- Jump

Implemented in the current baseline:

- Create named bookmarks for a selected document/page
- Delete bookmarks and jump back into the reader

---

## Phase 6

Highlights

- Multi-color
- Notes
- Export

Implemented in the current baseline:

- Create color-coded highlights with optional notes
- Delete highlights and jump back into the reader

---

## Phase 7

Notes

- Markdown
- Rich text
- Search
- Export

Implemented in the current baseline:

- Create, edit, list, and delete local Markdown notes

---

## Phase 8

AI Foundation

- AIProvider abstraction
- Multi-provider support
- API key management
- Model management

Implemented in the current baseline:

- Provider-neutral AI message and capability contract
- OpenAI-compatible Dio client for OpenAI, Groq, DeepSeek, OpenRouter, Together AI, and custom endpoints
- Encrypted local storage for provider, model, endpoint, and API key settings

---

## Phase 9

AI Features

- Whole document summary
- Page summary
- Selected text summary
- Explain
- Rewrite
- Translate
- Quiz
- Flashcards

---

## Phase 10

AI Chat

NotebookLM-style chat

Features

- Persistent conversations
- Markdown
- Code blocks
- References
- Page citations

Implemented in the current baseline:

- Interactive chat composer with local conversation state
- Provider configuration and actionable network/configuration errors

---

## Phase 11

Search

Search

- Books
- Notes
- Highlights
- Conversations
- PDF Contents

---

## Phase 12

Analytics

Track

- Reading Time
- Reading Streak
- Books Finished
- Reading Goal

---

## Phase 13

Settings

- Theme
- Reader
- AI
- Providers
- API Keys
- Models

---

## Phase 14

Export

Export

- Notes
- Highlights
- Summaries
- Markdown
- TXT
- PDF

---

## Phase 15

Performance

Optimize

- Lazy loading
- Memory
- Provider rebuilds
- Thumbnail caching
- Startup time

---

## Phase 16

Testing

Generate

- Unit Tests
- Widget Tests
- Repository Tests

---

## Phase 17

Documentation

Generate

- README
- Setup Guide
- Architecture Guide
- Contribution Guide

note: this is only mobile app . no backend infolved
