import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NamanMathsApp());
}

class NamanMathsApp extends StatelessWidget {
  const NamanMathsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Naman Maths Classes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D254C)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
