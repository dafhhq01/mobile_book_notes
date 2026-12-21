import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/response_entity.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/book_repository.dart';
import '../domain/book_models.dart';
import 'books_provider.dart';

class BooksScreen extends ConsumerStatefulWidget {
  const BooksScreen({super.key});

  @override
  ConsumerState<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends ConsumerState<BooksScreen> {
  static const int _pageSize = 6;
  static const Color _brandRed = Color(0xFFDC2626);
  static const Color _borderLight = Color(0xFFE5E7EB);

  int _page = 1;
  String? _simulateError;

  BooksQuery get _currentQuery => (
    page: _page,
    limit: _pageSize,
    simulateError: _simulateError,
  );

  Future<void> _openAddBook() async {
    final created = await context.push<bool>('/books/add');
    if (created == true && mounted) {
      setState(() {
        _page = 1;
        _simulateError = null;
      });
    }
  }

  Future<void> _simulate401() async {
    try {
      await ref
          .read(bookRepositoryProvider)
          .getBooks(page: _page, limit: _pageSize, simulateError: '401');
    } on ApiException {
      // Auto-logout dan redirect ke /login ditangani oleh interceptor Dio.
    }
  }

  void _toggleSimulate500() {
    setState(() {
      _simulateError = _simulateError == '500' ? null : '500';
    });
  }

  void _refreshBooks() {
    ref.invalidate(booksProvider);
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = ref.watch(
      authProvider.select((async) => async.asData?.value.session?.email),
    );
    final booksAsync = ref.watch(booksProvider(_currentQuery));
    final meta = booksAsync.asData?.value.meta;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catatan Buku'),
            if (userEmail != null && userEmail.isNotEmpty)
              Text(
                userEmail,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: _refreshBooks,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _brandRed,
        foregroundColor: Colors.white,
        onPressed: _openAddBook,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Buku'),
      ),
      bottomNavigationBar: meta == null
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: _borderLight)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hal ${meta.page}/${meta.totalPages} '
                        '(${meta.totalDataPerPage} dari ${meta.totalData})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Halaman Sebelumnya',
                      style: IconButton.styleFrom(
                        side: BorderSide(
                          color: meta.page > 1
                              ? const Color(0xFFD1D5DB)
                              : _borderLight,
                        ),
                      ),
                      onPressed: meta.page > 1
                          ? () => setState(() => _page = meta.page - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Halaman Berikutnya',
                      style: IconButton.styleFrom(
                        side: BorderSide(
                          color: meta.page < meta.totalPages
                              ? const Color(0xFFD1D5DB)
                              : _borderLight,
                        ),
                      ),
                      onPressed: meta.page < meta.totalPages
                          ? () => setState(() => _page = meta.page + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.push('/books/9999'),
                    icon: const Icon(Icons.search_off, size: 18),
                    label: const Text('Simulasi 404'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _simulate401,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: const Text('Simulasi 401'),
                  ),
                  if (_simulateError == '500')
                    FilledButton.icon(
                      onPressed: _toggleSimulate500,
                      icon: const Icon(Icons.bug_report, size: 18),
                      label: const Text('Matikan 500'),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: _toggleSimulate500,
                      icon: const Icon(Icons.bug_report_outlined, size: 18),
                      label: const Text('Simulasi 500'),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 16, color: _borderLight),
          Expanded(
            child: booksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: _brandRed,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Terjadi kesalahan. Silakan coba lagi.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (_simulateError == '500') {
                            setState(() => _simulateError = null);
                          }
                          ref.invalidate(booksProvider(_currentQuery));
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (response) {
                final books = response.data ?? const <Book>[];

                if (books.isEmpty) {
                  return const Center(child: Text('Belum ada data buku.'));
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(booksProvider(_currentQuery));
                    await ref.read(booksProvider(_currentQuery).future);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return Card(
                        color: Colors.white,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: _borderLight),
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          title: Text(book.title),
                          subtitle: Text('Penulis: ${book.author}'),
                          trailing: Chip(
                            label: Text(
                              '${book.year}',
                              style: const TextStyle(
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          onTap: () => context.push('/books/${book.id}'),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}