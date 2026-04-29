import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/utils/app_logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.event('SmartTrack App Boot Sequence Initiated');

  // ── System UI Overlay ────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFF0B1120),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // ── Portrait-only orientation ────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Initialize Hive ──────────────────────────────────────────────────
  await Hive.initFlutter();

  // ── Pre-load Google Fonts ────────────────────────────────────────────
  // Allow runtime fetching so fonts load on physical devices without bundling
  GoogleFonts.config.allowRuntimeFetching = true;

  AppLogger.info('Dependencies initialized. Starting Flutter Engine.');
  runApp(
    const ProviderScope(
      child: AttendTrackApp(),
    ),
  );
}

class AttendTrackApp extends ConsumerWidget {
  const AttendTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'SmartTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
      builder: (context, child) {
        // Global error boundary — prevents white screen on render errors
        return MediaQuery(
          // Enforce font scaling limits for consistency
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context).clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
