import 'package:flutter/material.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/screens/home/home_screen.dart';
import 'package:canteengomain/screens/menu/menu_screen.dart';
import 'package:canteengomain/screens/orders/order_history_screen.dart';
import 'package:canteengomain/screens/profile/profile_screen.dart';

/// Main student shell with working bottom navigation.
///
/// App-wide state (cart, orders, authenticated user) lives in the root
/// providers, so it survives tab switches. Each tab is rebuilt fresh, which
/// keeps its search box and scroll state consistent with what is displayed.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const MenuScreen();
      case 2:
        return const OrderHistoryScreen();
      default:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: _buildPage(_index),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (index) {
          if (index == _index) return;
          setState(() => _index = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu_outlined),
            activeIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
