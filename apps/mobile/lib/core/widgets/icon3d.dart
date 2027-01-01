import 'package:flutter/material.dart';

/// Maps a Material [IconData] to its 3D artwork in `assets/icons3d/`.
///
/// Add an entry here when an icon gets generated art. An icon with no entry
/// falls back to the plain Material [Icon], so a missing entry is never a
/// blank space.
const Map<IconData, String> kIcon3dAssets = {
  Icons.arrow_forward_ios_rounded: 'assets/icons3d/arrow_forward_ios_rounded.png',
  Icons.delete_outline_rounded: 'assets/icons3d/delete_outline_rounded.png',
  Icons.info_outline_rounded: 'assets/icons3d/info_outline_rounded.png',
  Icons.wb_sunny_outlined: 'assets/icons3d/wb_sunny_outlined.png',
  Icons.check_circle_outline_rounded: 'assets/icons3d/check_circle_outline_rounded.png',
  Icons.chevron_right_rounded: 'assets/icons3d/chevron_right_rounded.png',
  Icons.event_busy_rounded: 'assets/icons3d/event_busy_rounded.png',
  Icons.inbox_rounded: 'assets/icons3d/inbox_rounded.png',
  Icons.alternate_email_rounded: 'assets/icons3d/alternate_email_rounded.png',
  Icons.star_rounded: 'assets/icons3d/star_rounded.png',
  Icons.check_circle_rounded: 'assets/icons3d/check_circle_rounded.png',
  Icons.info_outline: 'assets/icons3d/info_outline.png',
  Icons.star: 'assets/icons3d/star.png',
  Icons.close: 'assets/icons3d/close.png',
  Icons.lightbulb_outline_rounded: 'assets/icons3d/lightbulb_outline_rounded.png',
  Icons.access_time_rounded: 'assets/icons3d/access_time_rounded.png',
  Icons.notifications_active_outlined: 'assets/icons3d/notifications_active_outlined.png',
  Icons.gavel_rounded: 'assets/icons3d/gavel_rounded.png',
  Icons.person_outline_rounded: 'assets/icons3d/person_outline_rounded.png',
  Icons.lock_outline_rounded: 'assets/icons3d/lock_outline_rounded.png',
  Icons.login_rounded: 'assets/icons3d/login_rounded.png',
  Icons.lock_clock_outlined: 'assets/icons3d/lock_clock_outlined.png',
  Icons.arrow_back_rounded: 'assets/icons3d/arrow_back_rounded.png',
  Icons.warning_amber_rounded: 'assets/icons3d/warning_amber_rounded.png',
  Icons.cloud_off_rounded: 'assets/icons3d/cloud_off_rounded.png',
  Icons.arrow_back_ios_new_rounded: 'assets/icons3d/arrow_back_ios_new_rounded.png',
  Icons.chevron_left_rounded: 'assets/icons3d/chevron_left_rounded.png',
  Icons.emoji_events_outlined: 'assets/icons3d/emoji_events_outlined.png',
  Icons.add_rounded: 'assets/icons3d/add_rounded.png',
  Icons.visibility_rounded: 'assets/icons3d/visibility_rounded.png',
  Icons.visibility_off_rounded: 'assets/icons3d/visibility_off_rounded.png',
  Icons.calendar_today_outlined: 'assets/icons3d/calendar_today_outlined.png',
  Icons.notifications_off_rounded: 'assets/icons3d/notifications_off_rounded.png',
  Icons.save_rounded: 'assets/icons3d/save_rounded.png',
  Icons.send_rounded: 'assets/icons3d/send_rounded.png',
  Icons.check_rounded: 'assets/icons3d/check_rounded.png',
  Icons.access_time: 'assets/icons3d/access_time_rounded.png',
  Icons.close_rounded: 'assets/icons3d/close_rounded.png',
  Icons.error_outline_rounded: 'assets/icons3d/error_outline_rounded.png',
  Icons.refresh_rounded: 'assets/icons3d/refresh_rounded.png',
  Icons.location_on_rounded: 'assets/icons3d/location_on_rounded.png',
  Icons.explore_off_rounded: 'assets/icons3d/explore_off_rounded.png',
  Icons.home_rounded: 'assets/icons3d/home_rounded.png',
  Icons.logout_rounded: 'assets/icons3d/logout_rounded.png',
  Icons.settings_outlined: 'assets/icons3d/settings_outlined.png',
  Icons.military_tech: 'assets/icons3d/military_tech.png',
  Icons.verified_rounded: 'assets/icons3d/verified_rounded.png',
  Icons.search_rounded: 'assets/icons3d/search_rounded.png',
  // Reuse existing artwork where the Material glyph has no dedicated asset.
  Icons.chevron_left: 'assets/icons3d/chevron_left_rounded.png',
  Icons.chevron_right: 'assets/icons3d/chevron_right_rounded.png',
  Icons.check: 'assets/icons3d/check_rounded.png',
  Icons.search: 'assets/icons3d/search_rounded.png',
  Icons.calendar_today_rounded: 'assets/icons3d/calendar_today_outlined.png',
  Icons.add: 'assets/icons3d/add.png',
  Icons.auto_awesome: 'assets/icons3d/auto_awesome.png',
  Icons.bar_chart_rounded: 'assets/icons3d/bar_chart_rounded.png',
  Icons.bookmark_outline_rounded: 'assets/icons3d/bookmark_outline_rounded.png',
  Icons.bookmark_rounded: 'assets/icons3d/bookmark_rounded.png',
  Icons.brightness_medium_rounded: 'assets/icons3d/brightness_medium_rounded.png',
  Icons.calendar_month_rounded: 'assets/icons3d/calendar_month_rounded.png',
  Icons.call_rounded: 'assets/icons3d/call_rounded.png',
  Icons.cancel_outlined: 'assets/icons3d/cancel_outlined.png',
  Icons.check_circle_outline: 'assets/icons3d/check_circle_outline.png',
  Icons.account_tree_rounded: 'assets/icons3d/account_tree_rounded.png',
  Icons.archive_outlined: 'assets/icons3d/archive_outlined.png',
  Icons.arrow_drop_down_rounded: 'assets/icons3d/arrow_drop_down_rounded.png',
  Icons.clear: 'assets/icons3d/clear.png',
  Icons.copy_rounded: 'assets/icons3d/copy_rounded.png',
  Icons.directions_rounded: 'assets/icons3d/directions_rounded.png',
  Icons.download_outlined: 'assets/icons3d/download_outlined.png',
  Icons.download_rounded: 'assets/icons3d/download_rounded.png',
  Icons.edit_rounded: 'assets/icons3d/edit_rounded.png',
  Icons.event_rounded: 'assets/icons3d/event_rounded.png',
  Icons.keyboard_arrow_down_rounded: 'assets/icons3d/keyboard_arrow_down_rounded.png',
  Icons.menu_book_rounded: 'assets/icons3d/menu_book_rounded.png',
  Icons.play_arrow_rounded: 'assets/icons3d/play_arrow_rounded.png',
  Icons.pause_rounded: 'assets/icons3d/pause_rounded.png',
  Icons.share_rounded: 'assets/icons3d/share_rounded.png',
  Icons.star_border_rounded: 'assets/icons3d/star_border_rounded.png',
  Icons.search_off_rounded: 'assets/icons3d/search_off_rounded.png',
  Icons.format_size_rounded: 'assets/icons3d/format_size_rounded.png',
  Icons.more_vert_rounded: 'assets/icons3d/more_vert_rounded.png',
  Icons.settings_rounded: 'assets/icons3d/settings_rounded.png',
  Icons.fit_screen_outlined: 'assets/icons3d/fit_screen_outlined.png',
  Icons.headphones: 'assets/icons3d/headphones.png',
  Icons.headphones_outlined: 'assets/icons3d/headphones_outlined.png',
  Icons.help_outline_rounded: 'assets/icons3d/help_outline_rounded.png',
  Icons.hourglass_empty_rounded: 'assets/icons3d/hourglass_empty_rounded.png',
  Icons.nightlight_round: 'assets/icons3d/nightlight_round.png',
  Icons.radio_button_checked: 'assets/icons3d/radio_button_checked.png',
  Icons.radio_button_off: 'assets/icons3d/radio_button_off.png',
  Icons.radio_button_unchecked_rounded: 'assets/icons3d/radio_button_unchecked_rounded.png',
  Icons.sort_rounded: 'assets/icons3d/sort_rounded.png',
  Icons.format_list_bulleted_rounded: 'assets/icons3d/format_list_bulleted_rounded.png',
  Icons.graphic_eq_rounded: 'assets/icons3d/graphic_eq_rounded.png',
  Icons.notifications_rounded: 'assets/icons3d/notifications_rounded.png',
  Icons.palette_rounded: 'assets/icons3d/palette_rounded.png',
  Icons.stop_rounded: 'assets/icons3d/stop_rounded.png',
  Icons.tune_rounded: 'assets/icons3d/tune_rounded.png',
  Icons.visibility_outlined: 'assets/icons3d/visibility_outlined.png',
  Icons.wb_sunny_rounded: 'assets/icons3d/wb_sunny_rounded.png',
  Icons.zoom_in_rounded: 'assets/icons3d/zoom_in_rounded.png',
  // Reuse existing artwork where the Material glyph variant has no dedicated asset.
  Icons.check_circle: 'assets/icons3d/check_circle_outline.png',
  Icons.refresh: 'assets/icons3d/refresh_rounded.png',
  Icons.play_arrow: 'assets/icons3d/play_arrow_rounded.png',
  Icons.delete: 'assets/icons3d/delete_outline_rounded.png',
  Icons.arrow_forward: 'assets/icons3d/arrow_forward_ios_rounded.png',
  Icons.stop: 'assets/icons3d/stop_rounded.png',
  Icons.notifications: 'assets/icons3d/notifications_rounded.png',
  Icons.delete_outline: 'assets/icons3d/delete_outline_rounded.png',
  Icons.arrow_back: 'assets/icons3d/arrow_back_rounded.png',
  Icons.settings: 'assets/icons3d/settings_rounded.png',
  Icons.pause: 'assets/icons3d/pause_rounded.png',
  Icons.error_outline: 'assets/icons3d/error_outline_rounded.png',
  Icons.edit: 'assets/icons3d/edit_rounded.png',
  Icons.calendar_today: 'assets/icons3d/calendar_today_outlined.png',
  Icons.menu_book: 'assets/icons3d/menu_book_rounded.png',
  Icons.favorite_rounded: 'assets/icons3d/favorite_rounded.png',
  Icons.favorite_border_rounded: 'assets/icons3d/favorite_border_rounded.png',
  Icons.volume_up: 'assets/icons3d/volume_up.png',
  Icons.volume_up_rounded: 'assets/icons3d/volume_up_rounded.png',
  Icons.volume_down: 'assets/icons3d/volume_down.png',
  Icons.volume_down_rounded: 'assets/icons3d/volume_down_rounded.png',
  Icons.volume_off: 'assets/icons3d/volume_off.png',
  Icons.volume_off_rounded: 'assets/icons3d/volume_off_rounded.png',
  Icons.star_border: 'assets/icons3d/star_border.png',
  Icons.public_rounded: 'assets/icons3d/public_rounded.png',
  Icons.book: 'assets/icons3d/book.png',
};

/// A 3D icon for a Material [IconData]. Drop-in for [Icon] at call sites:
/// [size] falls back to the ambient [IconTheme] size, as [Icon] does. [color]
/// is ignored for art that has its own colours.
class Icon3D extends StatelessWidget {
  const Icon3D(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final asset = kIcon3dAssets[icon];
    final iconSize = size ?? IconTheme.of(context).size ?? 24;
    if (asset == null) {
      return Icon(icon, size: iconSize, color: color, semanticLabel: semanticLabel);
    }
    return Image.asset(
      asset,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
