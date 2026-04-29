import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/face_detector_service.dart';
import '../../../../core/widgets/app_button.dart';

class FaceScannerScreen extends StatefulWidget {
  const FaceScannerScreen({super.key});

  @override
  State<FaceScannerScreen> createState() => _FaceScannerScreenState();
}

class _FaceScannerScreenState extends State<FaceScannerScreen> {
  CameraController? _controller;
  late FaceDetectorService _faceDetectorService;
  bool _isBusy = false;
  String _message = 'Center your face in the circle';
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _faceDetectorService = FaceDetectorService();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    // Use the front camera
    final frontCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      setState(() => _message = 'Error opening camera');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _faceDetectorService.dispose();
    super.dispose();
  }

  Future<void> _captureAndVerify() async {
    if (_controller == null || !_controller!.value.isInitialized || _isBusy) return;

    setState(() {
      _isBusy = true;
      _message = 'Verifying...';
    });

    try {
      final image = await _controller!.takePicture();
      final faces = await _faceDetectorService.detectFromImage(image);

      if (faces.isNotEmpty) {
        setState(() {
          _isSuccess = true;
          _message = 'Face Verified Successfully';
        });
        // Wait a bit to show success before returning
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) Navigator.pop(context, image.path);
      } else {
        setState(() {
          _isBusy = false;
          _message = 'No face detected. Try again.';
        });
      }
    } catch (e) {
      setState(() {
        _isBusy = false;
        _message = 'Scanning failed. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Camera Preview ───────────────────────────────────────────
          Positioned.fill(
            child: CameraPreview(_controller!),
          ),

          // ── Darkness Overlay with Circle Cutout ──────────────────────
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.7),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, -0.2),
                    child: Container(
                      height: 280,
                      width: 280,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── UI Elements ──────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                const Gap(AppTheme.spacing20),
                Text(
                  'Face Verification',
                  style: AppTypography.headlineMedium.copyWith(color: Colors.white),
                ),
                const Spacer(),
                
                // Guidance Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: _isSuccess ? AppColors.success : Colors.black54,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isBusy && !_isSuccess)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                      if (_isSuccess) const Icon(Icons.check_circle, color: Colors.white, size: 20),
                      if (_isBusy || _isSuccess) const Gap(12),
                      Text(
                        _message,
                        style: AppTypography.labelLarge.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ).animate(target: _isSuccess ? 1 : 0).shimmer(),

                const Gap(40),

                // Capture Button
                if (!_isSuccess)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: AppButton(
                      label: 'Capture Face',
                      isLoading: _isBusy,
                      onPressed: _captureAndVerify,
                    ),
                  ),
                
                const Gap(60),
              ],
            ),
          ),

          // Back Button
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context, false),
            ),
          ),
        ],
      ),
    );
  }
}
