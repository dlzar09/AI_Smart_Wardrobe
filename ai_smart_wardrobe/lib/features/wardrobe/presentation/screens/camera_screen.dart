import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../widgets/add_item_sheet.dart';

/// 05 · Add — Camera: full-screen viewfinder with scan guides and a capture
/// bar. Falls back to the photo library when no camera is available.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = const [];
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _torchOn = false;
  bool _capturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setUp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _open(_cameraIndex);
    }
  }

  Future<void> _setUp() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No camera found on this device.');
        return;
      }
      final back = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      await _open(back == -1 ? 0 : back);
    } on CameraException catch (e) {
      setState(() => _error = _describe(e));
    }
  }

  Future<void> _open(int index) async {
    final previous = _controller;
    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
    );
    _controller = controller;
    _cameraIndex = index;
    await previous?.dispose();
    try {
      await controller.initialize();
      if (mounted) setState(() => _error = null);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = _describe(e));
    }
  }

  String _describe(CameraException e) => switch (e.code) {
    'CameraAccessDenied' ||
    'CameraAccessDeniedWithoutPrompt' ||
    'CameraAccessRestricted' =>
      'Camera access is off. Allow it in Settings, or choose a photo '
          'from your library.',
    _ => 'The camera couldn’t start. You can choose a photo instead.',
  };

  Future<void> _toggleTorch() async {
    final controller = _controller;
    if (controller == null || kIsWeb) return;
    final next = !_torchOn;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _torchOn = next);
    } on CameraException {
      // Some cameras have no torch; leave the button as it is.
    }
  }

  Future<void> _flip() async {
    if (_cameras.length < 2) return;
    setState(() => _torchOn = false);
    await _open((_cameraIndex + 1) % _cameras.length);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      context.pushReplacement(AppRoutes.addAnalysis, extra: bytes);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = _describe(e));
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  void _comingSoon(String mode) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$mode mode needs the AI backend.')));

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.darkScreenOverlay,
      child: Scaffold(
        backgroundColor: AppColors.bgInverse,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (ready)
                    _CoverPreview(controller: controller)
                  else if (_error != null)
                    _Unavailable(message: _error!)
                  else
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  if (ready) const _ScanGuides(),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s20,
                          AppSpacing.s8,
                          AppSpacing.s20,
                          0,
                        ),
                        child: Row(
                          children: [
                            _CircleButton(
                              icon: AppIcons.close,
                              label: 'Close',
                              onTap: () => context.pop(),
                            ),
                            Expanded(
                              child: Center(
                                // Without heightFactor the Center would stretch
                                // the row to the full screen height.
                                heightFactor: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: AppSpacing.s6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgInverse.withValues(
                                      alpha: 0.85,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.full,
                                    ),
                                  ),
                                  child: Text(
                                    'One item · plain background',
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: AppColors.textInverse,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            _CircleButton(
                              icon: AppIcons.zap,
                              label: _torchOn ? 'Torch off' : 'Torch on',
                              active: _torchOn,
                              onTap: ready ? _toggleTorch : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _CaptureBar(
              enabled: ready && !_capturing,
              onCapture: _capture,
              onGallery: () async {
                await pickFromGallery(context);
              },
              onFlip: _cameras.length > 1 ? _flip : null,
              onMode: _comingSoon,
            ),
          ],
        ),
      ),
    );
  }
}

/// Camera preview scaled to cover the available area.
class _CoverPreview extends StatelessWidget {
  const _CoverPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenRatio = constraints.maxWidth / constraints.maxHeight;
        // previewSize is landscape; the portrait preview ratio is its inverse.
        final previewRatio = 1 / controller.value.aspectRatio;
        var scale = previewRatio / screenRatio;
        if (scale < 1) scale = 1 / scale;
        return ClipRect(
          child: Transform.scale(
            scale: scale,
            child: Center(child: CameraPreview(controller)),
          ),
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(
            AppIcons.camera,
            size: 40,
            color: AppColors.iconInverse,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textInverse,
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          AppButton(
            label: 'Choose from library',
            variant: AppButtonVariant.accent,
            size: AppButtonSize.medium,
            fullWidth: false,
            leadingIcon: AppIcons.image,
            onPressed: () => pickFromGallery(context),
          ),
        ],
      ),
    );
  }
}

/// White corner brackets (300×360) and the hint pill below them.
class _ScanGuides extends StatelessWidget {
  const _ScanGuides();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 300,
              height: 360,
              child: CustomPaint(painter: _CornersPainter()),
            ),
            const SizedBox(height: AppSpacing.s20),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: AppSpacing.s6,
              ),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.sparkles,
                    size: 16,
                    color: AppColors.accentDefault,
                  ),
                  const SizedBox(width: AppSpacing.s6),
                  Text(
                    'Center one piece in the frame',
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const length = 40.0;
    const radius = 16.0;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;

    Path corner(Offset start, Offset bend, Offset end) => Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(
        bend.dx + (start.dx - bend.dx).sign * radius,
        bend.dy + (start.dy - bend.dy).sign * radius,
      )
      ..quadraticBezierTo(
        bend.dx,
        bend.dy,
        bend.dx + (end.dx - bend.dx).sign * radius,
        bend.dy + (end.dy - bend.dy).sign * radius,
      )
      ..lineTo(end.dx, end.dy);

    canvas
      ..drawPath(
        corner(const Offset(0, length), Offset.zero, const Offset(length, 0)),
        paint,
      )
      ..drawPath(
        corner(Offset(w - length, 0), Offset(w, 0), Offset(w, length)),
        paint,
      )
      ..drawPath(
        corner(Offset(w, h - length), Offset(w, h), Offset(w - length, h)),
        paint,
      )
      ..drawPath(
        corner(Offset(length, h), Offset(0, h), Offset(0, h - length)),
        paint,
      );
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}

class _CaptureBar extends StatelessWidget {
  const _CaptureBar({
    required this.enabled,
    required this.onCapture,
    required this.onGallery,
    required this.onFlip,
    required this.onMode,
  });

  final bool enabled;
  final VoidCallback onCapture;
  final VoidCallback onGallery;
  final VoidCallback? onFlip;
  final ValueChanged<String> onMode;

  @override
  Widget build(BuildContext context) {
    final dim = AppTextStyles.bodyLarge.copyWith(
      color: AppColors.textInverse.withValues(alpha: 0.7),
    );
    return ColoredBox(
      color: AppColors.bgInverse,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s24,
            AppSpacing.s20,
            AppSpacing.s24,
            AppSpacing.s8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Single',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => onMode('Batch'),
                    child: Text('Batch', style: dim),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => onMode('Receipt'),
                    child: Text('Receipt', style: dim),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    button: true,
                    label: 'Choose from library',
                    child: GestureDetector(
                      onTap: onGallery,
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.bgSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const AppIcon(AppIcons.image),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Take photo',
                    child: GestureDetector(
                      onTap: enabled ? onCapture : null,
                      child: Opacity(
                        opacity: enabled ? 1 : 0.5,
                        child: Container(
                          width: 76,
                          height: 76,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _CircleButton(
                    icon: AppIcons.refresh,
                    label: 'Switch camera',
                    onTap: onFlip,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppColors.accentDefault : AppColors.bgSurface,
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              icon,
              color: active ? AppColors.iconInverse : AppColors.iconPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
