---
applyTo: "**"
---

# Flutter Project Coding Standards

## General Guidelines

- Use Dart 3.0+ features (records, patterns, sealed classes)
- Use `const` constructors wherever possible
- Prefer immutability over mutable state
- Use meaningful variable and function names
- **Always write code in English** - even if instructions or comments are provided in Polish, all code (variable names, function names, class names, comments, documentation) must be in English


## Import Style

**Always use absolute imports for all project files.**

**Use absolute imports:**
```dart
import 'package:flutter_application_1/features/counter/domain/entities/counter_entity.dart';
import 'package:flutter_application_1/core/errors/failures.dart';
```

## Project Structure

### Architecture Layers

This project follows **Clean Architecture** principles with clear separation of concerns, using a **simplified approach**.

**Architectural Simplifications:**
- **No Use Case Layer**: Business logic is handled directly in Cubits, which interact with repositories. This reduces boilerplate while maintaining clean separation.
- **No Data Source Abstraction**: Repository implementations call API clients directly without an intermediate data source layer.


#### **Domain Layer** (Business Logic - Pure Dart)
- **Entities**: Core business objects (immutable, framework-independent) use Freezed
- **Repository Interfaces**: Abstract contracts defining data operations (prefix with `I`)

#### **Data Layer** (Data Management)
Handles all data operations and external communications.

- **Models**: Data transfer objects with JSON serialization using Freezed and json_serializable
  - Include `fromJson()`, `toJson()`, and `toEntity()` methods
  - Example: `CounterModel` handles API data format
- **Repository Implementations**: Concrete classes implementing domain repository interfaces
  - Call API clients directly (no data source abstraction)
  - Transform models to entities
  - Handle errors and exceptions
  - Registered with `@LazySingleton(as: IRepository)`


## Model Example
```dart
part 'counter_model.freezed.dart';
part 'counter_model.g.dart';

@freezed
abstract class CounterModel with _$CounterModel {
  const CounterModel._();

  const factory CounterModel({required int value}) = _CounterModel;

  factory CounterModel.fromJson(Map<String, dynamic> json) =>
      _$CounterModelFromJson(json);

  CounterEntity toEntity() => CounterEntity(value: value);

  factory CounterModel.fromEntity(CounterEntity entity) =>
      CounterModel(value: entity.value);
}
```

## Entity Example
```dart
part 'counter_entity.freezed.dart';

@freezed
abstract class CounterEntity with _$CounterEntity {
  const factory CounterEntity({required int value}) = _CounterEntity;
}

```

#### **Presentation Layer** (UI)
- **Cubit**: State management with business logic
- **Screens**: Full-screen widgets
- **Widgets**: Reusable UI components




### Folder Structure
```
lib/
├── main.dart                         # App entry point
├── injection.dart                    # Dependency injection setup
├── injection.config.dart             # Generated DI code
├── core/                             # Shared code across features
│   ├── constants/
│   │   └── app_constants.dart
│   └── widgets/
│       └── common_widgets.dart
└── features/
    └── <feature_name>/             
        ├── data/
        │   ├── models/
        │   │   └── <feature>_model.dart
        │   └── repositories/
        │       └── <feature>_repository_impl.dart
        ├── domain/
        │   ├── entities/
        │   │   └── <feature>_entity.dart
        │   ├── repositories/
        │       └── i_<feature>_repository.dart
        └── presentation/
            ├── cubit/
            │   ├── <feature>_cubit.dart
            │   ├── <feature>_state.dart
            │   └── <feature>_cubit.freezed.dart (generated)
            ├── pages/
            │   └── <feature>_page.dart
            └── widgets/
                └── <feature>_widget.dart
```

## State Management

**Primary solution: Cubit with Freezed**

Cubit provides a simple and efficient way to manage state with minimal boilerplate. Use Bloc only when event-driven state management is absolutely required.

### Guidelines

