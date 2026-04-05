import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/Sliding.dart';
import '../../providers/activity_summary.dart';
import '../../providers/tracking_provider.dart';

const Color themeColor = Color(0xFF03A9F4); // Flutter Light Blue

class TrackScreen extends ConsumerStatefulWidget {
  const TrackScreen({super.key});

  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> {
  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(activitySummaryProvider).value;
    final isTracking = ref.watch(trackingStateProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Placeholder for Map / Background
          Container(color: Colors.grey[200]),
          
          Positioned(
            top: 50.h,
            left: 20.w,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => context.goNamed('apphome'),
              ),
            ),
          ),

          if (summary != null)
            SlidingStatsPanel(
              steps: summary.totalSteps,
              distance: summary.totalLocation,
              calories: summary.totalCalories.toInt(),
              timeElapsed: Duration(minutes: summary.totalTime),
              onStop: () {
                ref.read(trackingStateProvider.notifier).state = false;
                context.goNamed('apphome');
              },
            ),
        ],
      ),
    );
  }
}
