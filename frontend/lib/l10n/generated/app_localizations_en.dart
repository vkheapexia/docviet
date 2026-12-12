// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'DocViet';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_stories => 'Stories';

  @override
  String get nav_profile => 'Profile';

  @override
  String get nav_studio => 'Studio';

  @override
  String get nav_admin => 'Admin';

  @override
  String get nav_login => 'Sign In';

  @override
  String get nav_logout => 'Sign Out';

  @override
  String get nav_coming_soon => 'Coming Soon';

  @override
  String get nav_locked_preview => 'Locked';

  @override
  String top_bar_route_hint(String path) {
    return 'docviet.app$path';
  }

  @override
  String get common_back_home => 'Back to Home';

  @override
  String get common_role_label => 'Active Role';

  @override
  String get common_api_base_url_label => 'API Endpoint';

  @override
  String get common_feature_flags_label => 'Feature Flags';

  @override
  String get common_enabled => 'Enabled';

  @override
  String get common_disabled => 'MVP Locked';

  @override
  String get home_page_title => 'Discover Stories';

  @override
  String get home_page_subtitle =>
      'Spatial Liquid Glass reading sanctuary — calm chrome, vivid stories.';

  @override
  String get home_routes_section_title => 'Spatial Preview & Guard Matrix';

  @override
  String get home_spotlight_title => 'Reading Experience Foundation';

  @override
  String get home_spotlight_subtitle =>
      'Pure white monochrome controls float over smoked glass so covers and pages stay vivid without glare.';

  @override
  String get home_quick_actions_title => 'Quick Routes';

  @override
  String get home_featured_card_badge => 'Chapter 1 Free';

  @override
  String get home_featured_card_title => 'Silent Lanterns';

  @override
  String get home_featured_card_meta => 'Illustrated Series · Preview Card';

  @override
  String get home_see_all_stories => 'See all stories';

  @override
  String get home_open_stories_cta => 'Browse Stories';

  @override
  String get home_open_studio_cta => 'Open Studio';

  @override
  String get home_open_coming_soon_cta => 'Locked Feature';

  @override
  String get stories_page_title => 'All Stories';

  @override
  String get stories_page_subtitle =>
      'Public catalog route accessible to Guests and signed-in readers.';

  @override
  String get auth_login_title => 'Sign In to DocViet';

  @override
  String get auth_login_subtitle =>
      'Google and Facebook OAuth flows will connect here in DV-012 / DV-013.';

  @override
  String auth_login_redirect_notice(String targetPath) {
    return 'Sign in is required to continue to $targetPath.';
  }

  @override
  String get auth_debug_sign_in_reader => 'Preview as Reader';

  @override
  String get auth_debug_sign_in_creator => 'Preview as Creator';

  @override
  String get auth_debug_sign_in_admin => 'Preview as Admin';

  @override
  String get auth_debug_sign_out => 'Reset to Guest';

  @override
  String get profile_page_title => 'Reader Profile';

  @override
  String get profile_page_subtitle =>
      'Protected route for authenticated users. Progress and preferences land in Phase 1.';

  @override
  String get studio_page_title => 'Creator Studio';

  @override
  String get studio_page_subtitle =>
      'Protected route restricted to the Creator role.';

  @override
  String get admin_page_title => 'Admin Console';

  @override
  String get admin_page_subtitle =>
      'Protected route restricted to the Admin role.';

  @override
  String get coming_soon_page_title => 'Coming Soon';

  @override
  String get coming_soon_page_subtitle =>
      'This feature is disabled in MVP via feature flags.';

  @override
  String get not_found_page_title => 'Page Not Found';

  @override
  String get not_found_page_subtitle =>
      'The requested page does not exist or is unavailable.';

  @override
  String get role_guest => 'Guest';

  @override
  String get role_reader => 'Reader';

  @override
  String get role_vip_reader => 'VIP Reader';

  @override
  String get role_creator => 'Creator';

  @override
  String get role_admin => 'Admin';

  @override
  String get debug_role_switcher_label => 'Dev Role';
}
