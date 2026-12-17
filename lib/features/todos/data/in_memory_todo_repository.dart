import '../../../domain/models.dart';
import '../../../domain/todo_repository.dart';

/// Keeps everything in memory for now, so the list resets on app restart.
/// A couple of seed tasks are included so the screen isn't empty on first run.
class InMemoryTodoRepository implements TodoRepository {
  final _todos = <Todo>[
    const Todo(
      id: '1',
      title: 'Finish assignment 1',
      description: 'To-do app with GoRouter and Riverpod, due Friday',
    ),
    const Todo(id: '2', title: 'Charge laptop'),
    const Todo(
      id: '3',
      title: 'Reply to Selam',
      description: 'About the group project',
      done: true,
    ),
  ];

  @override
  List<Todo> all() => List.unmodifiable(_todos);

  @override
  Todo? byId(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  @override
  void save(Todo todo) {
    final i = _todos.indexWhere((t) => t.id == todo.id);
    if (i >= 0) {
      _todos[i] = todo;
      return;
    }
    _todos.insert(0, todo); // newest first
  }
}
