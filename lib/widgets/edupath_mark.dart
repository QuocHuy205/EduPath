import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class EduPathMark extends StatelessWidget {
  const EduPathMark({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'EduPath',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/edupath_mark_figma.png',
          width: 36,
          height: 24,
          fit: BoxFit.cover,
        ),
        Text.rich(
          TextSpan(
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            children: const [
              TextSpan(text: 'Edu'),
              TextSpan(
                text: 'Path',
                style: TextStyle(color: AppColors.primaryAccent),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
