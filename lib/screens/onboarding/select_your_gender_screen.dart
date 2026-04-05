import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tarckfit/data/prefs_hive_service.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue
const Color lightThemeColor = Color(0xFFE1F5FE);

class GenderSelectionScreen extends StatefulWidget {
  const GenderSelectionScreen({super.key});

  @override
  State<GenderSelectionScreen> createState() => _GenderSelectionScreenState();
}

class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
  String? _selectedGender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: 20.h, left: 10.w),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black, size: 28.sp),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              "Tell us about yourself",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 34.sp, fontWeight: FontWeight.w900, color: Colors.black),
            ),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Text(
                "To give you a better experience we need to know your gender",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18.sp, color: Colors.grey[600], height: 1.4),
              ),
            ),
            const Spacer(),
            // MASSIVE Gender Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildGenderCard("Male", "assets/images/gender_man.png", "Male"),
                SizedBox(width: 20.w),
                _buildGenderCard("Female", "assets/images/gender_woman.png", "Female"),
              ],
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
              child: ElevatedButton(
                onPressed: _selectedGender != null
                    ? () async {
                        await HiveService2.setPreference('gender', _selectedGender);
                        context.goNamed('onboarding');
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  minimumSize: Size(double.infinity, 65.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35.r),
                  ),
                  elevation: 8,
                  shadowColor: themeColor.withOpacity(0.5),
                ),
                child: Text(
                  "Continue",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 22.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderCard(String label, String assetPath, String value) {
    bool isSelected = _selectedGender == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 170.w,
          height: 320.h,
          decoration: BoxDecoration(
            color: isSelected ? lightThemeColor : Colors.grey[50],
            borderRadius: BorderRadius.circular(40.r),
            border: Border.all(
              color: isSelected ? themeColor : Colors.grey[200]!,
              width: 4.w,
            ),
            boxShadow: isSelected ? [
              BoxShadow(color: themeColor.withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 12))
            ] : [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                assetPath,
                height: 180.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 25.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? themeColor : Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
