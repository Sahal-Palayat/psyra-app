import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        context.go(NavigationRoutes.dashboard);
        break;
      case 1:
        context.go(NavigationRoutes.assessment);
        break;
      case 4:
        context.go(NavigationRoutes.profile);
        break;
      // Note: Add logic for other tabs (Assessment, Therapists, Chat) here when ready.
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) => _onItemTapped(context, index),
      selectedItemColor: Colors.teal,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(
            icon: Icon(Icons.assessment), label: "Assessment"),
        BottomNavigationBarItem(
            icon: Icon(Icons.people), label: "Therapists"),
        BottomNavigationBarItem(
            icon: Icon(Icons.chat), label: "Chat"),
        BottomNavigationBarItem(
            icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}