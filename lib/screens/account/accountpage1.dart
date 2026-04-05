import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tarckfit/data/prefs_hive_service.dart';
import 'package:tarckfit/main.dart';
import 'package:tarckfit/providers/auth_provider.dart';
import 'package:tarckfit/screens/account/preferences.dart';
import 'package:tarckfit/screens/account/water_tracker.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue

class AccountPage1 extends ConsumerStatefulWidget {
  const AccountPage1({super.key});

  @override
  ConsumerState<AccountPage1> createState() => _AccountPage1State();
}

class _AccountPage1State extends ConsumerState<AccountPage1> {
  void _showLogoutPopup() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 295.h,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Logout",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Divider(thickness: 1.h),
                    ),
                    Padding(
                      padding: EdgeInsets.all(29.w),
                      child: Text(
                        "Are you sure you want to log out?",
                        style: TextStyle(
                          fontSize: 18.3.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Divider(thickness: 1.h),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 150.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(26.r),
                          ),
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel", style: TextStyle(color: Colors.black)),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          width: 150.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: themeColor,
                            borderRadius: BorderRadius.circular(26.r),
                          ),
                          child: TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              await FirebaseAuth.instance.signOut();
                              await GoogleSignIn().signOut();
                              GoRouter.of(context).goNamed('splash');
                            },
                            child: const Text("Yes, Logout", style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      bottomNavigationBar: _buildBottomNavigationBar(),
      appBar: AppBar(
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.only(left: 20.w),
          child: GestureDetector(
            onTap: () => GoRouter.of(context).push('/apphome'),
            child: Image.asset("assets/icons/foot.png", height: 24.h, width: 24.w, color: themeColor),
          ),
        ),
        title: Center(
          child: Text(
            "Account",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21.sp),
          ),
        ),
        actions: [
          Icon(Icons.more_vert, size: 24.sp),
          SizedBox(width: 12.w),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            children: [
              /// Upgrade Plan
              Card(
                color: themeColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                child: ListTile(
                  onTap: () => GoRouter.of(context).pushNamed('planupgrade'),
                  leading: Image.asset("assets/images/crown.png", height: 40.h),
                  title: Text("Upgrade Plan Now!", style: TextStyle(color: Colors.white, fontSize: 16.sp)),
                  subtitle: Text("Enjoy all the benefits and explore more possibilities", style: TextStyle(color: Colors.white70, fontSize: 11.sp)),
                ),
              ),
              SizedBox(height: 12.h),

              /// Dark Mode Toggle
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                child: SwitchListTile(
                  title: const Text("Dark Mode"),
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: themeColor),
                  value: isDark,
                  activeColor: themeColor,
                  onChanged: (val) {
                    ref.read(themeProvider.notifier).state = val ? ThemeMode.dark : ThemeMode.light;
                    HiveService2.setPreference('isDarkMode', val);
                  },
                ),
              ),
              SizedBox(height: 12.h),

              /// Trackers
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                child: Column(
                  children: [
                    SettingsTile(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Screen47())),
                      icon: Icons.water_drop,
                      iconColor: Colors.blue,
                      title: "Water Tracker",
                    ),
                    SettingsTile(
                      onTap: () => GoRouter.of(context).push('/weighttracker'),
                      icon: Icons.monitor_weight,
                      iconColor: Colors.orange,
                      title: "Weight Tracker",
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              /// Settings
              Column(
                children: [
                  SettingsTile(icon: Icons.person_outline, title: "Personal Info", onTap: () => GoRouter.of(context).pushNamed('personalinfo')),
                  SettingsTile(icon: Icons.credit_card, title: "Payment Methods", onTap: () => GoRouter.of(context).pushNamed('accpay')),
                  SettingsTile(icon: Icons.help_outline, title: "Help & Support", onTap: () => GoRouter.of(context).pushNamed('helpandsupp')),
                  SettingsTile(
                    icon: Icons.logout,
                    title: "Logout",
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: _showLogoutPopup,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: themeColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      currentIndex: 4,
      items: [
        _navItem('Home', 'home_icon.png', 'apphome', 0),
        _navItem('Track', 'track.png', '/track', 1),
        _navItem('Report', 'report.png', 'report', 2),
        _navItem('History', 'history.png', 'history', 3),
        _navItem('Account', 'account.png', 'acccountpage', 4),
      ],
    );
  }

  BottomNavigationBarItem _navItem(String label, String iconPath, String route, int index) {
    return BottomNavigationBarItem(
      icon: InkWell(
        onTap: () => GoRouter.of(context).pushNamed(route),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Image.asset('assets/icons/$iconPath', height: 24.h, color: index == 4 ? themeColor : Colors.grey),
        ),
      ),
      label: label,
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? iconColor;
  final Color? textColor;
  final VoidCallback? onTap;

  const SettingsTile({super.key, required this.icon, required this.title, this.iconColor, this.textColor, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Theme.of(context).iconTheme.color, size: 24.sp),
      title: Text(title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: textColor)),
      trailing: title != "Logout" ? Icon(Icons.chevron_right, size: 22.sp) : null,
      onTap: onTap,
    );
  }
}
