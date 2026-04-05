import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tarckfit/data/prefs_hive_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      context.goNamed('apphome');
      return;
    }

    final isGuest = HiveService2.getPreference('isGuest') == true;
    final userName = HiveService2.getPreference('userName');

    if (isGuest && userName != null) {
      context.goNamed('apphome');
      return;
    }

    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    const Color brandBlue = Color(0xFF03A9F4); // Flutter Light Blue

    return Scaffold(
      backgroundColor: brandBlue,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(64.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              SizedBox(height: 32.h),
              Column(
                children: [
                  // Note: In a real app, you'd also want to update the logo asset itself
                  // or use a color filter if the logo is a simple path.
                  Image.asset(
                    'assets/images/trackfit_logo_white.png',
                    height: 130.h,
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    'TrackFit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36.7.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: ArcLoader(size: 75.w),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ArcLoader extends StatefulWidget {
  final double size;

  const ArcLoader({super.key, this.size = 60});

  @override
  State<ArcLoader> createState() => _ArcLoaderState();
}

class _ArcLoaderState extends State<ArcLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Transform.rotate(
          angle: _controller.value * 2 * math.pi,
          child: CustomPaint(
            size: Size(widget.size.w, widget.size.w),
            painter: _ArcPainter(strokeWidth: 8.w),
          ),
        );
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double strokeWidth;

  _ArcPainter({this.strokeWidth = 8});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width / 2) - strokeWidth / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final arcAngle = 280 * math.pi / 180;

    canvas.drawArc(
      rect,
      0,
      arcAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}
