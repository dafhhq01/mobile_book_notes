import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/books/presentation/add_book_screen.dart';
import '../../features/books/presentation/book_detail_screen.dart';
import '../../features/books/presentation/books_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<bool>(
    authProvider.select((async) => async.isLoading),
    (_, _) => refreshNotifier.notify(),
  );
  ref.listen<bool>(
    authProvider.select(
      (async) => async.asData?.value.isAuthenticated ?? false,
    ),
    (_, _) => refreshNotifier.notify(),
  );

  return GoRouter(
    initialLocation: '/loading',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authProvider);
      final location = state.matchedLocation;
      final isOnLoadingPage = location == '/loading';
      final isOnLoginPage = location == '/login';

      if (authAsync.isLoading) {
        return isOnLoadingPage ? null : '/loading';
      }

      final isAuthenticated = authAsync.asData?.value.isAuthenticated ?? false;

      if (!isAuthenticated) {
        return isOnLoginPage ? null : '/login';
      }

      if (isOnLoginPage || isOnLoadingPage) {
        return '/books';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/books',
        builder: (context, state) => const BooksScreen(),
        routes: [
          // Ditempatkan sebelum ':id' agar '/books/add' tidak terbaca sebagai parameter id.
          GoRoute(
            path: 'add',
            builder: (context, state) => const AddBookScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return BookDetailScreen(bookId: id);
            },
          ),
        ],
      ),
    ],
  );
});
