# Task Manager

A task management app built for gig workers - create, edit, delete and track
tasks with due dates and priority levels. Built with Flutter + Riverpod,
Firebase Auth for login, and local on-device storage for tasks.

## What it does

- Sign up / log in with email and password (Firebase Auth)
- Add, edit, delete tasks - each with a title, description, due date and priority (low/medium/high)
- Mark tasks complete/incomplete
- Filter by priority and status
- Tasks sorted by due date, grouped into Today / Tomorrow / This Week / Later
- Swipe to delete

## Running it

```
flutter pub get
flutter run
```

Firebase is already configured in this repo (Auth only, email/password enabled)
so it should run as-is. If you want to point it at your own Firebase project
instead, run `flutterfire configure` and it'll regenerate `firebase_options.dart`.

## Project layout

```
lib/
  models/task.dart          task model, JSON in/out for local storage
  services/auth_service.dart    Firebase auth calls + error messages
  services/task_service.dart    local storage read/write (SharedPreferences)
  providers/providers.dart      riverpod - auth state, task list, filters
  screens/                      login, signup, home, add/edit task
  widgets/                      task card, priority badge
```

Kept it flat on purpose - one service per concern instead of splitting into
repository/usecase/datasource layers. For an app this size that felt like
more folders than value.

## Notes

- Tasks are stored locally via `SharedPreferences`, scoped to the logged-in
  user's id. No backend needed for tasks - keeps the app self-contained and
  free to run.
- `taskListProvider` loads tasks once per session and updates + persists on
  every add/edit/delete/toggle, so the UI stays in sync without manual
  refresh calls.
- Sorting and filtering both happen in `filteredTasksProvider`, derived from
  the raw task list and the current filter state.
