import 'models.dart';

abstract class TodoRepository {
  List<Todo> all();

  Todo? byId(String id);

  /// Adds a new todo at the top of the list, or updates it if the id exists.
  void save(Todo todo);

  void delete(String id);
}
