import 'package:flutter/material.dart';
import 'package:kussiya/auth/signIn.dart';
import 'package:kussiya/auth/signUp.dart';
import 'package:kussiya/theme/app_theme.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kussiya',
     theme: AppTheme.light(),
     darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: SignUpScreen()
          
        ),
      );
    
  }
}

