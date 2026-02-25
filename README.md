# Task Manager App (Flutter)

## Submission Overview

This repository contains a Flutter mobile application developed for the Flutter Development Intern technical assessment.

The submission focuses on:
- Correct task management functionality (CRUD + completion state)
- Clean project structure and code organization
- Local persistence
- Clear UI implementation
- Documentation and reproducibility

## Assessment Coverage

### Required Features

- Task list screen (title, description, status, created date)
- Add task
- Edit task
- Delete task with confirmation
- Mark task as complete with visual indicator

### Bonus Features Implemented

- Dark mode (persisted locally)
- Search (title, description, category)
- Categories
- Due dates (date + time)
- Local notifications (optional reminder on due date)

## Technical Stack

- Flutter (stable)
- Dart
- Riverpod (`flutter_riverpod`) for state management
- Hive (`hive`, `hive_flutter`) for local storage
- `flutter_local_notifications` for local notifications

## Project Structure (High-Level)

- `lib/bootstrap/` : app startup and initialization
- `lib/app/` : app shell and theme configuration
- `lib/core/` : shared constants, utilities, widgets, errors
- `lib/features/tasks/` : task feature (`domain`, `application`, `data`, `presentation`)
- `lib/features/settings/` : settings/theme feature
- `test/features/...` : mirrored tests by feature/layer
- `test/helpers/` : shared test utilities and fakes

## Installation & Setup

### Prerequisites

- Flutter SDK installed
- Android Studio (or another IDE with Flutter/Dart support)
- Android SDK installed
- Android emulator configured or physical Android device connected

### Setup Steps

1. Install Flutter using the official guide for your operating system:
   - https://docs.flutter.dev/get-started/install
2. Install Android Studio and the Flutter / Dart plugins
3. Set up an Android emulator (or connect a physical Android device)
4. Verify toolchain setup:

```bash
flutter doctor
```

5. Resolve any issues reported by `flutter doctor`
6. Accept Android licenses if prompted:

```bash
flutter doctor --android-licenses
```

## How To Run The App

From the project root:

```bash
cd task_manager_app
flutter pub get
```

List available devices:

```bash
flutter devices
```

Run on an Android emulator/device:

```bash
flutter run
```

If multiple devices are available, select the Android device from the prompt, or run with a specific device ID:

```bash
flutter run -d <device-id>
```

Example:

```bash
flutter run -d emulator-5554
```

## Local Notification Notes (Android)

- Notifications are local to the device.
- Android may request notification permission at runtime.
- A reminder is scheduled when a task has:
  - a due date
  - reminders enabled
  - pending status (not completed)

## Quality Checks

Run static analysis and tests:

```bash
flutter analyze
flutter test
```

## APK Build

Generate an APK:

```bash
flutter build apk --release
```

Release APK output path:

- `build/app/outputs/flutter-apk/app-release.apk`

(If a release build is not needed for review, a debug APK can also be generated with `flutter build apk --debug`.)

## Screenshots (Included)

Screenshots are stored in:

- `assets/images/screenshots/`

### 1. Main Task List (Light Mode)

![Main Task List (Light Mode)](assets/images/screenshots/01-task-list-light.png)

### 2. Add Task Form

![Add Task Form](assets/images/screenshots/02-add-task-form.png)

### 3. Edit Task Form

![Edit Task Form](assets/images/screenshots/03-edit-task-form.png)

### 4. Categories + Due Date + Reminder Controls

This screenshot highlights the bonus task metadata controls (category, due date, reminder toggle) within the task form.

![Categories, Due Date, and Reminder Controls](assets/images/screenshots/04-categories-due-date-reminder.png)

### 5. Search Results

![Search Results](assets/images/screenshots/05-search-results.png)

### 6. Completed Task State

![Completed Task State](assets/images/screenshots/06-completed-task-state.png)

### 7. Delete Confirmation Dialog

![Delete Confirmation Dialog](assets/images/screenshots/07-delete-confirmation.png)

### 8. Dark Mode Task List

![Dark Mode Task List](assets/images/screenshots/08-dark-mode-list.png)

### 9. Notification Example (Android)

![Notification Example](assets/images/screenshots/09-notification-example.png)

## Test Coverage Included

- Repository CRUD tests (Hive)
- Task metadata persistence tests (category, due date, reminder)
- Controller behavior tests (CRUD, completion toggle, reminder sync integration)
- Search and sorting logic tests
- Theme controller tests
- Widget tests for key UI flows
