// Drawer Navigation Items
//
// Centralized configuration for drawer navigation items.
// Single source of truth for drawer menu items.

import 'package:flutter/material.dart';
import 'package:takwa/core/router/app_route_names.dart';
import 'package:takwa/l10n/app_localizations.dart';

/// Navigation items for the drawer menu.
///
/// Configuration class for drawer navigation items.
/// Usage: Pass the list to your drawer widget and look up titles from l10n.
class DrawerNavigationItems {
  /// The list of navigation item configurations.
  static const List<NavItemConfig> items = [
    NavItemConfig(
      route: AppRouteNames.home,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NavItemConfig(
      route: AppRouteNames.checklist,
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist,
    ),
    NavItemConfig(
      route: AppRouteNames.prayer,
      icon: Icons.celebration_outlined,
      selectedIcon: Icons.celebration,
    ),
    NavItemConfig(
      route: AppRouteNames.duas,
      icon: Icons.book_outlined,
      selectedIcon: Icons.book,
    ),
    NavItemConfig(
      route: AppRouteNames.adhkar,
      icon: Icons.spa_outlined,
      selectedIcon: Icons.spa,
    ),
    NavItemConfig(
      route: AppRouteNames.quran,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    NavItemConfig(
      route: AppRouteNames.mosques,
      icon: Icons.location_on_outlined,
      selectedIcon: Icons.location_on,
    ),
    NavItemConfig(
      route: AppRouteNames.qibla,
      icon: Icons.north_outlined,
      selectedIcon: Icons.north,
    ),
    NavItemConfig(
      route: AppRouteNames.misbaha,
      icon: Icons.timer_outlined,
      selectedIcon: Icons.timer,
    ),
    NavItemConfig(
      route: AppRouteNames.asma,
      icon: Icons.stars_outlined,
      selectedIcon: Icons.stars,
    ),
    NavItemConfig(
      route: AppRouteNames.khatma,
      icon: Icons.layered_outlined,
      selectedIcon: Icons.layered,
    ),
    NavItemConfig(
      route: AppRouteNames.qiyam,
      icon: Icons.nights_stay_outlined,
      selectedIcon: Icons.nights_stay,
    ),
    NavItemConfig(
      route: AppRouteNames.reminders,
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications,
    ),
    NavItemConfig(
      route: AppRouteNames.statistics,
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
    ),
    NavItemConfig(
      route: AppRouteNames.circles,
      icon: Icons.people_outlined,
      selectedIcon: Icons.people,
    ),
    NavItemConfig(
      route: AppRouteNames.profile,
      icon: Icons.person_outlined,
      selectedIcon: Icons.person,
    ),
    NavItemConfig(
      route: AppRouteNames.settings,
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      isSettings: true,
    ),
  ];
}

/// Configuration for a single navigation item.
class NavItemConfig {
  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final bool isSettings;

  const NavItemConfig({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    this.isSettings = false,
  });
}
