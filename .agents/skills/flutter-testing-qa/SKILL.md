---
name: flutter-testing-qa
description: Standards and best practices for Flutter testing and QA. Use when authoring unit tests, widget tests, model serialization tests, mock repository tests, and executing analyzer verification.
---

# Flutter Testing & QA Standard

## 1. Verification Suite
- **Static Analysis**: Maintain 0 issues on `flutter analyze`.
- **Model Serialization Tests**: Every data model must have round-trip `fromJson` and `toJson` unit tests covering both valid payloads and null optional fields.
- **Utility Tests**: Verify edge cases in URL sanitization, date formatting, and input validators.

## 2. Integration & Mock Testing
- **Repository Mocks**: Use `mocktail` or `mockito` to test repository behavior against HTTP status codes (200, 400, 401, 415, 500) without hitting live servers.
- **Widget Smoke Tests**: Verify that `runApp` boots properly into the authentication tree without throwing uncaught exceptions.
