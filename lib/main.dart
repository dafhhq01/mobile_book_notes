import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: MobileBookNotesApp()));
}

class MobileBookNotesApp extends ConsumerWidget {
  const MobileBookNotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    const brandRed = Color(0xFFDC2626);
    const borderLight = Color(0xFFE5E7EB);

    return MaterialApp.router(
      title: 'Catatan Buku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandRed,
          primary: brandRed,
          primaryContainer: brandRed,
          onPrimaryContainer: Colors.white,
          surface: Colors.white,
          surfaceTint: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: brandRed,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: borderLight),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: borderLight,
          thickness: 1,
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFFDC2626), 
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      routerConfig: router,
    );
  }
}