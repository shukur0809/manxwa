import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'page1_screen.dart';
import 'page2_screen.dart';
import 'page3_screen.dart';
import 'page4_screen.dart';
import 'profile_screen.dart';

// CONTROLLER
class HomeController extends GetxController {
  final currentIndex = 0.obs;
  
  final screens = const [
    ManhwaHomeScreen(),
    Page2Screen(),
    Page3Screen(),
    Page4Screen(),
    ProfileScreen(),
  ];
  
  void changePage(int index) {
    currentIndex.value = index;
  }
}

// SCREEN
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      body: Obx(() => controller.screens[controller.currentIndex.value]),
      bottomNavigationBar: Obx(() => Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changePage,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.black,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded, size: 26),
              activeIcon: Icon(Icons.home_rounded, size: 28),
              label: 'Bosh',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_rounded, size: 26),
              activeIcon: Icon(Icons.explore_rounded, size: 28),
              label: 'Kashf',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded, size: 26),
              activeIcon: Icon(Icons.favorite_rounded, size: 28),
              label: 'Sevimli',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_rounded, size: 26),
              activeIcon: Icon(Icons.notifications_rounded, size: 28),
              label: 'Xabar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded, size: 26),
              activeIcon: Icon(Icons.person_rounded, size: 28),
              label: 'Profil',
            ),
          ],
        ),
      )),
    );
  }
}