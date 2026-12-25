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
  String get nav_locked_preview => 'Locked Preview';

  @override
  String get nav_section_discover => 'Discover';

  @override
  String get nav_section_workspace => 'Workspace';

  @override
  String get nav_section_preview => 'MVP Flags';

  @override
  String get nav_collapse_sidebar => 'Collapse sidebar';

  @override
  String get nav_expand_sidebar => 'Expand sidebar';

  @override
  String get top_bar_search_placeholder =>
      'Search stories, genres, chapters...';

  @override
  String get common_back_home => 'Back to Home';

  @override
  String get common_role_label => 'Active Role';

  @override
  String get common_api_base_url_label => 'API Endpoint';

  @override
  String get common_feature_flags_label => 'Feature Flags';

  @override
  String get common_language_label => 'Language';

  @override
  String get common_enabled => 'Enabled';

  @override
  String get common_disabled => 'MVP Locked';

  @override
  String get locale_switcher_tooltip => 'Switch language';

  @override
  String get locale_en_short => 'EN';

  @override
  String get locale_vi_short => 'VI';

  @override
  String get locale_en_name => 'English';

  @override
  String get locale_vi_name => 'Vietnamese';

  @override
  String get home_page_title => 'Discover Stories';

  @override
  String get home_page_subtitle =>
      'Full-bleed Liquid Glass reading sanctuary — calm floating controls, edge-to-edge stories.';

  @override
  String get home_hero_badge => 'Featured · Chapter 1 Free';

  @override
  String get home_hero_title => 'Silent Lanterns';

  @override
  String get home_hero_synopsis =>
      'An illustrated nocturnal anthology with interactive speech bubbles and ambient score. Built to let artwork breathe edge-to-edge beneath floating Liquid Glass controls.';

  @override
  String get home_shelf_weekly_title => 'Top Weekly';

  @override
  String get home_shelf_weekly_subtitle =>
      'Adaptive multi-column shelf — expands fluidly across desktop and ultrawide screens.';

  @override
  String get home_shelf_status_title => 'Foundation Diagnostics';

  @override
  String home_story_chapter_meta(int count) {
    return 'Ch. $count · Free Preview';
  }

  @override
  String get home_story_sample_1 => 'Silent Lanterns';

  @override
  String get home_story_sample_2 => 'Paper Cranes at Dusk';

  @override
  String get home_story_sample_3 => 'Monsoon Courtyard';

  @override
  String get home_story_sample_4 => 'Glass Harbor';

  @override
  String get home_story_sample_5 => 'Echoes of Hue';

  @override
  String get home_story_sample_6 => 'Night Train North';

  @override
  String get home_see_all_stories => 'See all stories';

  @override
  String get home_open_stories_cta => 'Start Reading';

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
      'Continue with your Google account to save reading progress, comment, and rate stories.';

  @override
  String get auth_continue_with_google => 'Continue with Google';

  @override
  String get auth_signing_in => 'Redirecting to Google...';

  @override
  String get auth_callback_title => 'Completing Sign In';

  @override
  String get auth_callback_verifying =>
      'Verifying your DocViet session securely...';

  @override
  String get auth_callback_failed_title => 'Sign In Could Not Be Completed';

  @override
  String get auth_retry_sign_in => 'Try Signing In Again';

  @override
  String get auth_security_note =>
      'No passwords stored. Sessions use short-lived in-memory tokens and HttpOnly cookies.';

  @override
  String get auth_debug_tools_label => 'Local Dev Role Preview';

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

  @override
  String get error_network_unavailable =>
      'Unable to reach DocViet. Check your internet connection and try again.';

  @override
  String get error_request_timeout =>
      'The request took too long to respond. Please try again.';

  @override
  String get error_request_cancelled => 'The request was cancelled.';

  @override
  String get error_validation_failed =>
      'Some entered details are invalid. Please review and try again.';

  @override
  String get error_invalid_request => 'The request format is invalid.';

  @override
  String get error_auth_required => 'Please sign in to continue.';

  @override
  String get error_auth_token_expired =>
      'Your session has expired. Please sign in again.';

  @override
  String get error_auth_token_reused =>
      'Your session was revoked for security reasons. Please sign in again.';

  @override
  String get error_auth_user_banned =>
      'This account has been suspended and cannot sign in.';

  @override
  String get error_auth_oauth_state_invalid =>
      'Your sign-in session expired or became invalid. Please try again.';

  @override
  String get error_auth_oauth_failed =>
      'Google sign-in could not be verified. Please try again.';

  @override
  String get error_auth_email_not_verified =>
      'Your Google account email must be verified before signing in.';

  @override
  String get error_auth_csrf_validation_failed =>
      'Security check failed for this request. Please reload the page and try again.';

  @override
  String get error_forbidden =>
      'You do not have permission to perform this action.';

  @override
  String get error_chapter_locked =>
      'This chapter is currently locked for your account.';

  @override
  String get error_age_confirmation_required =>
      'Age confirmation (18+) is required before reading this story.';

  @override
  String get error_resource_not_found =>
      'The requested item could not be found.';

  @override
  String get error_story_not_found =>
      'This story could not be found or is no longer available.';

  @override
  String get error_conflict =>
      'This action conflicts with the current state of the resource.';

  @override
  String get error_chapter_number_taken =>
      'This chapter number is already used in the story.';

  @override
  String get error_chapter_already_published =>
      'This chapter has already been published.';

  @override
  String get error_stale_version =>
      'This item was updated elsewhere. Refresh to load the latest version.';

  @override
  String get error_rate_limited =>
      'You are making requests too quickly. Please wait a moment and try again.';

  @override
  String error_rate_limited_with_retry(int seconds) {
    return 'Too many requests. Please try again in $seconds seconds.';
  }

  @override
  String get error_internal_server =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get error_unexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String error_trace_id(String traceId) {
    return 'Reference ID: $traceId';
  }

  @override
  String get error_field_required => 'This field is required.';

  @override
  String get error_field_invalid => 'This value is invalid.';

  @override
  String get error_field_story_title_required => 'Please enter a story title.';
}
