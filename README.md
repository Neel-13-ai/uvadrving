# UVA Admin App

Mobile administration application for the UVA Driving Course platform, built with Flutter and Riverpod.

## Architecture

This project is organized using a **Feature-Driven (Feature-First) Architecture** with a centralized `core` module:

```
lib/
├── app.dart                   # Main application configuration & root routing
├── main.dart                  # Application entry point
├── core/                      # Shared infrastructure across features
│   ├── constants/             # Colors, dimensions, and API endpoints
│   ├── network/               # Dio HTTP client, interceptors, error handling
│   ├── storage/               # Secure key-value storage service
│   ├── theme/                 # App design system and ThemeData
│   ├── utils/                 # Validators, URL helpers
│   └── widgets/               # Reusable UI components (buttons, cards, badges)
└── features/                  # Vertical feature slices
    ├── auth/                  # Admin authentication & JWT token management
    ├── dashboard/             # Overview metrics & quick action navigation
    ├── gallery/               # Gallery photo upload, edit, reorder & delete
    ├── pricing/               # Course rates & pricing updates
    └── students/              # Student records, photos & testimonials
```

Each feature follows a 4-tier layer pattern:
- **`data/`**: Repositories for remote API communication
- **`models/`**: Strongly-typed data models and DTOs
- **`presentation/`**: Screens, tabs, modal sheets, and dialogs
- **`providers/`**: Riverpod state management & notifiers

## Getting Started

### Prerequisites
- Flutter SDK `^3.10.4`
- Dart SDK `^3.10.4`

### Installation
```bash
flutter pub get
```

### Running Tests & Linting
```bash
# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test
```

## API Documentation
Refer to [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for full endpoint specifications, data contracts, and authentication details.