- ✅ **Prefer Cubit** for most stateful logic and UI updates
- ✅ **Use Bloc** only when event-driven state management is required
- ❌ **Avoid** other state management solutions unless absolutely necessary
- ✅ All Cubits **must** be created with state classes generated using **Freezed**
- ✅ Cubit and state **must** be in the **same folder**
- ✅ Use **dependency injection** (get_it + injectable) for Cubits and repositories
- ✅ State classes should follow naming convention: `<CubitName>State`
- ✅ State file should use `part of` directive

### State Structure

Every state must include:
- **`status` if data are feching from async enum**: `initial`, `loading`, `loaded`, `error`


### Cubit Pattern

```dart
// feature/feature_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'feature_state.dart';
part 'feature_cubit.freezed.dart';

@injectable
class FeatureCubit extends Cubit<FeatureState> {
  final IFeatureRepository repository;
  
  FeatureCubit(this.repository) 
    : super(const FeatureState(status: FeatureStatus.initial));

  void init() {
    emit(const FeatureState(status: FeatureStatus.loaded, value: null));
  }

  Future<void> loadData() async {
    emit(const FeatureState(status: FeatureStatus.loading));
    try {
      final result = await repository.fetchData();
      emit(FeatureState(status: FeatureStatus.loaded, value: result));
    } catch (e) {
      emit(FeatureState(
        status: FeatureStatus.error, 
        error: e.toString(),
      ));
    }
  }
}
```

### State example 
```dart
// feature/feature_state.dart
part of 'feature_cubit.dart';

enum FeatureStatus { initial, loading, loaded, error }

@freezed
abstract class FeatureState with _$FeatureState {
  const FeatureState._();
  
  const factory FeatureState({
    required FeatureStatus status,
    Object? value,
    String? error,
  }) = _FeatureState;
}
```

## Dependency Injection

Use **get_it** + **injectable** for all dependency injection.

### Repository Pattern

```dart
// feature/feature_repository.dart
import 'package:injectable/injectable.dart';

abstract class IFeatureRepository {
  Future<List<String>> fetchData();
}

@LazySingleton(as: IFeatureRepository)
class FeatureRepositoryImpl implements IFeatureRepository {
  @override
  Future<List<String>> fetchData() async {
    // Implementation
    return ['data'];
  }
}
```

## UI Patterns

### BlocBuilder

```dart
BlocBuilder<FeatureCubit, FeatureState>(
  builder: (context, state) {
    return switch (state.status) {
      FeatureStatus.initial => const Text('Not started'),
      FeatureStatus.loading => const CircularProgressIndicator(),
      FeatureStatus.loaded => Text('Value: ${state.value}'),
      FeatureStatus.error => Text('Error: ${state.error}'),
    };
  },
)
```

### MultiBlocProvider

```dart
MultiBlocProvider(
  providers: [
    BlocProvider(create: (context) => getIt<FeatureCubit>()..init()),
  ],
  child: MyWidget(),
)
```

## Code Generation

After creating/modifying Freezed classes or Injectable annotations, run:

```bash
make build-runner
```

Or manually:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Best Practices


### Error Handling

Always wrap async operations in try-catch:

```dart
Future<void> fetchData() async {
  emit(const FeatureState(status: FeatureStatus.loading));
  try {
    final result = await repository.fetchData();
    emit(FeatureState(status: FeatureStatus.loaded, value: result));
  } catch (e, stackTrace) {
    emit(FeatureState(
      status: FeatureStatus.error,
      error: e.toString(),
    ));
  }
}
```

## Common Mistakes to Avoid

- ❌ Forgetting to mark Freezed classes as abstract (always use `abstract class MyClass with _$MyClass`)
- ❌ Don't use multiple state management solutions in one project
- ❌ Don't forget to cancel timers/subscriptions in `close()`
- ❌ Don't emit state in constructors
- ❌ Don't use mutable state classes
- ❌ Don't forget to run `build_runner` after Freezed changes
- ❌ Don't create Cubits without dependency injection

## Resources
- [Flutter Breaking Changes](https://docs.flutter.dev/release/breaking-changes)
- [Bloc Documentation](https://bloclibrary.dev/)
- [Freezed Package](https://pub.dev/packages/freezed)
- [Injectable Package](https://pub.dev/packages/injectable)
- [Get It Package](https://pub.dev/packages/get_it)