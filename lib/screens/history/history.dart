import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/activiy_hive.dart';
import '../../data/hive_service.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue

class Screen34 extends StatefulWidget {
  const Screen34({super.key});

  @override
  State<Screen34> createState() => _Screen34State();
}

class _Screen34State extends State<Screen34> {
  Map<String, List<Map<String, dynamic>>> historyData = {};

  @override
  void initState() {
    super.initState();
    _loadHistoryFromHive();
  }

  Future<void> _loadHistoryFromHive() async {
    final grouped = HiveActivityService.getGroupedSortedActivities();
    final Map<String, List<Map<String, dynamic>>> converted = {};

    final now = DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);

    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    for (final date in sortedKeys) {
      final activities = grouped[date]!;
      String displayDate;

      if (date == todayKey) {
        displayDate = "Today";
      } else {
        final parsed = DateFormat('yyyy-MM-dd').parse(date);
        displayDate = DateFormat('EEEE,MMM dd,yyyy').format(parsed);
      }

      final reversedActivities = activities.reversed.toList();

      converted[displayDate] = reversedActivities.map((a) {
        return {
          "steps": a.steps,
          "time": a.time.toString(),
          "calories": a.calories,
          "location": a.location.toString(),
        };
      }).toList();
    }

    if (mounted) {
      setState(() {
        historyData = converted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyKeys = historyData.keys.toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.only(left: 26.w),
          child: GestureDetector(
            onTap: () => GoRouter.of(context).pushNamed('apphome'),
            child: Image.asset("assets/icons/foot.png", height: 24.h, width: 23.w, color: themeColor),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 24.w),
            child: Icon(Icons.more_vert, size: 22.sp),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("History", style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: historyData.isEmpty
          ? const Center(child: CircularProgressIndicator(color: themeColor))
          : ListView.builder(
        itemCount: historyKeys.length,
        itemBuilder: (BuildContext context, int outerIndex) {
          final date = historyKeys[outerIndex];
          final entries = historyData[date]!;

          return Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 22.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.grey[400] : const Color(0xffADAEAE),
                  ),
                ),
                SizedBox(height: 13.h),
                ListView.builder(
                  itemCount: entries.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (BuildContext context, int innerIndex) {
                    final entry = entries[innerIndex];
                    final entryKey = "$date-${entry["steps"]}-${entry["time"]}-${entry["calories"]}-${entry["location"]}";

                    return Slidable(
                      key: ValueKey(entryKey),
                      endActionPane: ActionPane(
                        motion: const ScrollMotion(),
                        extentRatio: 0.25,
                        children: [
                          CustomSlidableAction(
                            onPressed: (_) async {
                              // Delete logic remains same
                              setState(() {
                                entries.removeAt(innerIndex);
                                if (entries.isEmpty) historyData.remove(date);
                              });
                            },
                            backgroundColor: const Color(0xfff6e4e1),
                            borderRadius: BorderRadius.circular(8.r),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete_outline, color: Colors.red, size: 24.sp),
                                SizedBox(height: 4.h),
                                Text("Delete", style: GoogleFonts.inter(fontSize: 12.sp, color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? Theme.of(context).cardColor : Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 22.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _iconText("assets/icons/steps.png", entry["steps"].toString(), color: themeColor),
                                  _iconText("assets/icons/clock.png", entry["time"].toString(), isTime: true, color: Colors.orange),
                                  _iconText("assets/icons/fire.png", entry["calories"].toString(), color: Colors.red),
                                  _iconText("assets/icons/location.png", entry["location"].toString(), color: Colors.green),
                                ],
                              ),
                            ),
                            if (innerIndex < entries.length - 1)
                              Divider(thickness: 1.h, height: 1.h, endIndent: 20.w, indent: 20.w),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _iconText(String assetPath, String value, {bool isTime = false, required Color color}) {
    String formattedValue;

    if (isTime) {
      final totalMinutes = int.tryParse(value);
      if (totalMinutes != null) {
        final hours = totalMinutes ~/ 60;
        final minutes = totalMinutes % 60;
        formattedValue = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
      } else {
        formattedValue = value;
      }
    } else if (assetPath.contains('location')) {
      final distance = double.tryParse(value);
      formattedValue = distance != null ? distance.toStringAsFixed(2) : value;
    } else {
      formattedValue = int.tryParse(value) != null
          ? NumberFormat.decimalPattern().format(int.parse(value))
          : value;
    }

    return Row(
      children: [
        Image.asset(assetPath, height: 19.h, width: 16.w, color: color),
        SizedBox(width: 8.w),
        Text(
          formattedValue,
          style: GoogleFonts.inter(fontSize: 16.6.sp, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: themeColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      currentIndex: 3,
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
          child: Image.asset('assets/icons/$iconPath', height: 24.h, color: index == 3 ? themeColor : Colors.grey),
        ),
      ),
      label: label,
    );
  }
}
