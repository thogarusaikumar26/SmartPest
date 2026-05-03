import 'package:flutter/material.dart';
import 'package:smartpest/pages/home_page.dart';
import 'package:smartpest/pages/pest_detect_page.dart';
import 'package:smartpest/pages/history_page.dart';
import 'package:smartpest/pages/profile_page.dart';

class SmartPestFooter extends StatelessWidget {
  final int currentIndex;

  const SmartPestFooter({
    Key? key,
    required this.currentIndex,
  }) : super(key: key);

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget page;
    switch (index) {
      case 0:
        page = const HomePage();
        break;
      case 1:
        page = PestDetectPage();
        break;
      case 2:
        page = HistoryPage();
        break;
      case 3:
        page = const ProfilePage();
        break;
      default:
        page = const HomePage();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _onItemTapped(context, index),
      backgroundColor: const Color.fromARGB(255, 49, 97, 49),
      selectedItemColor: const Color.fromARGB(255, 1, 51, 1),
      unselectedItemColor: const Color.fromARGB(255, 246, 244, 244),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.camera_alt_outlined), label: "Detect"),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
      ],
    );
  }
}
