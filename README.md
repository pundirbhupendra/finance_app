# Finance App - Production-Ready Flutter Scaffold

A production-ready, offline-first personal finance application built with Flutter and Supabase, featuring expense tracking and (lend/borrow) management.

## 🏗️ Architecture

This project implements a **clean architecture** approach with:

- **MVVM + Lightweight DDD** for clear separation of concerns
- **Melos monorepo** for scalable package management
- **Offline-first** strategy with local database as source of truth
- **Repository pattern** with local and remote data sources
- **BLoC** for predictable state management
- **Dependency injection** using get_it and injectable

### Project Structure

```
finance_app/
├── lib/
├── packages/
│   ├── core/                 # Core infrastructure (networking, storage, sync)
│   ├── shared_ui/            # Design system and reusable widgets
│   └── features/             # Feature modules (expense,auth)
├── supabase/                 # Database migrations and seed data
└── melos.yaml                # Monorepo configuration
```

## 📦 Packages

### Core Package

Foundation package containing:

- **Networking**: Dio with interceptors (auth, retry, logging, error handling)
- **Storage**: Drift (local SQL database) + flutter_secure_storage (tokens)
- **Sync Engine**: Background sync with conflict resolution
- **Dependency Injection**: get_it + injectable setup
- **Base Classes**: UseCase, Repository, Entity, Failure types

### Shared UI Package

Design system and reusable components:

- **Theme**: Light/dark mode with Material Design 3
- **Colors**: Comprehensive palette with semantic colors
- **Typography**: Inter font family with proper text styles
- **Spacing**: 4px grid system
- **Widgets**: Buttons, inputs, cards, dialogs, loading/error states

### Features Package

Feature modules with MVVM + DDD structure:

- **Expense**: Full CRUD with category management, including receipt scanning in the expense form screen via Gemini AI. The scanner auto-fills amount, date, category, and merchant name/note from receipt images, while the monthly details screen provides spending breakdowns and category.
- **Lend/borrow**: Lend/borrow tracking with status management
- **Auth**: Supabase authentication (to be implemented)

Each feature follows this structure:

```
feature/
├── domain/           # Entities, repositories (interfaces), use cases
├── data/             # DTOs, data sources, repository implementations, mappers
└── presentation/     # BLoC, screens, widgets
```

## 🚀 Getting Started

### Installation

1. **Clone the repository**

2. **Install Melos**

   ```bash
   dart pub global activate melos
   ```

3. **Bootstrap the project**

   ```bash
   melos bootstrap
   ```

   This will install dependencies for all packages.

4. **Configure environment variables**

   Copy `.env.example` to `.env` and fill in your Supabase credentials:

   ```bash
   cp .env.example .env
   ```

   Update the values:

   ```env
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key-here
   ```

5. **Set up Supabase**

   Run the migration in your Supabase project:

   ```bash
   # Copy the contents of supabase/migrations/001_initial_schema.sql
   # and run it in your Supabase SQL editor
   ```

6. **Run code generation**
   ```bash
   melos run codegen
   ```

### Running the App

#### Development

```bash
flutter run --flavor dev -t lib/main_dev.dart
```

#### Staging

```bash
flutter run --flavor staging -t lib/main_staging.dart
```

#### Production

```bash
flutter run --flavor prod -t lib/main_prod.dart
```

#### Using VS Code

Use the provided launch configurations in `.vscode/launch.json`:

- Press F5 and select "Dev", "Staging", or "Prod"

## 🧪 Testing

### Run all tests

```bash
melos run test
```

### Run tests for a specific package

```bash
cd packages/core
flutter test
```

### Run integration tests

```bash
melos run test:integration
```

### Code coverage

```bash
melos run test
# Coverage reports will be generated in coverage/ directory
```

## 🔧 Development Workflow

### Code Generation

Run code generation when you modify:

- Freezed models
- JSON serializable classes
- Injectable dependencies
- Auto route navigation

```bash
# One-time generation
melos run codegen

# Watch mode (auto-regenerate on changes)
melos run codegen:watch
```

### Code Quality

```bash
# Format code
melos run format

# Analyze code
melos run analyze

# Fix formatting issues
melos run format:fix
```

### Clean Build

