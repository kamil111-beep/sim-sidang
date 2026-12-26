import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'core/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await ApiService.getToken();
  runApp(SimSidangApp(isLoggedIn: token != null));
}

class SimSidangApp extends StatelessWidget {
  final bool isLoggedIn;
  const SimSidangApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIM-Sidang Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: isLoggedIn ? const MainLayout() : const LoginScreen(),
    );
  }
}