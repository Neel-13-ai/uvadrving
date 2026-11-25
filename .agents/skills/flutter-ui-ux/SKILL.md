---
name: flutter-ui-ux
description: Best practices, guidelines, and review standards for Flutter UI and UX design. Use when auditing, designing, or implementing widgets, screens, responsive layouts, design tokens, shimmer loading, and accessible touch targets.
---

# Flutter UI/UX Design & Review Standard

## 1. Widget Structure & Lifecycle
- **Never instantiate heavy subtrees in `build()`**: Screens must cache page lists in `initState()` to prevent element destruction on Hot Reload.
- **Maintain scroll state**: Use `IndexedStack` or `AutomaticKeepAliveClientMixin` when maintaining tab scroll positions.
- **Responsive Layouts**: Use `MediaQuery`, `LayoutBuilder`, or fixed constraint boxes (`ConstrainedBox(constraints: BoxConstraints(maxWidth: ...))`) for forms and dialogs.

## 2. Feedback & Affordance
- **Loading Indicators**: Replace full-screen spinners with localized `ShimmerBox` placeholders for lists and cards.
- **SnackBars**: Always use floating SnackBars (`behavior: SnackBarBehavior.floating`) with meaningful status icons and color coding (green for success, red for errors).
- **Destructive Actions**: Always guard destructive actions (e.g. deletion) behind modal `ConfirmationDialog`.
- **Backend Limitations**: Never provide an active interactive control (such as a photo picker) if the backend API does not support that operation. Explicitly inform the user.
