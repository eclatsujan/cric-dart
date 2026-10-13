import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import 'clubs_screen.dart';
import 'home_screen.dart';
import 'fixtures_screen.dart';
import 'players_screen.dart';
import 'placeholder_screen.dart';
import 'match_hub_screen.dart';

class AppMenuItem {
  const AppMenuItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

const _menuItems = [
  AppMenuItem('Home', Icons.home_outlined),
  AppMenuItem('Live Matches', Icons.live_tv_outlined),
  AppMenuItem('Fixtures', Icons.event_outlined),
  AppMenuItem('Results', Icons.emoji_events_outlined),
  AppMenuItem('Clubs', Icons.groups_outlined),
  AppMenuItem('Players', Icons.person_outline),
  AppMenuItem('Notifications', Icons.notifications_outlined),
  AppMenuItem('Search', Icons.search),
  AppMenuItem('Profile', Icons.person_outline),
  AppMenuItem('Settings', Icons.settings_outlined),
  AppMenuItem('Help & Support', Icons.help_outline),
];

class AppMenuScreen extends StatefulWidget {
  const AppMenuScreen({super.key});

  @override
  State<AppMenuScreen> createState() => _AppMenuScreenState();
}

class _AppMenuScreenState extends State<AppMenuScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 700 && size.height >= 900;
    final content = _buildDestination(_selectedIndex);

    return Scaffold(
      body: isWide
          ? Row(
              children: [
                _buildRail(),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: isWide ? null : _buildBottomNavigationBar(),
    );
  }

  Widget _buildRail() {
    final compactHeight = MediaQuery.sizeOf(context).height < 600;
    return NavigationRail(
      selectedIndex: _selectedIndex < 5 ? _selectedIndex : null,
      onDestinationSelected: _select,
      labelType: compactHeight
          ? NavigationRailLabelType.selected
          : NavigationRailLabelType.all,
      leading: compactHeight
          ? null
          : const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: FlutterLogo(size: 32),
            ),
      trailing: compactHeight
          ? null
          : TextButton.icon(
              onPressed: _showMoreMenu,
              icon: const Icon(Icons.more_horiz),
              label: const Text('More'),
            ),
      destinations: _menuItems
          .take(5)
          .map(
            (item) => NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.icon),
              label: Text(item.label),
            ),
          )
          .toList(),
    );
  }

  Widget _buildBottomNavigationBar() {
    const primaryIndexes = [0, 1, 2, 4];
    return NavigationBar(
      selectedIndex: primaryIndexes.contains(_selectedIndex)
          ? primaryIndexes.indexOf(_selectedIndex)
          : 4,
      onDestinationSelected: (index) {
        if (index == 4) {
          _showMoreMenu();
        } else {
          _select(primaryIndexes[index]);
        }
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.live_tv_outlined),
          label: 'Matches',
        ),
        NavigationDestination(
            icon: Icon(Icons.event_outlined), label: 'Fixtures'),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          label: 'Clubs',
        ),
        NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
      ],
    );
  }

  Widget _buildDestination(int index) {
    if (index == 0) return const HomeContent();
    if (index == 4) return const ClubsScreen();
    if (index == 2) return const FixturesScreen();
    if (index == 1) return const LiveMatchesScreen();
    if (index == 3) return const ResultsScreen();
    if (index == 5) return const PlayersScreen();
    return PlaceholderScreen(title: _menuItems[index].label);
  }

  void _select(int index) => setState(() => _selectedIndex = index);

  void _showMoreMenu() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var index = 5; index < _menuItems.length; index++)
              ListTile(
                leading: Icon(_menuItems[index].icon),
                title: Text(_menuItems[index].label),
                onTap: () {
                  Navigator.pop(context);
                  _select(index);
                },
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign Out'),
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    final authService = context.read<AuthService>();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              authService.logout();
              Navigator.pop(context);
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
