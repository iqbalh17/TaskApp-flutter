import 'package:flutter/material.dart';
import 'main_layout.dart'; // Panggil file layout navigasi

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Super App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 150, 0, 0).fromARGB(255, 227, 17, 17)), 
        scaffoldBackgroundColor: Colors.grey.shade50,
      ),
      home: const MainLayout(), 
    );
  }
}