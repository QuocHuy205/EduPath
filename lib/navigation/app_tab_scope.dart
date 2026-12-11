import 'package:flutter/material.dart';

enum AppTab {
  home('Trang chủ', 'tab_home'),
  explore('Khám phá', 'tab_explore'),
  study('Học tập', 'tab_study'),
  favorites('Yêu thích', 'tab_favorite'),
  profile('Cá nhân', 'tab_profile');

  const AppTab(this.label, this.icon);

  final String label;
  final String icon;
}

class AppTabScope extends InheritedNotifier<ValueNotifier<AppTab>> {
  const AppTabScope({super.key, required super.notifier, required super.child});

  static const routeName = '/main';

  static ValueNotifier<AppTab>? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppTabScope>()?.notifier;
  }

  static void select(BuildContext context, AppTab tab) {
    final selection = context
        .getInheritedWidgetOfExactType<AppTabScope>()
        ?.notifier;
    if (selection == null) return;

    selection.value = tab;
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == routeName || route.isFirst);
  }
}
