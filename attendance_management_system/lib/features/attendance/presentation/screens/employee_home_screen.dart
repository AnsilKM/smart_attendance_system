import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/attendance_provider.dart';

class EmployeeHomeScreen extends ConsumerStatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  ConsumerState<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends ConsumerState<EmployeeHomeScreen> {
  final MapController _mapController = MapController();
  String? _capturedImagePath;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'GOOD MORNING';
    if (hour >= 12 && hour < 16) return 'GOOD AFTERNOON';
    if (hour >= 16 && hour < 21) return 'GOOD EVENING';
    return 'GOOD NIGHT';
  }

  void _recenterMap(LatLng position) {
    _mapController.move(position, 16);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final attendanceState = ref.watch(attendanceProvider);
    final record = attendanceState.todayRecord;
    final isCheckedIn = record?.checkInTime != null && record?.checkOutTime == null;

    final currentLatLng = attendanceState.currentPosition != null
        ? LatLng(attendanceState.currentPosition!.latitude,
            attendanceState.currentPosition!.longitude)
        : const LatLng(0, 0);

    // Listen for attendance status changes
    ref.listen(attendanceProvider, (previous, next) {
      if (next.status == AttendanceFlowStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(record?.checkInTime == null
                ? 'Welcome! Successfully checked in.'
                : 'Shift terminated. Great work today!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (next.status == AttendanceFlowStatus.error && next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Ambient Background Glows ────────────────────────────────
          Positioned(
            top: -100,
            right: -50,
            child: _GlowCircle(color: AppColors.primary.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _GlowCircle(color: AppColors.secondary.withValues(alpha: 0.05)),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Global Horizontal Progress ────────────────────────
                if (attendanceState.isLoading)
                  const LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 2,
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await ref.read(attendanceProvider.notifier).getTodayStatus();
                      await ref.read(attendanceProvider.notifier).updateCurrentPosition();
                    },
                    backgroundColor: AppColors.surface,
                    color: AppColors.primary,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      slivers: [
                        // ── Sleek Header ─────────────────────────────────────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_getGreeting(),
                                        style: AppTypography.overline.copyWith(
                                            color: AppColors.primary,
                                            letterSpacing: 3,
                                            fontWeight: FontWeight.bold)),
                                    const Gap(4),
                                    Text(user?.firstName ?? 'Employee',
                                        style: AppTypography.displaySmall.copyWith(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 28,
                                            letterSpacing: -0.5)),
                                  ],
                                ),
                                _NotificationButton(),
                              ],
                            ),
                          ),
                        ),

                        // ── Status Dashboard ────────────────────────────────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Main Status Card
                                _MainStatusCard(record: record, isCheckedIn: isCheckedIn),
                                const Gap(24),

                                // Map Section Header
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('LIVE LOCATION',
                                        style: AppTypography.overline.copyWith(
                                            color: AppColors.textHint,
                                            letterSpacing: 1.5)),
                                    if (attendanceState.currentAddress != null)
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(left: 12),
                                          child: Text(
                                            attendanceState.currentAddress!,
                                            style: AppTypography.labelSmall.copyWith(
                                                color: AppColors.primary,
                                                fontSize: 10),
                                            textAlign: TextAlign.right,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Gap(12),

                                // Integrated Map Container
                                _IntegratedMap(
                                  mapController: _mapController,
                                  currentLatLng: currentLatLng,
                                  onRecenter: () async {
                                    await ref.read(attendanceProvider.notifier).updateCurrentPosition();
                                    final latestPos = ref.read(attendanceProvider).currentPosition;
                                    if (latestPos != null) {
                                      _recenterMap(LatLng(latestPos.latitude, latestPos.longitude));
                                    }
                                  },
                                ),

                                const Gap(32),

                                // Image Preview & Actions
                                if (_capturedImagePath != null)
                                  _CapturedImagePreview(imagePath: _capturedImagePath!)
                                      .animate()
                                      .scale(curve: Curves.easeOutBack)
                                      .fadeIn(),

                                _ActionHub(
                                  isCheckedIn: isCheckedIn,
                                  isLoading: attendanceState.status == AttendanceFlowStatus.loading,
                                  hasCapturedImage: _capturedImagePath != null,
                                  onPressed: () async {
                                    if (record?.checkInTime == null) {
                                      if (_capturedImagePath == null) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Please verify your identity first'),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                        return;
                                      }
                                      final success = await ref
                                          .read(attendanceProvider.notifier)
                                          .checkIn(faceVerified: true);
                                      if (success) {
                                        setState(() => _capturedImagePath = null);
                                      }
                                    } else if (record?.checkOutTime == null) {
                                      await ref.read(attendanceProvider.notifier).checkOut();
                                    }
                                  },
                                  onCapture: () async {
                                    final result = await context.push(AppRoutes.faceScanner);
                                    if (result != null && result is String) {
                                      setState(() => _capturedImagePath = result);
                                    }
                                  },
                                ),

                                const Gap(100), // Space for bottom nav
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Supporting Components ───────────────────────────────────────────

class _GlowCircle extends StatelessWidget {
  final Color color;

  const _GlowCircle({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).blur(
        begin: const Offset(100, 100),
        end: const Offset(140, 140),
        duration: 8.seconds);
  }
}

