import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const themeColor = Color(0xFF03A9F4); // Flutter Light Blue

class CustomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomNavBar({super.key, required this.currentIndex});

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        context.goNamed('apphome');
        break;
      case 1:
        context.goNamed('track');
        break;
      case 2:
        context.goNamed('report');
        break;
      case 3:
        context.goNamed('history');
        break;
      case 4:
        context.goNamed('accountpage');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) => _onItemTapped(context, index),
      selectedItemColor: themeColor,
      unselectedItemColor: const Color(0xFF9E9E9E),
      showUnselectedLabels: true,
      selectedLabelStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w400),
      items: [
        BottomNavigationBarItem(
          icon: _buildIcon('assets/icons/home.png', 0),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: _buildIcon('assets/icons/track.png', 1),
          label: 'Track',
        ),
        BottomNavigationBarItem(
          icon: _buildIcon('assets/icons/report.png', 2),
          label: 'Report',
        ),
        BottomNavigationBarItem(
          icon: _buildIcon('assets/icons/history.png', 3),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: _buildIcon('assets/icons/profile.png', 4),
          label: 'Account',
        ),
      ],
    );
  }

  Widget _buildIcon(String assetPath, int index) {
    return Image.asset(
      assetPath,
      width: 24.w,
      height: 24.w,
      color: currentIndex == index ? themeColor : const Color(0xFF9E9E9E),
    );
  }
}
