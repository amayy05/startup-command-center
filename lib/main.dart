import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/command_center.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final taskProvider = TaskProvider();
  await taskProvider.loadData();
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => taskProvider,
      child: const StartupCommandCenterApp(),
    ),
  );
}

class StartupCommandCenterApp extends StatelessWidget {
  const StartupCommandCenterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Command Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        cardColor: const Color(0xFF141414),
        dividerColor: const Color(0xFF262626),
        fontFamily: 'Inter',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE5E5E5),
          secondary: Color(0xFF3B82F6),
          surface: Color(0xFF141414),
        ),
      ),
      home: const CommandCenterScreen(),
    );
  }
}
