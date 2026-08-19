import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Reusable helper widget for rendering clothing images.
/// Handles asset images ('assets/...'), web URLs ('http...', 'blob:...'),
/// local file paths from Camera/Gallery, and fallback placeholder icons.
class ClothingImage extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const ClothingImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (imagePath.startsWith('assets/')) {
      imageWidget = Image.asset(
        imagePath,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) => _fallbackPlaceholder(),
      );
    } else if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://') ||
        imagePath.startsWith('blob:') ||
        imagePath.startsWith('data:')) {
      imageWidget = Image.network(
        imagePath,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: AppColors.primaryPurpleBg,
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryPurple,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _fallbackPlaceholder(),
      );
    } else if (!kIsWeb) {
      final file = File(imagePath);
      if (file.existsSync()) {
        imageWidget = Image.file(
          file,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) => _fallbackPlaceholder(),
        );
      } else {
        imageWidget = _fallbackPlaceholder();
      }
    } else {
      imageWidget = _fallbackPlaceholder();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _fallbackPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.primaryPurpleBg,
      child: const Center(
        child: Icon(
          Icons.checkroom_rounded,
          color: AppColors.primaryPurple,
          size: 32,
        ),
      ),
    );
  }
}
