# **Mobile Book Notes — PKL Onboarding Exercise**

This repository contains the **Mobile Flutter** implementation of the **Book Notes** onboarding exercise for **Section 8 (Tugas Latihan Standar)** of the **PKL Developer Onboarding Guide v1.1** at **PT. Langgeng Sejahtera Kreasi Komputasi (LSKK)**.

The app implements a client-side mocked API using a custom Dio interceptor following the LSKK ResponseEntity<T> API contract, Riverpod state management (AsyncValue<T>), go_router auth guards, and flutter_secure_storage for token persistence.


## **Features Implemented**

- **Authentication (POST /auth/login):** Login screen with validation, token storage in `flutter_secure_storage`, and automatic redirect guards via `go_router`.
- **Book List & Pagination (GET /books?page=&limit=):** Displays paginated books (meta: page, limit, totalPages, totalData, totalDataPerPage) using Riverpod .autoDispose providers handling all 3 AsyncValue states (loading, error, data).
- **Book Detail (GET /books/:id):** Displays detailed book information with 404 handling for missing entries.
- **Add Book (POST /books):** Form to create new book entries with client-side & simulated server 400 array validation error handling, plus cache invalidation (`ref.invalidate`).
- **Error Simulation Controls:** Built-in triggers on the books screen to test 404 (not found), 401 (auto-logout & redirect to /login), and 500 (masked generic user-friendly error message).
- **Custom Branding:** Configured Android launcher icon (`flutter_launcher_icons`), app label (**Mobile Book Notes**), and clean red/white Material 3 theme.

## **Tech Stack**

| Category | Package / Tool | Purpose |
| :--- | :--- | :--- |
| **Framework** | Flutter (Stable) & Dart | Cross-platform mobile UI |
| **State Management** | `flutter_riverpod` | Async server state (AsyncValue) & DI |
| **Networking** | `dio` | Centralized HTTP client & mock/error interceptors |
| **Routing** | `go_router` | Declarative navigation with auth redirect guards |
| **Secure Storage** | `flutter_secure_storage` | Persisting accessToken securely |
| **Data Models** | `freezed` & `json_serializable` | Immutable models & JSON serialization |
| **Icons** | `flutter_launcher_icons` | Android launcher icon generation |

## **Project Structure (Feature-First)**

```text
mobile_book_notes/
├── android/               # Android native config, manifest & launcher icons
├── assets/icon/           # Source app logo (logo.png)
├── env/                   # Environment config (dev.example.json; dev.json is ignored)
├── lib/
│   ├── core/
│   │   ├── network/       # Dio client, MockApiInterceptor, ResponseEntity<T>
│   │   ├── router/        # go_router configuration & auth guards
│   │   └── storage/       # TokenStorage using flutter_secure_storage
│   ├── features/
│   │   ├── auth/          # Auth data, domain, providers & LoginScreen
│   │   └── books/         # Book data, domain, providers & List/Detail/Add screens
│   └── main.dart          # App entrypoint & global ThemeData
└── test/                  # Widget & unit tests
```

## **Mock API Contract & Test Credentials**

All requests are intercepted locally by `MockApiInterceptor` with zero external backend required.

- **Test Email:** intern@lskk.co.id
- **Test Password:** password123

| Endpoint | Method | Description |
| :--- | :--- | :--- |
| /auth/login | POST | Authenticates user and returns accessToken |
| /books?page=&limit= | GET | Returns paginated book list with meta |
| /books/:id | GET | Returns book detail (404 if not found) |
| /books | POST | Creates a new book (400 array message on invalid input) |

## **Getting Started**

### **1. Install Dependencies**

```bash
flutter pub get
```

### **2. Prepare Environment File**

Copy `env/dev.example.json` to `env/dev.json` and adjust values if needed (`env/dev.json` is ignored by Git).

### **3. Run the App**

```bash
flutter run --dart-define-from-file=env/dev.json
```

## **Local Verification Commands**

Run the following commands to verify code formatting, static analysis, and tests:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```