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

/// Single task for the details screen, kept in sync with the list.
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

  void add({required String title, required String description}) {
    _repo.save(
      Todo(
        // cheap id, good enough for an in-memory list
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        description: description.trim(),
      ),
    );
    state = _repo.all();
  }

  void toggleDone(String id) {
    final todo = _repo.byId(id);
    if (todo == null) return;
    _repo.save(todo.copyWith(done: !todo.done));
    state = _repo.all();
  }

  void update(String id, {required String title, required String description}) {
    final todo = _repo.byId(id);
    if (todo == null) return;
    _repo.save(
      todo.copyWith(title: title.trim(), description: description.trim()),
    );
    state = _repo.all();
  }
}
