import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'MusicXFlow',
      home: Scaffold(
        body: SafeArea(child: Center(child: Text('MusicXFlow'))),
      ),
    );
  }
}
