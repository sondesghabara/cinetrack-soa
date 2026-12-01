import 'package:flutter/material.dart';
import 'discover_page.dart';
import 'my_list_page.dart';
import 'profile_page.dart';
import 'search_page.dart';

/// Structure principale : barre de navigation inférieure à 4 onglets.
class HomeShell extends StatefulWidget {
  final String email;
  const HomeShell({super.key, required this.email});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  late final List<Widget> pages = [
    DiscoverPage(email: widget.email),
    SearchPage(email: widget.email),
    MyListPage(email: widget.email),
    ProfilePage(email: widget.email),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Découvrir'),
          NavigationDestination(
              icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Ma liste'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}
