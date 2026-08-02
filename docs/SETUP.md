# Setup Guide

## Prerequisites

- Flutter SDK (3.12+)
- Dart SDK (3.12+)
- Android Studio or Xcode (for mobile development)
- A code editor (VS Code recommended)

## Installation

1. Clone the repository
2. Navigate to the project directory
3. Install dependencies:

```bash
flutter pub get
```

4. Generate database code (Isar Community):

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Running the App

### Android

```bash
flutter run
```

### iOS

```bash
flutter run
```

### Web

```bash
flutter run -d chrome
```

## Configuration

### AI Provider Setup

1. Open the app and navigate to Settings > AI
2. Select your preferred AI provider
3. Enter your API key (stored securely using flutter_secure_storage)
4. Select your preferred model

### Supported AI Providers

- OpenAI
- Anthropic (Claude)
- Google Gemini
- Groq
- DeepSeek
- Together AI
- OpenRouter
- Custom OpenAI-compatible APIs

## Project Structure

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
  analytics/
models/
repositories/
providers/
main.dart
```

## Database

Isar is used for local storage. The following stores are configured:

- Books
- Reading Progress
- Notes
- Highlights
- Bookmarks
- Conversations
- Reading Statistics

## Key Dependencies

| Package | Purpose |
|---|---|
| flutter_riverpod | State management |
| go_router | Navigation |
| isar_community | Local database |
| dio | HTTP client |
| freezed_annotation | Immutable models |
| flutter_secure_storage | Secure key storage |
| path_provider | File system access |
| file_picker | Local PDF import |
| pdfrx | Local PDF rendering |
| flutter_secure_storage | Encrypted AI configuration |
