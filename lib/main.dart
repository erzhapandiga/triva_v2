import 'package:material_ui/material_ui.dart';
import 'screens/splash/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TrivaStoreApp());
}

class TrivaStoreApp extends StatefulWidget {
  const TrivaStoreApp({super.key});

  @override
  State<TrivaStoreApp> createState() => _TrivaStoreAppState();
}

class _TrivaStoreAppState extends State<TrivaStoreApp> {
  final TrivaStoreState _appState = TrivaStoreState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TRIVASTORE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashScreen(appState: _appState),
    );
  }
}
