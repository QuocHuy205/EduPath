import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Hiển thị ảnh cục bộ với kích thước và bo góc của khe ảnh.
class ImageSlot extends StatelessWidget {
  const ImageSlot({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) => Semantics(
          label: 'Ảnh chưa có',
          child: SizedBox(
            width: width ?? 48,
            height: height ?? 48,
            child: const ColoredBox(color: AppColors.primaryLight),
          ),
        ),
      ),
    );
  }
}
