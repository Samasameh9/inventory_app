import 'package:flutter/material.dart';

import 'categories_screen.dart';
import 'products_screen.dart';
import 'summary_screen.dart';
import 'suppliers_screen.dart';
import '../widgets/common.dart';

/// Holds the Bottom Navigation Bar and the 4 main screens
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  // The 4 main screens. A screen reloads its data when it is selected.
  final List<Widget> _pages = const [
    ProductsScreen(),
    CategoriesScreen(),
    SuppliersScreen(),
    SummaryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Back button: if we are not on the first tab, go to the first tab
    // instead of closing the app.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        body: _pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2, color: AppColors.primary),
                label: 'Products'),
            NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category, color: AppColors.primary),
                label: 'Categories'),
            NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping, color: AppColors.primary),
                label: 'Suppliers'),
            NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart, color: AppColors.primary),
                label: 'Summary'),
          ],
        ),
      ),
    );
  }
}