```bash
# Clean all packages
melos run clean

# Deep clean (removes lock files and .dart_tool)
melos run clean:deep
```

## 🏛️ Architecture Decisions

### Offline-First Strategy

The app uses a **local-first** approach:

1. **Local DB is source of truth**: All reads come from Drift database
2. **Sync queue**: Changes are queued for background sync
3. **Automatic sync**: Triggers on connectivity restore
4. **Conflict resolution**: Last-write-wins (can be customized)

### State Management

**BLoC** was chosen for:

- Predictable state management
- Excellent testability
- Clear separation of business logic
- Strong community support

### Dependency Injection

**get_it + injectable** provides:

- Compile-time safety with code generation
- Easy testing with mockable dependencies
- Lazy and singleton registration
- Environment-based configuration

### Navigation

**auto_route** offers:

- Type-safe navigation
- Deep linking support
- Route guards for authentication
- Code generation for route definitions

## 📱 Features

### MVP Features

- ✅ **Expense Tracking**
  - Create, read, update, delete expenses
  - Category-based organization
  - Date filtering
  - Receipt image support (planned)
  - Offline creation and sync

- 🚧 **lent/borrowed Management** (Planned)
  - Track money lent/borrowed
  - Person-based tracking
  - Status management (pending/settled)
  - Offline support

- 🚧 **Authentication** (Planned)
  - Email + OAuth (Google, Apple)
  - Anonymous user support
  - Upgrade anonymous to authenticated
  - Secure session handling

### Sync Features

- Background sync on connectivity restore
- Retry logic with exponential backoff
- Graceful failure handling
- Sync queue persistence

## 🔐 Security

- **Row Level Security (RLS)**: Supabase policies ensure users only access their data
- **Secure token storage**: flutter_secure_storage for auth tokens
- **Environment-based config**: Separate credentials for dev/staging/prod
- **No hardcoded secrets**: All sensitive data in environment variables

## 🎨 Design System

The app uses a comprehensive design system:

- **Colors**: Primary (Indigo), Secondary (Emerald), Accent (Amber)
- **Typography**: Inter font family with Material Design 3 text styles
- **Spacing**: 4px grid system (xs: 4px, sm: 8px, md: 16px, lg: 24px, xl: 32px)
- **Components**: Consistent, reusable UI components
- **Themes**: Light and dark mode support

## 📊 Database Schema

### Expenses Table

- `id`: UUID (primary key)
- `user_id`: UUID (foreign key to auth.users)
- `amount`: Decimal
- `category`: Text
- `date`: Timestamp
- `note`: Text (optional)
- `receipt_url`: Text (optional)
- `created_at`, `updated_at`: Timestamps
- `is_deleted`, `is_synced`: Booleans

### LendBorrows Table

- `id`: UUID (primary key)
- `user_id`: UUID (foreign key to auth.users)
- `person_name`: Text
- `amount`: Decimal
- `type`: Text (lent/borrowed)
- `status`: Text (pending/settled)
- `date`: Timestamp
- `note`: Text (optional)
- `settled_at`: Timestamp (optional)
- `created_at`, `updated_at`: Timestamps
- `is_deleted`, `is_synced`: Booleans

## 🚢 Deployment

### Building for Release

```bash
# Android APK
flutter build apk --flavor prod -t lib/main_prod.dart

# Android App Bundle
flutter build appbundle --flavor prod -t lib/main_prod.dart

# iOS
flutter build ios --flavor prod -t lib/main_prod.dart
```

### CI/CD

GitHub Actions workflow is configured for:

- Format checking
- Static analysis
- Running tests
- Building APKs for all flavors

## 📝 TODO

- [ ] Implement auto_route navigation
- [ ] Add unit tests for all use cases
- [ ] Add widget tests for UI components
- [ ] Implement LendBorrow feature
- [ ] Implement authentication flow
- [ ] Add receipt image upload
- [ ] Implement data export
- [ ] Add analytics and crashlytics
- [ ] Configure Fastlane for automated releases
- [ ] Add localization support

## 🤝 Contributing

1. Follow the existing code structure
2. Write tests for new features
3. Run `melos run analyze` and `melos run format` before committing
4. Update documentation for significant changes

## 📄 License

This project is licensed under the MIT License.
