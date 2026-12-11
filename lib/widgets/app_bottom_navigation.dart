import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../navigation/app_tab_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Thanh năm tab trên các màn cấp chính và những màn Figma có thanh này.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final selection = AppTabScope.maybeOf(context);
    if (selection == null) return const SizedBox.shrink();

    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              for (final tab in AppTab.values)
                Expanded(
                  child: _TabButton(tab: tab, selected: tab == selection.value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.tab, required this.selected});

  final AppTab tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.labelMuted;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => AppTabScope.select(context, tab),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 69),
          child: Padding(
            padding: const EdgeInsets.only(top: 11, bottom: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: AppTheme.space8,
              children: [
                SizedBox(
                  height: AppTheme.iconSizeSmall,
                  child: Center(
                    child: Image.asset(
                      'assets/icons/${tab.icon}.png',
                      color: color,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                Text(
                  tab.label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
