# To-Do List App — Flutter Assignment 1

A simple to-do list app built with Flutter. You can add todos, tick them off,
set due dates, and edit or delete them from the detail screen.

## Features

**List (`/`)**

- Shows every todo: title, a checkbox, and a due date (when one is set),
  newest ones at the top
- Tapping the checkbox marks a todo done or not done — done titles are struck
  through
- Tapping a todo opens its detail screen
- Each row has a delete icon
- The **+** button opens the detail screen for a new todo
- Empty state with a short message and an "Add your first todo" button

**Detail (`/todo/new` and `/todo/:id`)**

- Fields: title (required), note (optional), due date (optional, opens a date
  picker)
- Save is disabled while the title is empty, and returns you to the list
- An existing todo also has a Delete button
- An id that doesn't exist shows "Todo not found"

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
            ├── todo_detail_screen.dart          # add + edit form
            ├── todos_providers.dart             # Riverpod state
            └── widgets/
                └── todo_tile.dart               # one row in the list
```

This is the same structure we used in the ride demo from class: `app` for the
router and theme, `domain` for the models, and one folder per feature split
into `data` and `presentation`.

## How the state works

`todosProvider` is a Riverpod `Notifier` that holds the list of todos. The
screens watch it, and every change (create, update, toggle, delete) goes
through the notifier, which writes to the repository and then updates the
state. New todos are inserted at the front of the list so they show up on top.

Navigation is handled by GoRouter: `/` is the home screen, `/todo/new` opens a
blank detail screen for a new todo, and tapping a todo pushes `/todo/:id` to
edit it.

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

I used AI (ChatGPT) as a helper while working on this assignment, but the app
was not built by AI. Here is an honest breakdown of how it was used:

**Where AI helped me:** getting unstuck on a few specific parts — the GoRouter
route setup (for example matching `/todo/new` before `/todo/:id` so "new"
isn't treated as an id), some Riverpod `Notifier` syntax I had forgotten, and
wiring up `showDatePicker`. It was also handy as a quick reference when the
analyzer flagged something I hadn't seen before.

**What I did myself:** I chose the folder structure (the same one from the
class demo), designed the screens and how they connect, wrote the model,
repository, providers and all the UI, and decided how each requirement from
the assignment should be handled. I ran the tests and the builds myself, fixed
what failed, and went through every file to make sure I understand it — I can
explain any part of this codebase if asked.

**In short:** the app was planned, written and put together by me, with AI
used as a helper on some parts rather than as a way to generate the project
for me.
