import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/geofence_provider.dart';
import '../../domain/entities/geofence_entity.dart';

class GeofenceSettingsScreen extends ConsumerWidget {
  const GeofenceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(geofenceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        automaticallyImplyLeading: false,
        title: Text('Geofence Locations', style: AppTypography.headlineMedium),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openMapPicker(context, ref),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Add Location'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.geofences.isEmpty
              ? _EmptyState(onAdd: () => _openMapPicker(context, ref))
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.read(geofenceProvider.notifier).getGeofences(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                    itemCount: state.geofences.length,
                    separatorBuilder: (_, __) => const Gap(12),
                    itemBuilder: (context, index) => _GeofenceCard(
                      geofence: state.geofences[index],
                      onDelete: () =>
                          _confirmDelete(context, ref, state.geofences[index]),
                    )
                        .animate(delay: (index * 60).ms)
                        .fadeIn()
                        .slideY(begin: 0.05),
                  ),
                ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, GeofenceEntity gf) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXLarge)),
        title:
            Text('Delete "${gf.name}"?', style: AppTypography.headlineMedium),
        content: Text(
          'This will permanently remove this geofence. Employees will no longer be checked against this location.',
          style:
              AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(geofenceProvider.notifier).deleteGeofence(gf.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${gf.name}" deleted'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _openMapPicker(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => _GeofenceMapPicker(ref: ref),
    );
  }
}

class _GeofenceCard extends StatelessWidget {
  final GeofenceEntity geofence;
  final VoidCallback onDelete;
  const _GeofenceCard({required this.geofence, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusLarge)),
            child: SizedBox(
              height: 140,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(geofence.latitude, geofence.longitude),
                  initialZoom: 15,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.attendance.management',
                  ),
                  CircleLayer(circles: [
                    CircleMarker(
                      point: LatLng(geofence.latitude, geofence.longitude),
                      radius: geofence.radiusMeters,
                      useRadiusInMeter: true,
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderColor: AppColors.primary,
                      borderStrokeWidth: 1,
                    ),
                  ]),
                  MarkerLayer(markers: [
                    Marker(
                      point: LatLng(geofence.latitude, geofence.longitude),
                      child: const Icon(Icons.location_pin, color: AppColors.primary, size: 36),
                    ),
                  ]),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.business_rounded,
                      color: AppColors.primary, size: 20),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(geofence.name, style: AppTypography.headlineSmall),
                      if (geofence.isMain)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 12, color: AppColors.warning),
                              const Gap(4),
                              Text(
                                'Main',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        'Radius: ${geofence.radiusMeters.toInt()}m  ·  ${geofence.latitude.toStringAsFixed(5)}, ${geofence.longitude.toStringAsFixed(5)}',
                        style: AppTypography.labelSmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (geofence.isActive
                            ? AppColors.success
                            : AppColors.error)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    geofence.isActive ? 'Active' : 'Off',
                    style: TextStyle(
                      color: geofence.isActive
                           ? AppColors.success
                           : AppColors.error,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error, size: 22),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_rounded,
                size: 72, color: AppColors.textHint),
            const Gap(16),
            Text('No Geofences Yet', style: AppTypography.headlineMedium),
            const Gap(8),
            Text(
              'Add your office locations so employees can check in within the zone.',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            AppButton(
              label: 'Add First Location',
              onPressed: onAdd,
              leadingIcon: const Icon(Icons.add_location_alt_rounded,
                  color: Colors.white, size: 18),
            ),
          ],
        ).animate().fadeIn().slideY(begin: 0.1),
      ),
    );
  }
}

class _GeofenceMapPicker extends StatefulWidget {
  final WidgetRef ref;
  const _GeofenceMapPicker({required this.ref});

  @override
  State<_GeofenceMapPicker> createState() => _GeofenceMapPickerState();
}

class _GeofenceMapPickerState extends State<_GeofenceMapPicker> {
  final MapController _mapController = MapController();
  LatLng _selectedPoint = const LatLng(10.8505, 76.2711);
  double _radius = 100;
  bool _step2 = false;
  bool _loading = false;
  bool _locating = true;
  bool _isMain = false;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() => _locating = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _selectedPoint = latLng;
        _locating = false;
      });
      _mapController.move(latLng, 16);
    } catch (e) {
      setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final success = await widget.ref.read(geofenceProvider.notifier).createGeofence(
          name: _nameController.text.trim(),
          lat: _selectedPoint.latitude,
          lng: _selectedPoint.longitude,
          radius: _radius,
          isMain: _isMain,
        );
    setState(() => _loading = false);
    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text(_step2 ? 'Set Name & Radius' : 'Tap to Place Pin', style: AppTypography.headlineMedium),
                const Spacer(),
                if (_step2)
                  TextButton(
                    onPressed: () => setState(() => _step2 = false),
                    child: Text('Back', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                  ),
              ],
            ),
          ),

          if (!_step2) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Text('Tap on the map to place your office pin', style: AppTypography.bodySmall.copyWith(color: AppColors.textHint)),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _selectedPoint,
                          initialZoom: 16,
                          onTap: (_, point) => setState(() => _selectedPoint = point),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          ),
                          CircleLayer(circles: [
                            CircleMarker(
                              point: _selectedPoint,
                              radius: _radius,
                              useRadiusInMeter: true,
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderColor: AppColors.primary,
                              borderStrokeWidth: 1,
                            ),
                          ]),
                          MarkerLayer(markers: [
                            Marker(
                              point: _selectedPoint,
                              child: const Icon(Icons.location_pin, color: AppColors.primary, size: 40),
                              alignment: Alignment.topCenter,
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  if (_locating) const Center(child: CircularProgressIndicator()),
                  Positioned(
                    right: 28, bottom: 16,
                    child: FloatingActionButton.small(
                      backgroundColor: AppColors.surface,
                      onPressed: _getCurrentLocation,
                      child: const Icon(Icons.my_location_rounded, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.straighten_rounded, size: 16, color: AppColors.textHint),
                      const Gap(8),
                      Text('Radius: ${_radius.toInt()} meters', style: AppTypography.labelSmall),
                    ],
                  ),
                  Slider(
                    value: _radius, min: 50, max: 1000, divisions: 19,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                  AppButton(label: 'Confirm Location', onPressed: () => setState(() => _step2 = true)),
                ],
              ),
            ),
          ] else ...[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 160,
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: _selectedPoint,
                              initialZoom: 16,
                              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              ),
                              CircleLayer(circles: [
                                CircleMarker(
                                  point: _selectedPoint,
                                  radius: _radius,
                                  useRadiusInMeter: true,
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  borderColor: AppColors.primary,
                                  borderStrokeWidth: 1,
                                ),
                              ]),
                            ],
                          ),
                        ),
                      ),
                      const Gap(24),
                      AppTextField(label: 'Location Name', hint: 'e.g. Main HQ', controller: _nameController),
                      const Gap(16),
                      SwitchListTile(
                        title: Text('Set as Main Location', style: AppTypography.labelMedium),
                        subtitle: Text('Default for attendance tracking', style: AppTypography.labelSmall),
                        value: _isMain,
                        onChanged: (v) => setState(() => _isMain = v),
                        activeThumbColor: AppColors.primary,
                      ),
                      const Gap(24),
                      AppButton(label: 'Create Geofence', isLoading: _loading, onPressed: _save),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
