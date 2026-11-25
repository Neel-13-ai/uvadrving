---
name: flutter-form-validation
description: Standards and procedures for robust form handling and input validation in Flutter. Use when building forms, input fields, validators, and user feedback mechanisms.
---

# Flutter Form Validation Standard

## 1. Validation Rules
- **Centralized Validators**: Maintain reusable validators in `Validators` utility class:
  - `requiredField(value, errorMessage)`
  - `positiveNumber(value, errorMessage)`
  - `integerNumber(value, errorMessage)`
- **Immediate Feedback**: Form fields should auto-validate in `AutovalidateMode.onUserInteraction` after initial submit attempt.

## 2. Controller Management
- **Lifecycle**: All `TextEditingController` and `FocusNode` instances must be instantiated in `initState()` and explicitly disposed in `dispose()`.
- **Submit Guard**: Always check `if (!_formKey.currentState!.validate()) return;` before dispatching repository mutations.
