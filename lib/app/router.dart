import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/todos/presentation/home_screen.dart';
import '../features/todos/presentation/todo_detail_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'todo/:id',
            builder: (context, state) =>
                TodoDetailScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});
