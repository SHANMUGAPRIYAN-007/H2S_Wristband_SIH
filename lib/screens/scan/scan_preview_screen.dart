import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ScanPreviewScreen extends StatefulWidget {
  const ScanPreviewScreen({
    super.key,
    required this.imagePath,
  });

  final String imagePath;

  @override
  State<ScanPreviewScreen> createState() => _ScanPreviewScreenState();
}

class _ScanPreviewScreenState extends State<ScanPreviewScreen> {
  bool _readyForAnalysis = false;
  String? _croppedImagePath;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cropToScannerFrame();
  }

  Future<void> _cropToScannerFrame() async {
    try {
      final file = File(widget.imagePath);
      final bytes = await file.readAsBytes();

      var image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Unable to decode captured image.');
      }

      // Apply the image's EXIF orientation before cropping.
      image = img.bakeOrientation(image);

      /*
       * Scanner frame:
       *
       * Width  = 60% of camera preview
       * Height = 2/3 of width
       *
       * Therefore the final analysis image is 3:2.
       */

      final cropWidth = (image.width * 0.60).round();
      final cropHeight = (cropWidth * 2 / 3).round();

      // Safety check for very small images.
      final safeWidth = cropWidth.clamp(1, image.width);
      final safeHeight = cropHeight.clamp(1, image.height);

      final x = ((image.width - safeWidth) / 2).round();
      final y = ((image.height - safeHeight) / 2).round();

      final cropped = img.copyCrop(
        image,
        x: x,
        y: y,
        width: safeWidth,
        height: safeHeight,
      );

      final croppedPath =
          '${widget.imagePath}_patch.jpg';

      final croppedBytes = img.encodeJpg(
        cropped,
        quality: 95,
      );

      await File(croppedPath).writeAsBytes(croppedBytes);

      if (!mounted) return;

      setState(() {
        _croppedImagePath = croppedPath;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _readyForAnalysis
              ? 'Capture complete'
              : 'Scan Preview',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: _readyForAnalysis
              ? _ReadyForAnalysis(theme: theme)
              : Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            border: Border.all(
                              color:
                                  theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: _buildPreview(theme),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.of(context).pop(),
                            child: const Text('Retake'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: FilledButton(
                            onPressed:
                                _croppedImagePath == null
                                    ? null
                                    : () {
                                        setState(
                                          () => _readyForAnalysis =
                                              true,
                                        );
                                      },
                            child: const Text('Continue'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPreview(ThemeData theme) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to process image.\n\n$_error',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      );
    }

    if (_croppedImagePath == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Image.file(
      File(_croppedImagePath!),
      fit: BoxFit.contain,
      width: double.infinity,
    );
  }
}

class _ReadyForAnalysis extends StatelessWidget {
  const _ReadyForAnalysis({
    required this.theme,
  });

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: 16),

          Text(
            'Image captured',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Ready for analysis',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}