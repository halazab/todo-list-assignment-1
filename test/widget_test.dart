import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:todo_app/app/router.dart';
import 'package:todo_app/features/todos/presentation/home_screen.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('shows the seeded todos with their due date', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    expect(find.text('Finish assignment 1'), findsOneWidget);
    expect(find.text('Charge laptop'), findsOneWidget);
    expect(find.text('Reply to Selam'), findsOneWidget);
    expect(find.text('Dec 18, 2026'), findsOneWidget);
  });

  testWidgets('the + button opens a new todo, save starts disabled',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New todo'), findsOneWidget);

    var save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(save.onPressed, isNull); // title is still empty

    await tester.enterText(find.byType(TextField).first, 'Buy milk');
    await tester.pump();

    save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(save.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    // back on the list, with the new todo on top
    expect(find.text('My To-Dos'), findsOneWidget);
    expect(find.text('Buy milk'), findsOneWidget);

    final newTodo = tester.getTopLeft(find.text('Buy milk')).dy;
    final firstSeeded = tester.getTopLeft(find.text('Finish assignment 1')).dy;
    expect(newTodo, lessThan(firstSeeded));
  });

  testWidgets('tapping a todo opens its detail', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    await tester.tap(find.text('Finish assignment 1'));
    await tester.pumpAndSettle();

    expect(find.text('Edit todo'), findsOneWidget);
    expect(find.text('To-do app with GoRouter and Riverpod'), findsOneWidget);
  });

  testWidgets('delete from the detail screen removes the todo',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    await tester.tap(find.text('Charge laptop'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Charge laptop'), findsNothing);
    expect(find.text('My To-Dos'), findsOneWidget);
  });

  testWidgets('an id that does not exist shows Todo not found',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    container.read(routerProvider).push('/todo/nope');
    await tester.pumpAndSettle();

    expect(find.text('Todo not found'), findsOneWidget);
  });
}
