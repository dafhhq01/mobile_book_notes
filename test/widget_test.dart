import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_book_notes/core/storage/token_storage.dart';
import 'package:mobile_book_notes/main.dart';

class _FakeTokenStorage implements TokenStorage {
  String? _token;
  String? _email;

  @override
  Future<void> clearSession() async {
    _token = null;
    _email = null;
  }

  @override
  Future<String?> getAccessToken() async => _token;

  @override
  Future<String?> getUserEmail() async => _email;

  @override
  Future<void> saveSession({
    required String accessToken,
    required String email,
  }) async {
    _token = accessToken;
    _email = email;
  }

  @override
  Future<bool> tryRefreshToken() async => false;
}

void main() {
  testWidgets('Menampilkan halaman login saat belum ada sesi', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(_FakeTokenStorage()),
        ],
        child: const MobileBookNotesApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catatan Buku'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
