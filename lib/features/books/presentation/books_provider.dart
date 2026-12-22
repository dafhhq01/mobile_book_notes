import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/response_entity.dart';
import '../data/book_repository.dart';
import '../domain/book_models.dart';

typedef BooksQuery = ({int page, int limit, String? simulateError});

final booksProvider = FutureProvider.autoDispose
    .family<ResponseEntity<List<Book>>, BooksQuery>((ref, query) {
      return ref
          .watch(bookRepositoryProvider)
          .getBooks(
            page: query.page,
            limit: query.limit,
            simulateError: query.simulateError,
          );
    }, retry: (retryCount, error) => null);

final bookDetailProvider = FutureProvider.autoDispose
    .family<ResponseEntity<Book>, int>((ref, id) {
      return ref.watch(bookRepositoryProvider).getBookById(id);
    }, retry: (retryCount, error) => null);
