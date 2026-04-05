import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tarckfit/screens/account/water_tracker_settings.dart';
import 'package:tarckfit/widgets/droplet.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue
const Color lightThemeColor = Color(0xFFE1F5FE);

class Screen47 extends StatefulWidget {
  const Screen47({super.key});

  @override
  State<Screen47> createState() => _Screen47State();
}

class _Screen47State extends State<Screen47> {
  final List<String> days = ["16", "17", "18", "19", "20", "21", "22"];
  final List<double> values = [3000, 2750, 1200, 4000, 1800, 2400, 3200];

  int? touchedIndex;

  double currentIntake = 1750;
  double dailyGoal = 4000;
  bool isDrinking = false;

  Future<void> startDrinking() async {
    if (isDrinking) return;
    setState(() => isDrinking = true);

    double targetIntake = (currentIntake + 250).clamp(0, dailyGoal);
    while (currentIntake < targetIntake) {
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() {
        currentIntake = (currentIntake + 25).clamp(0, dailyGoal);
      });
    }

    setState(() => isDrinking = false);
  }

  @override
  Widget build(BuildContext context) {
    double percentage = (currentIntake / dailyGoal) * 100;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: InkWell(
            onTap: () {
              GoRouter.of(context).pushNamed('acccountpage');
            },
            child: Icon(Icons.arrow_back, size: 24.sp)),
        title: Text(
          "Water Tracker",
          style: GoogleFonts.inter(fontSize: 22.sp, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: IconButton(
              icon: Icon(Icons.settings_outlined, size: 25.sp),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Screen49()),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 30.h),
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? Theme.of(context).cardColor : Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  TearDropFill(fillPercent: percentage / 100, scale: 1.4),
                  SizedBox(height: 20.h),
                  Text("${percentage.toStringAsFixed(0)}%",
                      style: GoogleFonts.inter(
                          fontSize: 32.sp, fontWeight: FontWeight.w800, color: themeColor)),
                  SizedBox(height: 8.h),
                  Text("${currentIntake.toInt()} / ${dailyGoal.toInt()} ml",
                      style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.w500)),
                  SizedBox(height: 25.h),
                  SizedBox(
                    height: 55.h,
                    width: 180.w,
                    child: ElevatedButton(
                      onPressed: startDrinking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDrinking ? lightThemeColor : themeColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28.r),
                          side: isDrinking ? const BorderSide(color: themeColor, width: 2) : BorderSide.none,
                        ),
                        elevation: isDrinking ? 0 : 4,
                      ),
                      child: Text(
                        isDrinking ? "Drinking..." : "Drink",
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          color: isDrinking ? themeColor : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              height: 280.h,
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: isDark ? Theme.of(context).cardColor : Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chartHeight = 175.h;
                  final chartWidth = constraints.maxWidth - 40.w;
                  final barSpace = chartWidth / values.length;

                  return Stack(
                    children: [
                      Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Weekly Statistics", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
                          ),
                          SizedBox(height: 30.h),
                          SizedBox(
                            height: chartHeight,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 4000,
                                gridData: FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  handleBuiltInTouches: false,
                                  touchCallback: (event, response) {
                                    if (response != null &&
                                        response.spot != null &&
                                        event.isInterestedForInteractions) {
                                      setState(() {
                                        touchedIndex =
                                            response.spot!.touchedBarGroupIndex;
                                      });
                                    } else {
                                      setState(() {
                                        touchedIndex = null;
                                      });
                                    }
                                  },
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40.w,
                                      interval: 1000,
                                      getTitlesWidget: (value, meta) {
                                        if (value % 1000 == 0) {
                                          return Text("${value ~/ 1000}k",
                                              style: TextStyle(fontSize: 12.sp));
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        if (value.toInt() >= 0 &&
                                            value.toInt() < days.length) {
                                          return Text(days[value.toInt()],
                                              style: TextStyle(fontSize: 12.sp));
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                  rightTitles:
                                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles:
                                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                barGroups: values
                                    .asMap()
                                    .map((i, val) => MapEntry(
                                  i,
                                  BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: val,
                                        width: 25.w,
                                        color: touchedIndex == i
                                            ? themeColor
                                            : themeColor.withOpacity(0.4),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(8.r),
                                          topRight: Radius.circular(8.r),
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                                    .values
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (touchedIndex != null)
                        Positioned(
                          left: (touchedIndex! * barSpace) + (barSpace / 2) + 17.w,
                          bottom: (values[touchedIndex!] / 4000 * chartHeight),
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: themeColor,
                            ),
                            child: Container(
                              height: 40.h,
                              width: 35.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: Center(
                                child: Text(
                                  "${values[touchedIndex!].toInt()}\nml",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.bold,
                                    color: themeColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
