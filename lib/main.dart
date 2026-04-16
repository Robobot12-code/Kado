import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/learning_provider.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => LearningProvider()),
      ],
      child: const KadoApp(),
    ),
  );
}

class KadoApp extends StatelessWidget {
  const KadoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KADO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
