import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: MobileBookNotesApp()));
}

class MobileBookNotesApp extends StatelessWidget {
  const MobileBookNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
      ),
      home: const Scaffold(
        body: Center(child: Text('Mobile Book Notes - PT. LSKK')),
      ),
    );
  }
}
