# Inter City Mob - Modular File Structure

This Flutter project follows a modular, feature-based architecture that promotes scalability, maintainability, and clean code practices.

## 📁 Directory Structure

```
lib/
├── core/                           # Core functionality shared across the app
│   ├── constants/                  # App-wide constants
│   │   ├── app_constants.dart      # General app constants
│   │   └── app_strings.dart        # String constants and localizations
│   ├── error/                      # Error handling
│   │   ├── exceptions.dart         # Custom exceptions
│   │   └── failures.dart           # Failure classes for error handling
│   ├── network/                    # Network related utilities
│   ├── services/                   # Core services (API, storage, etc.)
│   └── utils/                      # Utility functions and helpers
│       └── validators.dart         # Input validation utilities
├── features/                       # Feature-based modules
│   └── home/                       # Home feature module
│       ├── data/                   # Data layer
│       │   ├── datasources/        # Remote and local data sources
│       │   ├── models/             # Data models
│       │   └── repositories/       # Repository implementations
│       ├── domain/                 # Domain layer
│       │   ├── entities/           # Business entities
│       │   ├── repositories/       # Repository interfaces
│       │   └── usecases/           # Business logic use cases
│       └── presentation/           # Presentation layer
│           ├── bloc/               # State management (BLoC/Cubit)
│           ├── pages/              # Screen widgets
│           │   └── home_page.dart
│           └── widgets/            # Feature-specific widgets
├── shared/                         # Shared components across features
│   ├── extensions/                 # Dart/Flutter extensions
│   │   └── context_extensions.dart # BuildContext extensions
│   ├── theme/                      # App theming
│   │   ├── app_colors.dart         # Color palette
│   │   ├── app_text_styles.dart    # Text styles
│   │   └── app_theme.dart          # Theme configuration
│   ├── validators/                 # Shared validation logic
│   └── widgets/                    # Reusable UI components
│       └── custom_app_bar.dart     # Custom app bar widget
├── app.dart                        # Main app widget
└── main.dart                       # App entry point
```

## 🏗️ Architecture Principles

### Clean Architecture
The project follows Clean Architecture principles with clear separation of concerns:

- **Presentation Layer**: UI components, state management, and user interactions
- **Domain Layer**: Business logic, entities, and use cases
- **Data Layer**: Data sources, repositories, and models

### Feature-Based Organization
Each feature is self-contained with its own:
- Data sources and repositories
- Business logic and entities
- UI components and state management

### Dependency Direction
Dependencies flow inward:
- Presentation depends on Domain
- Data depends on Domain
- Domain has no dependencies on other layers

## 📋 Naming Conventions

### Files and Directories
- Use `snake_case` for file and directory names
- Use descriptive names that clearly indicate purpose
- Group related files in appropriate directories

### Classes and Functions
- Use `PascalCase` for class names
- Use `camelCase` for function and variable names
- Use descriptive names that explain functionality

### Constants
- Use `SCREAMING_SNAKE_CASE` for compile-time constants
- Group related constants in appropriate constant classes

## 🎨 Theming and Styling

### Centralized Theme Management
- All colors defined in `AppColors`
- All text styles defined in `AppTextStyles`
- Theme configuration in `AppTheme`
- Support for both light and dark themes

### Consistent Design System
- Standardized color palette
- Consistent typography scale
- Reusable UI components
- Responsive design considerations

## 🔧 Utilities and Extensions

### Validators
Centralized input validation logic for:
- Email validation
- Password validation
- Phone number validation
- Required field validation

### Extensions
Helpful extensions for:
- BuildContext utilities
- Navigation helpers
- Theme access
- Responsive design helpers

## 📱 Getting Started

### Adding a New Feature

1. Create feature directory structure:
```
lib/features/your_feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── bloc/
    ├── pages/
    └── widgets/
```

2. Implement domain entities and repositories
3. Create data sources and repository implementations
4. Build presentation layer with state management
5. Add navigation and integrate with the app

### Best Practices

1. **Keep features independent**: Avoid direct dependencies between features
2. **Use dependency injection**: Inject dependencies rather than creating them directly
3. **Follow SOLID principles**: Write clean, maintainable code
4. **Write tests**: Test each layer appropriately
5. **Document your code**: Add meaningful comments and documentation

## 🚀 Benefits of This Structure

- **Scalability**: Easy to add new features without affecting existing code
- **Maintainability**: Clear separation of concerns makes code easy to maintain
- **Testability**: Each layer can be tested independently
- **Reusability**: Shared components and utilities can be reused across features
- **Team Development**: Multiple developers can work on different features simultaneously
- **Code Quality**: Consistent structure and conventions improve code quality

## 📚 Recommended Packages

For a complete implementation, consider adding these packages:

```yaml
dependencies:
  # State Management
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Network
  dio: ^5.3.2
  retrofit: ^4.0.3
  
  # Local Storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  
  # Dependency Injection
  get_it: ^7.6.4
  injectable: ^2.3.2
  
  # Navigation
  go_router: ^12.1.3
  
  # Utilities
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1

dev_dependencies:
  # Code Generation
  build_runner: ^2.4.7
  freezed: ^2.4.6
  json_serializable: ^6.7.1
  retrofit_generator: ^8.0.4
  injectable_generator: ^2.4.1
```

This modular structure provides a solid foundation for building scalable Flutter applications while maintaining code quality and developer productivity.