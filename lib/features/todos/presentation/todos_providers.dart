import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';
import '../data/in_memory_todo_repository.dart';

final todoRepoProvider = Provider<TodoRepository>(
  (ref) => InMemoryTodoRepository(),
);

final todosProvider = NotifierProvider<TodosNotifier, List<Todo>>(
  TodosNotifier.new,
);

/// Single todo for the detail screen, kept in sync with the list.
final todoProvider = Provider.family<Todo?, String>((ref, id) {
  final todos = ref.watch(todosProvider);
  for (final todo in todos) {
    if (todo.id == id) return todo;
  }
  return null;
});

class TodosNotifier extends Notifier<List<Todo>> {
  TodoRepository get _repo => ref.read(todoRepoProvider);

  @override
  List<Todo> build() => _repo.all();

  void create({
    required String title,
    required String note,
    DateTime? dueDate,
  }) {
    _repo.save(
      Todo(
        // cheap id, good enough for an in-memory list
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        note: note.trim(),
        dueDate: dueDate,
      ),
    );
    state = _repo.all();
  }

  void update(
    String id, {
    required String title,
    required String note,
    DateTime? dueDate,
  }) {
    final todo = _repo.byId(id);
    if (todo == null) return;
    _repo.save(
      Todo(
        id: id,
        title: title.trim(),
        note: note.trim(),
        done: todo.done,
        dueDate: dueDate,
      ),
    );
    state = _repo.all();
  }

  void toggleDone(String id) {
    final todo = _repo.byId(id);
    if (todo == null) return;
    _repo.save(
      Todo(
        id: id,
        title: todo.title,
        note: todo.note,
        done: !todo.done,
        dueDate: todo.dueDate,
      ),
    );
    state = _repo.all();
  }

  void delete(String id) {
    _repo.delete(id);
    state = _repo.all();
  }
}
