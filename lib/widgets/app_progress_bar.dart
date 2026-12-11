import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primary,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value,
      color: color,
      backgroundColor: AppColors.border,
      minHeight: 7,
      trackGap: 0,
      stopIndicatorRadius: 0,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
    );
  }
}
