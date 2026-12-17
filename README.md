# To-Do List App — Flutter Assignment 1

A simple to-do list app built with Flutter. You can add tasks, tick them off,
open a task to read its full description, and edit it later if you need to.

## Features

- Home screen shows every task, newest ones at the top
- Add a task with a **title** (required) and a **description** (optional)
- Tap the checkbox to mark a task as done — done tasks get crossed out so you
  can tell them apart at a glance
- Tap a task to open a separate details screen with the title and full
  description
- Edit an existing task from the details screen (optional feature)
- Friendly empty state when there's nothing left to do

## Getting started

```bash
flutter pub get
flutter run
```

I built this with Flutter 3.50.3 (stable). It should work on any recent stable
release.

## Folder structure

```
lib/
├── main.dart                  # app entry, wraps everything in ProviderScope
├── app/
│   ├── router.dart            # GoRouter config
│   └── theme.dart             # colours + spacing tokens
├── domain/
│   ├── models.dart            # the Todo model
│   └── todo_repository.dart   # repository contract
└── features/
    └── todos/
        ├── data/
        │   └── in_memory_todo_repository.dart   # holds the list + seed tasks
        └── presentation/
            ├── home_screen.dart
            ├── todo_detail_screen.dart
            ├── todos_providers.dart             # Riverpod state
            └── widgets/
                ├── todo_tile.dart               # one row in the list
                └── todo_form_sheet.dart         # add / edit bottom sheet
```

This is the same structure we used in the ride demo from class: `app` for the
router and theme, `domain` for the models, and one folder per feature split
into `data` and `presentation`.

## How the state works

`todosProvider` is a Riverpod `Notifier` that holds the list of tasks. The
screens watch it, and every change (add, toggle, edit) goes through the
notifier, which writes to the repository and then updates the state. New tasks
are inserted at the front of the list so they show up on top.

Navigation is handled by GoRouter: `/` is the home screen and tapping a task
pushes `/todo/:id` for the details screen.

## Optional: making the data survive a reload

Right now the list lives in memory, so it resets when you close the app.
`shared_preferences` is a lightweight package that can fix that — it stores a
small key/value blob on the device.

How I would use it:

1. Add it to `pubspec.yaml`:

   ```yaml
   dependencies:
     shared_preferences: ^2.3.0
   ```

2. Serialize the list to JSON whenever it changes and save it:

   ```dart
   final prefs = await SharedPreferences.getInstance();
   final json = jsonEncode(todos.map((t) => t.toJson()).toList());
   await prefs.setString('todos', json);
   ```

3. On app start, read it back and fall back to the seed tasks if nothing is
   saved yet:

   ```dart
   final prefs = await SharedPreferences.getInstance();
   final raw = prefs.getString('todos');
   if (raw == null) return seedTodos();
   final list = (jsonDecode(raw) as List).map((e) => Todo.fromJson(e)).toList();
   ```

That's roughly 20 lines in total: a `toJson`/`fromJson` pair on the model, a
save call inside the notifier, and a load call when the repository is created.

## AI usage policy

I used AI (ChatGPT) while working on this assignment. It helped me with a few
parts I was stuck on — mostly getting the GoRouter routes right, some Riverpod
syntax I had forgotten, and the bottom sheet form. The overall structure, the
screens, and the logic were planned and written by me, and I went through every
file to make sure I understood it before committing. AI was used as a helper on
some parts, not to generate the whole project.
