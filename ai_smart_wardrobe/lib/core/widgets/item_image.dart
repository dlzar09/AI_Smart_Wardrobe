import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import 'app_icon.dart';

/// Shows a clothing photo from any source the app stores: a bundled asset,
/// a file saved from the camera (mobile) or a `data:` URI (web). An empty
/// path (item added without a photo) shows a shirt placeholder.
class ItemImage extends StatelessWidget {
  const ItemImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String path;
  final BoxFit fit;
  final BorderRadius borderRadius;

  static final Map<String, Uint8List> _dataCache = {};

  @override
  Widget build(BuildContext context) {
    final Widget image;
    if (path.isEmpty) {
      image = const Center(
        child: AppIcon(AppIcons.shirt, size: 32, color: AppColors.textTertiary),
      );
    } else if (path.startsWith('assets/')) {
      image = Image.asset(path, fit: fit, gaplessPlayback: true);
    } else if (path.startsWith('data:')) {
      // Decode each data URI once; a fresh byte list every build would make
      // Flutter re-decode the image and flicker.
      final bytes = _dataCache.putIfAbsent(
        path,
        () => UriData.parse(path).contentAsBytes(),
      );
      image = Image.memory(bytes, fit: fit, gaplessPlayback: true);
    } else {
      image = Image.file(File(path), fit: fit, gaplessPlayback: true);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.bgImage,
        child: SizedBox.expand(child: image),
      ),
    );
  }
}
