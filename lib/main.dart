// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'providers/idea_store.dart';
import 'screens/home_screen.dart';
import 'screens/archive_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Create and seed the store
  final store = IdeaStore()..seedDemoIdeas();

  runApp(SecondBrainApp(store: store));
}

class SecondBrainApp extends StatelessWidget {
  final IdeaStore store;

  const SecondBrainApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Second Brain',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => HomeScreen(store: store),
        '/archive': (_) => ArchiveScreen(store: store),
      },
    );
  }
}
