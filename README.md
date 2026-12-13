# Task Manager

A Flutter app to create, organise and track daily tasks. Data is stored on the device, so it works fully offline.

## Features
- Create, edit, delete (with confirmation) and complete tasks
- Search by title, combined with status and priority filters
- Sort by due date or priority
- Overdue indicator, task statistics, pull to refresh
- Settings screen with theme selection and a priority legend
- Light, dark and system theme, with the choice saved across app restarts

## Setup
Requires Flutter 3.27 or newer.

```bash
git clone <repository-url>
cd task_manager
flutter create . --platforms=android,ios   # generates the android/ and ios/ folders
rm test/widget_test.dart                     # delete the sample test that command adds
flutter pub get
flutter run
```

## Tests
```bash
flutter test
flutter test --coverage
```

## Architecture
Feature-first, with three layers.

```
lib/
  core/                 DI, errors, theme
  features/tasks/
    domain/             Task entity, TaskRepository interface
    data/               Hive data source, model mapping, repository implementation
    presentation/       Cubit and state, pages, widgets
```

`UI -> TaskCubit -> TaskRepository -> TaskLocalDataSource -> Hive`

- **Domain** has no Flutter or Hive imports.
- **Data** turns every storage error into a `StorageException`.
- **Dependency injection** uses `get_it`.
- There is no separate use case layer: each use case would only forward one repository call.

## State management
A single `TaskCubit` holds all tasks plus the search, filter and sort settings.

- Cubit rather than Bloc: the actions are simple method calls and need no event transformation.
- The visible list is computed from the state (`visibleTasks`), not stored, so it cannot go stale.
- After each write the cubit reloads from storage, which stays the single source of truth.

## Packages
| Package | Purpose |
|---|---|
| flutter_bloc | State management |
| equatable | Value equality |
| hive_ce, hive_ce_flutter | Local storage |
| get_it | Dependency injection |
| intl | Date formatting |
| package_info_plus | App version information |
| bloc_test, mocktail, flutter_test | Testing |
| flutter_lints | Lint rules |

## Screenshots

### Light mode
<p>
  <img src="screenshots/list_light.jpg" width="200" alt="Task list">
  <img src="screenshots/create_light.jpg" width="200" alt="Create task">
  <img src="screenshots/edit_light.jpg" width="200" alt="Edit task">
  <img src="screenshots/detail_light.jpg" width="200" alt="Task details">
  <img src="screenshots/filter_light.jpg" width="200" alt="Filter and sort">
  <img src="screenshots/settings_light.jpg" width="200" alt="Settings">
</p>

### Dark mode
<p>
  <img src="screenshots/list_dark.jpg" width="200" alt="Task list, dark">
  <img src="screenshots/create_dark.jpg" width="200" alt="Create task, dark">
  <img src="screenshots/edit_dark.jpg" width="200" alt="Edit task, dark">
  <img src="screenshots/detail_dark.jpg" width="200" alt="Task details, dark">
  <img src="screenshots/filter_dark.jpg" width="200" alt="Filter and sort, dark">
  <img src="screenshots/settings_dark.jpg" width="200" alt="Settings, dark">
</p>