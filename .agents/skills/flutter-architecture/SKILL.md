---
name: flutter-architecture
description: Flutter application architecture and clean coding standards based on the official Flutter App Architecture Guide. Use when designing state management, repositories, dependency injection, and separation of concerns.
---

# Flutter Architecture & Clean Code Standard

## 1. Layering Standards
Follow the official Flutter App Architecture standard:
- **Presentation Layer**: Widgets (`ConsumerWidget`, `ConsumerStatefulWidget`) responsible only for rendering UI and dispatching user actions.
- **Business Logic Layer**: State Notifiers (`AsyncNotifier<T>`) managing state transitions and UI-agnostic operations.
- **Data Layer**: Repositories encapsulating network calls (`Dio`) and local storage (`SecureStorageService`).

## 2. State Management (Riverpod)
- **Use `AsyncNotifier<T>`**: Always prefer `AsyncNotifier<T>` over `Notifier<AsyncValue<T>>`.
- **No Unmanaged Microtasks in `build()`**: Never call `Future.microtask()` inside `build()`. Return a `FutureOr<T>` natively from `build()`.
- **Asynchronous Guards**: Wrap mutation operations in `AsyncValue.guard()` to reliably catch errors and stack traces.

## 3. Configuration & Dependency Injection
- **Dart Defines**: Inject API base URLs and environment secrets via compile-time `--dart-define=BASE_URL=...` with secure fallbacks.
- **Single Source of Truth**: Inject repositories and clients via Riverpod `Provider`.
