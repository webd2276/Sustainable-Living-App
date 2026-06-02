import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const destinations = [
    _ShellDestination('/home', Icons.dashboard_outlined, 'Home'),
    _ShellDestination('/carbon', Icons.co2_outlined, 'Carbon'),
    _ShellDestination('/challenges', Icons.emoji_events_outlined, 'Goals'),
    _ShellDestination('/products', Icons.shopping_bag_outlined, 'Shop'),
    _ShellDestination('/community', Icons.forum_outlined, 'Community'),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = destinations.indexWhere(
      (destination) => location.startsWith(destination.path),
    );
    final currentIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final width = MediaQuery.sizeOf(context).width;

    if (width >= 900) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) =>
                  context.go(destinations[index].path),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    label: Text(destination.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => context.go(destinations[index].path),
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination(this.path, this.icon, this.label);

  final String path;
  final IconData icon;
  final String label;
}
