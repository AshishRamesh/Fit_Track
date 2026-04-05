import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tarckfit/data/prefs_hive_service.dart';

import '../../widgets/loader.dart';
import '../../providers/auth_provider.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameController = TextEditingController();

  void _showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SpinningArcLoader(size: 55),
                SizedBox(height: 20.h),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleGoogleSignIn(BuildContext context, WidgetRef ref) async {
    _showLoadingDialog(context, "Signing in with Google...");
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        Navigator.pop(context); // user canceled
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 🔹 Sign in with Firebase
      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      Navigator.pop(context); // Close loading dialog

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User info not found")),
        );
        return;
      }

      // 🔹 Check Firestore for onboarding data
      final docRef =
      FirebaseFirestore.instance.collection('users').doc(user.uid);
      final docSnap = await docRef.get();

      if (docSnap.exists && (docSnap.data()?['age'] != 0)) {
        // ✅ Existing user with onboarding data → go home
        debugPrint("✅ Onboarding data found. Redirecting to home...");
        if (context.mounted) {
          context.goNamed('apphome');
        }
      } else {
        // 🆕 New user or missing onboarding → go to onboarding
        debugPrint("🆕 No onboarding data. Redirecting to gender screen...");
        if (context.mounted) {
          context.goNamed('gender');
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("❌ Google Sign-in error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google sign-in failed: $e")),
      );
    }
  }

  void _handleSkip() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text("Enter your name"),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Your Name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.isNotEmpty) {
                await HiveService2.setPreference('userName', _nameController.text.trim());
                await HiveService2.setPreference('isGuest', true);
                if (mounted) {
                  Navigator.pop(context);
                  context.goNamed('gender');
                }
              }
            },
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // ✅ Auto-redirect if already authenticated
    if (authState.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) return;

        final docSnap = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (docSnap.exists && (docSnap.data()?['age'] != null)) {
          if (context.mounted) context.goNamed('apphome');
        } else {
          if (context.mounted) context.goNamed('gender');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue
    const Color lightThemeColor = Color(0xFFE1F5FE);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _handleSkip,
            child: Text(
              "Skip",
              style: TextStyle(
                color: themeColor,
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              margin: EdgeInsets.only(top: 16.h),
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
              child: Image.asset(
                'assets/images/trackfit_logo.png',
                height: 65.h,
                color: themeColor, // Apply blue color to logo
              ),
            ),
            SizedBox(height: 16.h),
            Column(
              children: [
                Text(
                  'Let\'s Get Started!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28.6.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Let\'s dive into your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.6.sp,
                    color: const Color.fromRGBO(139, 139, 139, 1),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSocialButton(
                  icon: 'assets/images/google.png',
                  text: 'Continue with Google',
                  onPressed: () => _handleGoogleSignIn(context, ref),
                ),
                SizedBox(height: 12.h),
                _buildSocialButton(
                  icon: 'assets/images/apple.png',
                  text: 'Continue with Apple',
                  onPressed: () {},
                ),
                SizedBox(height: 12.h),
                _buildSocialButton(
                  icon: 'assets/images/facebook.png',
                  text: 'Continue with Facebook',
                  onPressed: () {},
                ),
                SizedBox(height: 12.h),
                _buildSocialButton(
                  icon: 'assets/images/twitter.png',
                  text: 'Continue with Twitter',
                  onPressed: () {},
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton(
                  onPressed: () {
                    GoRouter.of(context).pushNamed("signup");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    side: const BorderSide(
                      color: themeColor,
                    ),
                  ),
                  child: Text(
                    'Sign up',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.4.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                OutlinedButton(
                  onPressed: () {
                    GoRouter.of(context).pushNamed("signin");
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 40.h),
                    backgroundColor: lightThemeColor,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    side: const BorderSide(color: lightThemeColor),
                  ),
                  child: Text(
                    'Sign in',
                    style: TextStyle(
                      color: themeColor,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            Text(
              'Privacy Policy Terms of Service',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5.sp,
                color: const Color.fromRGBO(139, 139, 139, 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required String icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28.r),
        ),
        side: const BorderSide(color: Color.fromRGBO(235, 235, 236, 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Image.asset(icon, height: 23.h),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.6.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(width: 23.w),
        ],
      ),
    );
  }
}
