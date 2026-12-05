import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mavis/core/capture/certification_service.dart';
import 'package:mavis/core/platform/hardware_crypto_channel.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/features/capture/capture_result_screen.dart';
import 'package:mavis/ui/theme/mavis_theme.dart';
import 'package:permission_handler/permission_handler.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _cameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  bool _showGrid = true;

  bool _loadingCamera = true;
  bool _permissionDenied = false;
  String? _cameraError;

  Uint8List? _pendingBytes;
  bool _capturing = false;
  CertificationStep? _certifyingStep;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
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
    } else if (state == AppLifecycleState.resumed && _pendingBytes == null) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _loadingCamera = true;
      _permissionDenied = false;
      _cameraError = null;
    });

    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _loadingCamera = false;
            _permissionDenied = true;
          });
        }
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _loadingCamera = false;
            _cameraError = 'No camera hardware was detected on this device.';
          });
        }
        return;
      }
      await _startController(_cameras[_cameraIndex % _cameras.length]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingCamera = false;
          _cameraError = 'Could not start camera: $e';
        });
      }
    }
  }

  Future<void> _startController(CameraDescription description) async {
    await _controller?.dispose();
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = controller;
    await controller.initialize();
    await controller.setFlashMode(_flashMode);
    if (mounted) {
      setState(() => _loadingCamera = false);
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    setState(() {
      _cameraIndex = (_cameraIndex + 1) % _cameras.length;
      _loadingCamera = true;
    });
    await _startController(_cameras[_cameraIndex]);
  }

  Future<void> _cycleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final next = switch (_flashMode) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.always,
      _ => FlashMode.off,
    };
    try {
      await controller.setFlashMode(next);
      setState(() => _flashMode = next);
    } catch (_) {
      // Front cameras often lack flash; ignore gracefully.
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _pendingBytes = bytes;
          _capturing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _capturing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    }
  }

  Future<void> _certifyPendingPhoto() async {
    final rawBytes = _pendingBytes;
    if (rawBytes == null) return;
    final bootstrap = ref.read(appBootstrapProvider);
    final activeKey = bootstrap.activeKey;
    if (activeKey == null) return;

    setState(() => _certifyingStep = CertificationStep.hashing);

    try {
      final service = ref.read(certificationServiceProvider);
      final artifact = await service.certifyCapturedPhoto(
        rawCameraJpegBytes: rawBytes,
        activeKey: activeKey,
        requireBiometrics: bootstrap.requireBiometrics,
        onStep: (step) {
          if (mounted) setState(() => _certifyingStep = step);
        },
      );

      final db = ref.read(vaultDatabaseProvider);
      await saveArtifactToVault(db: db, artifact: artifact, ref: ref);

      if (!mounted) return;
      setState(() {
        _certifyingStep = null;
        _pendingBytes = null;
      });

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CaptureResultScreen(artifact: artifact),
        ),
      );
    } on HardwareCryptoException catch (e) {
      if (!mounted) return;
      setState(() => _certifyingStep = null);
      final msg = e.isUserCanceled
          ? 'Signing canceled — photo was not certified.'
          : e.message;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _certifyingStep = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Certification failed: $e')),
      );
    }
  }

  void _showCameraOnlyExplainer() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera capture only'),
        content: const Text(
          'MAVIS does not sign photos imported from your gallery in MVP. Importing an existing file cannot prove the moment of capture or whether it was edited beforehand.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return _CameraErrorState(
        icon: Icons.no_photography_outlined,
        title: 'Camera permission needed',
        message:
            'MAVIS signs photos directly from the camera sensor so it can prove the moment of capture.',
        primaryLabel: 'Open Settings',
        onPrimary: openAppSettings,
        secondaryLabel: 'Try again',
        onSecondary: _initCamera,
      );
    }

    if (_cameraError != null) {
      return _CameraErrorState(
        icon: Icons.videocam_off_outlined,
        title: 'Camera unavailable',
        message: _cameraError!,
        primaryLabel: 'Retry',
        onPrimary: _initCamera,
      );
    }

    if (_pendingBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  color: Colors.black,
                  width: double.infinity,
                  child: Image.memory(_pendingBytes!, fit: BoxFit.contain),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                color: MavisColors.surface,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _certifyingStep != null
                            ? null
                            : () => setState(() => _pendingBytes = null),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retake'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed:
                            _certifyingStep != null ? null : _certifyPendingPhoto,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: const Text('Use Photo'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_certifyingStep != null)
            _CertifyingProgressOverlay(currentStep: _certifyingStep!),
        ],
      );
    }

    final controller = _controller;
    if (_loadingCamera || controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CameraPreview(controller),
              ),
              if (_showGrid) const IgnorePointer(child: _RuleOfThirdsGrid()),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    _OverlayPillButton(
                      icon: switch (_flashMode) {
                        FlashMode.auto => Icons.flash_auto_rounded,
                        FlashMode.always => Icons.flash_on_rounded,
                        _ => Icons.flash_off_rounded,
                      },
                      tooltip: 'Toggle flash',
                      onPressed: _cycleFlash,
                    ),
                    const SizedBox(width: 8),
                    _OverlayPillButton(
                      icon: _showGrid
                          ? Icons.grid_on_rounded
                          : Icons.grid_off_rounded,
                      tooltip: 'Toggle grid',
                      onPressed: () => setState(() => _showGrid = !_showGrid),
                    ),
                    const Spacer(),
                    ActionChip(
                      avatar: const Icon(Icons.info_outline_rounded, size: 16),
                      label: const Text('Camera only'),
                      onPressed: _showCameraOnlyExplainer,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          decoration: const BoxDecoration(
            color: MavisColors.surface,
            border: Border(top: BorderSide(color: MavisColors.border)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 48),
              Semantics(
                button: true,
                label: 'Capture and certify photo',
                child: GestureDetector(
                  onTap: _capturing ? null : _takePhoto,
                  child: Container(
                    width: 74,
                    height: 74,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: MavisColors.textPrimary,
                        width: 3,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _capturing
                            ? MavisColors.textSecondary
                            : MavisColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Switch camera',
                onPressed: _cameras.length > 1 ? _switchCamera : null,
                icon: const Icon(Icons.cameraswitch_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverlayPillButton extends StatelessWidget {
  const _OverlayPillButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _RuleOfThirdsGrid extends StatelessWidget {
  const _RuleOfThirdsGrid();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter());
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    for (var i = 1; i <= 2; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CertifyingProgressOverlay extends StatelessWidget {
  const _CertifyingProgressOverlay({required this.currentStep});

  final CertificationStep currentStep;

  @override
  Widget build(BuildContext context) {
    const steps = [
      (CertificationStep.hashing, '1. Hashing pixel data'),
      (CertificationStep.signing, '2. Signing with hardware key'),
      (CertificationStep.watermarking, '3. Embedding QR & XMP certificate'),
    ];
    final currentIdx = currentStep.index;

    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(28),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Certifying…',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              for (final (step, label) in steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      if (step.index < currentIdx)
                        const Icon(Icons.check_circle_rounded,
                            color: MavisColors.verified, size: 20)
                      else if (step.index == currentIdx)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      else
                        const Icon(Icons.radio_button_unchecked_rounded,
                            color: MavisColors.textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          color: step.index <= currentIdx
                              ? MavisColors.textPrimary
                              : MavisColors.textSecondary,
                          fontWeight: step.index == currentIdx
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraErrorState extends StatelessWidget {
  const _CameraErrorState({
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: MavisColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                color: MavisColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
