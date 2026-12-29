import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  final appState = AppState(storage);
  runApp(HaxHealthApexApp(state: appState));
  await appState.init();
}

class HaxHealthApexApp extends StatelessWidget {
  final AppState state;
  const HaxHealthApexApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HaxHealth Apex Rep v5.0',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E676),
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      home: AnimatedBuilder(
        animation: state,
        builder: (_, __) {
          if (state.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: Color(0xFF00E676))),
            );
          }
          return HomeShell(state: state);
        },
      ),
    );
  }
}
