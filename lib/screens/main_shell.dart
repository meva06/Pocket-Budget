import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'income_screen.dart';
import 'expense_screen.dart';
import 'statistics_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Özet',
          ),
          NavigationDestination(
            icon: Icon(Icons.arrow_circle_down_outlined),
            selectedIcon: Icon(Icons.arrow_circle_down),
            label: 'Gelirler',
          ),
          NavigationDestination(
            icon: Icon(Icons.arrow_circle_up_outlined),
            selectedIcon: Icon(Icons.arrow_circle_up),
            label: 'Giderler',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analiz',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const HomeScreen();
      case 1:
        return const IncomeScreen();
      case 2:
        return const ExpenseScreen();
      case 3:
        return const StatisticsScreen();
      default:
        return const HomeScreen();
    }
  }
}
