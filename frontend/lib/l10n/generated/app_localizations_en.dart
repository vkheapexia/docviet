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
  String get common_back_home => 'Back to Home';

  @override
  String get common_role_label => 'Active Role';

  @override
  String get common_api_base_url_label => 'API Base URL';

  @override
  String get common_feature_flags_label => 'Feature Flags';

  @override
  String get common_enabled => 'Enabled';

  @override
  String get common_disabled => 'Disabled';

  @override
  String get home_page_title => 'Discover Stories';

  @override
  String get home_page_subtitle =>
      'DocViet Web/PWA skeleton running Dark Liquid Glass theme, Riverpod, and go_router.';

  @override
  String get home_routes_section_title => 'Route & Guard Matrix';

  @override
  String get home_open_stories_cta => 'Browse Stories';

  @override
  String get home_open_studio_cta => 'Open Studio';

  @override
  String get home_open_coming_soon_cta => 'Preview Locked Feature';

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
  String get debug_role_switcher_label => 'DEV SESSION';
}