class _MainStatusCard extends StatelessWidget {
  final dynamic record;
  final bool isCheckedIn;

  const _MainStatusCard({this.record, required this.isCheckedIn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 40,
              offset: const Offset(0, 20)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatusItem(
                label: 'CHECK IN',
                value: record?.checkInTime != null
                    ? DateFormat('hh:mm').format(record!.checkInTime!)
                    : '--:--',
                subLabel: 'AM',
                icon: Icons.login_rounded,
                color: AppColors.primary,
              ),
              Container(width: 1, height: 40, color: AppColors.border),
              _StatusItem(
                label: 'WORK HRS',
                value: record?.workingHours?.toStringAsFixed(1) ?? '0.0',
                subLabel: 'HRS',
                icon: Icons.timer_outlined,
                color: AppColors.secondary,
              ),
            ],
          ),
          const Divider(height: 48, color: AppColors.border),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCheckedIn ? AppColors.primary : AppColors.textHint,
                  boxShadow: isCheckedIn
                      ? [
                          const BoxShadow(
                              color: AppColors.primary, blurRadius: 10)
                        ]
                      : null,
                ),
              ).animate(onPlay: (c) => c.repeat()).scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.2, 1.2),
                  duration: 1.seconds),
              const Gap(12),
              Text(
                isCheckedIn ? 'CURRENTLY ACTIVE' : 'SHIFT NOT STARTED',
                style: AppTypography.labelLarge.copyWith(
                    color: isCheckedIn ? Colors.white : AppColors.textHint,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  final String label;
  final String value;
  final String subLabel;
  final IconData icon;
  final Color color;

  const _StatusItem({
    required this.label,
    required this.value,
    required this.subLabel,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 12),
            const Gap(6),
            Text(label,
                style: AppTypography.labelSmall
                    .copyWith(color: AppColors.textHint, fontSize: 10)),
          ],
        ),
        const Gap(8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value,
                style: AppTypography.displaySmall.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Courier')),
            const Gap(4),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(subLabel,
                  style: AppTypography.labelSmall
                      .copyWith(color: color, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }
}

class _IntegratedMap extends StatelessWidget {
  final MapController mapController;
  final LatLng currentLatLng;
  final VoidCallback onRecenter;

  const _IntegratedMap({
    required this.mapController,
    required this.currentLatLng,
    required this.onRecenter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(31),
        child: Stack(
          children: [
            FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: currentLatLng,
                initialZoom: 16,
                interactionOptions:
                    const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.attendance.management',
                ),
                CircleLayer(circles: [
                  CircleMarker(
                    point: currentLatLng,
                    radius: 200,
                    useRadiusInMeter: true,
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderColor: AppColors.primary,
                    borderStrokeWidth: 1.5,
                  ),
                ]),
                MarkerLayer(markers: [
                  Marker(
                    point: currentLatLng,
                    width: 60,
                    height: 60,
                    child: _PulseMarker(),
                  ),
                ]),
              ],
            ),

            // Recenter Button
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.small(
                onPressed: onRecenter,
                backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border, width: 0.5),
                ),
                child: const Icon(Icons.my_location_rounded,
                    color: AppColors.primary, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.3)),
        )
            .animate(onPlay: (c) => c.repeat())
            .scale(
                begin: const Offset(0.5, 0.5),
                end: const Offset(1.5, 1.5),
                duration: 2.seconds,
                curve: Curves.easeOut)
            .fadeOut(duration: 2.seconds),
        Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: AppColors.primary, blurRadius: 10)]),
        ),
      ],
    );
  }
}

class _ActionHub extends StatelessWidget {
  final bool isCheckedIn;
  final bool isLoading;
  final bool hasCapturedImage;
  final VoidCallback onPressed;
  final VoidCallback onCapture;

  const _ActionHub({
    required this.isCheckedIn,
    required this.isLoading,
    required this.hasCapturedImage,
    required this.onPressed,
    required this.onCapture,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _CircleButton(
            onTap: onCapture,
            active: hasCapturedImage,
            icon: hasCapturedImage
                ? Icons.check_circle_rounded
                : Icons.camera_alt_rounded,
          ),
          const Gap(16),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isLoading ? null : onPressed,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: isLoading ? null : AppColors.primaryGradient,
                    color: isLoading
                        ? AppColors.textHint.withValues(alpha: 0.2)
                        : null,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isLoading
                        ? null
                        : [
                            BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8)),
                          ],
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 3),
                          )
                        : Text(
                            isCheckedIn
                                ? 'TERMINATE SHIFT'
                                : 'MARK MY ATTENDANCE',
                            style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                fontSize: 12),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool active;
  final IconData icon;

  const _CircleButton(
      {required this.onTap, required this.active, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.background,
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
            width: active ? 2 : 1,
          ),
        ),
        child: Icon(icon, color: AppColors.primary, size: 24),
      ),
    );
  }
}

class _CapturedImagePreview extends StatelessWidget {
  final String imagePath;

  const _CapturedImagePreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 20),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(imagePath),
            width: 90,
            height: 90,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: IconButton(
        icon: const Icon(Icons.notifications_outlined,
            color: Colors.white, size: 22),
        onPressed: () {},
      ),
    );
  }
}
