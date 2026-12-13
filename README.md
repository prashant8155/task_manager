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
git clone https://github.com/prashant8155/task_manager.git
cd task_manager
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
`TaskCubit` holds all tasks plus the search, filter and sort settings. A separate `ThemeCubit` holds the selected theme mode and saves it on the device.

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
| bloc_test, mocktail, flutter_test | Testing |
| flutter_lints | Lint rules |

## Screenshots

| Screen | Light | Dark |
|---|---|---|
| Task list | <img src="screenshots/list_light.jpg" width="220" alt="Task list, light"> | <img src="screenshots/list_dark.jpg" width="220" alt="Task list, dark"> |
| Create task | <img src="screenshots/create_light.jpg" width="220" alt="Create task, light"> | <img src="screenshots/create_dark.jpg" width="220" alt="Create task, dark"> |
| Edit task | <img src="screenshots/edit_light.jpg" width="220" alt="Edit task, light"> | <img src="screenshots/edit_dark.jpg" width="220" alt="Edit task, dark"> |
| Task details | <img src="screenshots/detail_light.jpg" width="220" alt="Task details, light"> | <img src="screenshots/detail_dark.jpg" width="220" alt="Task details, dark"> |
| Filter and sort | <img src="screenshots/filter_light.jpg" width="220" alt="Filter and sort, light"> | <img src="screenshots/filter_dark.jpg" width="220" alt="Filter and sort, dark"> |
| Settings | <img src="screenshots/settings_light.jpg" width="220" alt="Settings, light"> | <img src="screenshots/settings_dark.jpg" width="220" alt="Settings, dark"> |