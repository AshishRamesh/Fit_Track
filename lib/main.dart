import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:tarckfit/data/hive_service.dart';
import 'package:tarckfit/routes/app_route.dart';

import 'data/activiy_hive.dart';
import 'data/prefs_hive_service.dart';
import 'firebase_options.dart';

// ✅ Provider for Theme Mode
final themeProvider = StateProvider<ThemeMode>((ref) {
  final isDark = HiveService2.getPreference('isDarkMode') == true;
  return isDark ? ThemeMode.dark : ThemeMode.light;
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter(); // ✅ Required for hive_flutter

  if (!Hive.isAdapterRegistered(ActivityAdapter().typeId)) {
    Hive.registerAdapter(ActivityAdapter());
  }

  await HiveActivityService.init();
  await HiveService2.initHive();
  await HiveActivityService.loadCustomSampleData();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  final MyAppRoutes _appRoutes = MyAppRoutes();

  MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return ScreenUtilInit(
      designSize: const Size(411, 914), // Base design size (e.g. Pixel 3 XL)
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03A9F4),
              primary: const Color(0xFF03A9F4),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: Colors.white,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF03A9F4),
              primary: const Color(0xFF03A9F4),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
          ),
          routerConfig: _appRoutes.router,
        );
      },
    );
  }
}
