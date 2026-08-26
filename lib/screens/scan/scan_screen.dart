import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../services/wristband_camera_service.dart';
import '../../widgets/scan_frame_overlay.dart';
import 'scan_preview_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final WristbandCameraService _camera = WristbandCameraService();

  bool _loading = true;
  bool _capturing = false;
  bool _torchSupported = false;
  bool _torchEnabled = false;
  CameraScanException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _camera.controller;

    if (state == AppLifecycleState.inactive) {
      _camera.dispose();
      if (mounted) {
        setState(() {
          _loading = false;
          _torchEnabled = false;
        });
      }
      return;
    }

    if (state == AppLifecycleState.resumed) {
      if (controller == null || !controller.value.isInitialized) {
        _startCamera();
      }
    }
  }

  Future<void> _startCamera() async {
    setState(() {
      _loading = true;
      _error = null;
      _torchSupported = false;
      _torchEnabled = false;
    });

    try {
      await _camera.initialize();
      if (!mounted) {
        return;
      }
      final torchSupported = await _camera.enableTorchSupport();
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _torchSupported = torchSupported;
      });
    } on CameraScanException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = error;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = const CameraScanException(
          CameraScanErrorKind.initialization,
          'The camera could not be started. Check that no other app is using it and try again.',
        );
      });
    }
  }

  Future<void> _onCapture() async {
    if (!_camera.isInitialized || _capturing) {
      return;
    }

    setState(() => _capturing = true);
    try {
      final XFile file = await _camera.takePicture();
      await _camera.pausePreview();
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ScanPreviewScreen(imagePath: file.path),
        ),
      );
      await _camera.resumePreview();
    } on CameraScanException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _capturing = false);
      }
    }
  }

  Future<void> _toggleTorch() async {
    if (!_torchSupported) {
      return;
    }
    final enabled = !_torchEnabled;
    try {
      await _camera.setTorchEnabled(enabled);
      if (mounted) {
        setState(() => _torchEnabled = enabled);
      }
    } on CameraException {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flashlight is not available.')),
      );
    }
  }

  void _handleBack() {
    widget.onBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _handleBack,
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back',
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scan Wristband',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Capture the colorimetric patch',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_torchSupported && _error == null)
                    IconButton(
                      onPressed: _toggleTorch,
                      tooltip: _torchEnabled ? 'Turn flash off' : 'Turn flash on',
                      icon: Icon(
                        _torchEnabled ? Icons.flash_on : Icons.flash_off,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildCameraArea(theme)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _error == null && !_loading ? _onCapture : null,
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _capturing
                              ? Colors.white54
                              : Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Use good, even lighting',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraArea(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _error!.kind == CameraScanErrorKind.permissionDenied
                  ? Icons.no_photography_outlined
                  : Icons.videocam_off_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              _error!.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _startCamera,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final controller = _camera.controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(controller),
          const ScanFrameOverlay(),
          if (_capturing)
            const ColoredBox(
              color: Color(0x66000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
