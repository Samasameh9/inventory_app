import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const InventoryApp());
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Main color of the app. Change this one line to change the whole look.
    const seed = Color(0xFF6A1B9A); // purple

    final colors = ColorScheme.fromSeed(seedColor: seed);

    return MaterialApp(
      title: 'Inventory Manager',
      debugShowCheckedModeBanner: false,
      // One theme for the whole app = consistent UI
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xFFF6F2FA),

        // Colored top bar with white text
        appBarTheme: AppBarTheme(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          centerTitle: true,
        ),

        // Rounded white cards (used by all the lists)
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        // Text fields with a light fill and rounded border
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),

        // Round floating "+" button
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          shape: const CircleBorder(),
        ),

        // Bottom navigation bar
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: colors.primaryContainer,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
