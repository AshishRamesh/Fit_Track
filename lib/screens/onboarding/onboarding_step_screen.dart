import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tarckfit/data/prefs_hive_service.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue
const Color lightThemeColor = Color(0xFFE1F5FE);

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Data state
  int _selectedAge = 25;
  int _selectedWeight = 70;
  String _weightUnit = "Kg";
  int _selectedHeight = 170;
  String _heightUnit = "Cm";
  String _selectedActivity = "Sedentary";
  int _selectedGoal = 6000;

  final List<String> _activityLevels = [
    "Sedentary",
    "Lightly Active",
    "Moderately Active",
    "Very Active",
    "Extra Active"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black, size: 28.sp),
          onPressed: () {
            if (_currentStep > 0) {
              _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 5,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(themeColor),
            minHeight: 8.h,
          ),
        ),
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Text("${_currentStep + 1}/5", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16.sp)),
            ),
          )
        ],
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentStep = index),
        children: [
          _buildAgeStep(),
          _buildWeightStep(),
          _buildHeightStep(),
          _buildActivityStep(),
          _buildGoalStep(),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
        child: ElevatedButton(
          onPressed: _handleNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: themeColor,
            minimumSize: Size(double.infinity, 65.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35.r)),
            elevation: 8,
          ),
          child: Text(
            _currentStep == 4 ? "Finish" : "Next",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22.sp),
          ),
        ),
      ),
    );
  }

  void _handleNext() async {
    if (_currentStep < 4) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      // Save everything to Hive
      await HiveService2.setPreference('age', _selectedAge);
      await HiveService2.setPreference('weight', _selectedWeight);
      await HiveService2.setPreference('weightUnit', _weightUnit);
      await HiveService2.setPreference('height', _selectedHeight);
      await HiveService2.setPreference('heightUnit', _heightUnit);
      await HiveService2.setPreference('activityLevel', _selectedActivity);
      await HiveService2.setPreference('stepGoal', _selectedGoal);
      
      context.goNamed('apphome');
    }
  }

  Widget _buildStepTitle(String title, String subtitle) {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Text(title, style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.w900)),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 40.w),
          child: Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 18.sp, color: Colors.grey[600], height: 1.4)),
        ),
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _buildWheelPicker({required int min, required int max, required int initial, required ValueChanged<int> onChanged, String? suffix}) {
    return SizedBox(
      height: 300.h,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 80.h,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) => onChanged(min + index),
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: max - min + 1,
          builder: (context, index) {
            final value = min + index;
            final isSelected = value == initial;
            return Center(
              child: Text(
                "$value${suffix ?? ''}",
                style: TextStyle(
                  fontSize: isSelected ? 48.sp : 32.sp,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w400,
                  color: isSelected ? themeColor : Colors.grey[300],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildUnitToggle(String unit1, String unit2, String current, ValueChanged<String> onChanged) {
    return Container(
      width: 160.w,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(30.r)),
      child: Row(
        children: [
          _unitButton(unit1, current == unit1, () => onChanged(unit1)),
          _unitButton(unit2, current == unit2, () => onChanged(unit2)),
        ],
      ),
    );
  }

  Widget _unitButton(String label, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? themeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(25.r),
          ),
          child: Center(
            child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildAgeStep() {
    return Column(
      children: [
        _buildStepTitle("How old are you?", "This helps us calculate your personalized goal"),
        _buildWheelPicker(min: 10, max: 100, initial: _selectedAge, onChanged: (val) => setState(() => _selectedAge = val)),
      ],
    );
  }

  Widget _buildWeightStep() {
    return Column(
      children: [
        _buildStepTitle("What is your weight?", "We use this to track your calorie burn"),
        _buildUnitToggle("Kg", "Lbs", _weightUnit, (val) => setState(() => _weightUnit = val)),
        SizedBox(height: 30.h),
        _buildWheelPicker(min: 30, max: 200, initial: _selectedWeight, onChanged: (val) => setState(() => _selectedWeight = val)),
      ],
    );
  }

  Widget _buildHeightStep() {
    return Column(
      children: [
        _buildStepTitle("How tall are you?", "Used for better distance accuracy"),
        _buildUnitToggle("Cm", "In", _heightUnit, (val) => setState(() => _heightUnit = val)),
        SizedBox(height: 30.h),
        _buildWheelPicker(min: 100, max: 250, initial: _selectedHeight, onChanged: (val) => setState(() => _selectedHeight = val)),
      ],
    );
  }

  Widget _buildActivityStep() {
    return Column(
      children: [
        _buildStepTitle("Activity Level", "How active are you normally?"),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            itemCount: _activityLevels.length,
            itemBuilder: (context, index) {
              final level = _activityLevels[index];
              final isSelected = _selectedActivity == level;
              return GestureDetector(
                onTap: () => setState(() => _selectedActivity = level),
                child: Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: isSelected ? lightThemeColor : Colors.grey[50],
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: isSelected ? themeColor : Colors.grey[200]!, width: 2.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(level, style: TextStyle(fontSize: 18.sp, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? themeColor : Colors.black87)),
                      if (isSelected) const Icon(Icons.check_circle, color: themeColor),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGoalStep() {
    return Column(
      children: [
        _buildStepTitle("Set your goal", "How many steps do you want to hit daily?"),
        _buildWheelPicker(min: 2000, max: 20000, initial: _selectedGoal, onChanged: (val) => setState(() => _selectedGoal = val), suffix: " steps"),
      ],
    );
  }
}
