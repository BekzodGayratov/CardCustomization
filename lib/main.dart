import 'package:flutter/material.dart';
import 'features/card_customization/pages/pages.dart';

void main() {
  runApp(const CardCustomizationApp());
}

class CardCustomizationApp extends StatelessWidget {
  const CardCustomizationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Customization',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      ),
      home: const CardCustomizationPage(),
    );
  }
}
