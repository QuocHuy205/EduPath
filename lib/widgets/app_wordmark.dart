import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'EduPath',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_mark.png',
              width: 36,
              height: 24,
              cacheWidth: 144,
              fit: BoxFit.cover,
            ),
            Text.rich(
              const TextSpan(
                text: 'Edu',
                children: [
                  TextSpan(
                    text: 'Path',
                    style: TextStyle(color: AppColors.primaryAccent),
                  ),
                ],
              ),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
