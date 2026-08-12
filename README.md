# Task Manager

A simple task management app for gig workers — create, edit, delete, and
filter tasks, with Firebase email/password auth and Firestore storage.

## Structure

```
lib/
  models/task.dart          Task model + Firestore (de)serialization
  services/auth_service.dart    Thin wrapper around FirebaseAuth
  services/task_service.dart    Thin wrapper around Firestore CRUD
  providers/providers.dart      Riverpod providers: auth state, task stream, filters
  screens/                      login, signup, home (list), task form (add/edit)
  widgets/                      task_card.dart, priority_badge.dart
```

Kept deliberately flat — no repository/usecase/datasource layering — since the
app is small enough that one service per concern is easier to read and defend
than five folders per feature.

## Setup

1. Install Flutter (3.x) and run `flutter pub get` in this folder.
2. Create a Firebase project at https://console.firebase.google.com
3. Enable **Authentication > Email/Password** and **Firestore Database**.
4. Run:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This overwrites `lib/firebase_options.dart` with your real project's keys.
5. In Firestore, add a security rule so users only see their own tasks:
   ```
   match /tasks/{taskId} {
     allow read, update, delete: if request.auth != null &&
       request.auth.uid == resource.data.ownerId;
     allow create: if request.auth != null &&
       request.auth.uid == request.resource.data.ownerId;
   }
   ```
6. `flutter run`

## Notes on choices

- **Riverpod** for state: `authStateProvider` streams Firebase auth state,
  `tasksProvider` streams the signed-in user's tasks live from Firestore,
  and `filteredTasksProvider` derives the filtered view — no manual
  refresh/setState wiring needed.
- **Sorting**: tasks are ordered by due date at the Firestore query level.
- **Filtering**: by priority and completion status, combined client-side
  over the live stream.
