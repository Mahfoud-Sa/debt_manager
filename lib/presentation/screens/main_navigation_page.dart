import 'package:flutter/material.dart';
import 'package:abdoon/features/bills/presentation/screens/bills_screen.dart';
import 'package:abdoon/features/items/presentation/screens/items_screen.dart';
import 'package:abdoon/features/settings/presentation/screens/settings_screen.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const BillsScreen(),
    const ItemsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt),
            label: l10n.translate('bills'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory),
            label: l10n.translate('items'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.translate('settings'),
          ),
        ],
      ),
    );
  }
}
