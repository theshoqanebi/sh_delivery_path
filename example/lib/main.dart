import 'package:flutter/material.dart';

import 'home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'sh_delivery_path example',
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
