import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @app_title.
  ///
  /// In en, this message translates to:
  /// **'DocViet'**
  String get app_title;

  /// No description provided for @nav_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// No description provided for @nav_stories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get nav_stories;

  /// No description provided for @nav_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get nav_profile;

  /// No description provided for @nav_studio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get nav_studio;

  /// No description provided for @nav_admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get nav_admin;

  /// No description provided for @nav_login.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get nav_login;

  /// No description provided for @nav_logout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get nav_logout;

  /// No description provided for @nav_coming_soon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get nav_coming_soon;

  /// No description provided for @nav_locked_preview.
  ///
  /// In en, this message translates to:
  /// **'Locked Preview'**
  String get nav_locked_preview;

  /// No description provided for @nav_section_discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get nav_section_discover;

  /// No description provided for @nav_section_workspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get nav_section_workspace;

  /// No description provided for @nav_section_preview.
  ///
  /// In en, this message translates to:
  /// **'MVP Flags'**
  String get nav_section_preview;

  /// No description provided for @nav_collapse_sidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get nav_collapse_sidebar;

  /// No description provided for @nav_expand_sidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get nav_expand_sidebar;

  /// No description provided for @top_bar_search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search stories, genres, chapters...'**
  String get top_bar_search_placeholder;

  /// No description provided for @common_back_home.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get common_back_home;

  /// No description provided for @common_role_label.
  ///
  /// In en, this message translates to:
  /// **'Active Role'**
  String get common_role_label;

  /// No description provided for @common_api_base_url_label.
  ///
  /// In en, this message translates to:
  /// **'API Endpoint'**
  String get common_api_base_url_label;

  /// No description provided for @common_feature_flags_label.
  ///
  /// In en, this message translates to:
  /// **'Feature Flags'**
  String get common_feature_flags_label;

  /// No description provided for @common_language_label.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get common_language_label;

  /// No description provided for @common_enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get common_enabled;

  /// No description provided for @common_disabled.
  ///
  /// In en, this message translates to:
  /// **'MVP Locked'**
  String get common_disabled;

  /// No description provided for @locale_switcher_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get locale_switcher_tooltip;

  /// No description provided for @locale_en_short.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get locale_en_short;

  /// No description provided for @locale_vi_short.
  ///
  /// In en, this message translates to:
  /// **'VI'**
  String get locale_vi_short;

  /// No description provided for @locale_en_name.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get locale_en_name;

  /// No description provided for @locale_vi_name.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get locale_vi_name;

  /// No description provided for @home_page_title.
  ///
  /// In en, this message translates to:
  /// **'Discover Stories'**
  String get home_page_title;

  /// No description provided for @home_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Full-bleed Liquid Glass reading sanctuary — calm floating controls, edge-to-edge stories.'**
  String get home_page_subtitle;

  /// No description provided for @home_hero_badge.
  ///
  /// In en, this message translates to:
  /// **'Featured · Chapter 1 Free'**
  String get home_hero_badge;

  /// No description provided for @home_hero_title.
  ///
  /// In en, this message translates to:
  /// **'Silent Lanterns'**
  String get home_hero_title;

  /// No description provided for @home_hero_synopsis.
  ///
  /// In en, this message translates to:
  /// **'An illustrated nocturnal anthology with interactive speech bubbles and ambient score. Built to let artwork breathe edge-to-edge beneath floating Liquid Glass controls.'**
  String get home_hero_synopsis;

  /// No description provided for @home_shelf_weekly_title.
  ///
  /// In en, this message translates to:
  /// **'Top Weekly'**
  String get home_shelf_weekly_title;

  /// No description provided for @home_shelf_weekly_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Adaptive multi-column shelf — expands fluidly across desktop and ultrawide screens.'**
  String get home_shelf_weekly_subtitle;

  /// No description provided for @home_shelf_status_title.
  ///
  /// In en, this message translates to:
  /// **'Foundation Diagnostics'**
  String get home_shelf_status_title;

  /// No description provided for @home_story_chapter_meta.
  ///
  /// In en, this message translates to:
  /// **'Ch. {count} · Free Preview'**
  String home_story_chapter_meta(int count);

  /// No description provided for @home_story_sample_1.
  ///
  /// In en, this message translates to:
  /// **'Silent Lanterns'**
  String get home_story_sample_1;

  /// No description provided for @home_story_sample_2.
  ///
  /// In en, this message translates to:
  /// **'Paper Cranes at Dusk'**
  String get home_story_sample_2;

  /// No description provided for @home_story_sample_3.
  ///
  /// In en, this message translates to:
  /// **'Monsoon Courtyard'**
  String get home_story_sample_3;

  /// No description provided for @home_story_sample_4.
  ///
  /// In en, this message translates to:
  /// **'Glass Harbor'**
  String get home_story_sample_4;

  /// No description provided for @home_story_sample_5.
  ///
  /// In en, this message translates to:
  /// **'Echoes of Hue'**
  String get home_story_sample_5;

  /// No description provided for @home_story_sample_6.
  ///
  /// In en, this message translates to:
  /// **'Night Train North'**
  String get home_story_sample_6;

  /// No description provided for @home_see_all_stories.
  ///
  /// In en, this message translates to:
  /// **'See all stories'**
  String get home_see_all_stories;

  /// No description provided for @home_open_stories_cta.
  ///
  /// In en, this message translates to:
  /// **'Start Reading'**
  String get home_open_stories_cta;

  /// No description provided for @home_open_studio_cta.
  ///
  /// In en, this message translates to:
  /// **'Open Studio'**
  String get home_open_studio_cta;

  /// No description provided for @home_open_coming_soon_cta.
  ///
  /// In en, this message translates to:
  /// **'Locked Feature'**
  String get home_open_coming_soon_cta;

  /// No description provided for @stories_page_title.
  ///
  /// In en, this message translates to:
  /// **'All Stories'**
  String get stories_page_title;

  /// No description provided for @stories_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Public catalog route accessible to Guests and signed-in readers.'**
  String get stories_page_subtitle;

  /// No description provided for @auth_login_title.
  ///
  /// In en, this message translates to:
  /// **'Sign In to DocViet'**
  String get auth_login_title;

  /// No description provided for @auth_login_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with your Google account to save reading progress, comment, and rate stories.'**
  String get auth_login_subtitle;

  /// No description provided for @auth_continue_with_google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get auth_continue_with_google;

  /// No description provided for @auth_signing_in.
  ///
  /// In en, this message translates to:
  /// **'Redirecting to Google...'**
  String get auth_signing_in;

  /// No description provided for @auth_callback_title.
  ///
  /// In en, this message translates to:
  /// **'Completing Sign In'**
  String get auth_callback_title;

  /// No description provided for @auth_callback_verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying your DocViet session securely...'**
  String get auth_callback_verifying;

  /// No description provided for @auth_callback_failed_title.
  ///
  /// In en, this message translates to:
  /// **'Sign In Could Not Be Completed'**
  String get auth_callback_failed_title;

  /// No description provided for @auth_retry_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Try Signing In Again'**
  String get auth_retry_sign_in;

  /// No description provided for @auth_security_note.
  ///
  /// In en, this message translates to:
  /// **'No passwords stored. Sessions use short-lived in-memory tokens and HttpOnly cookies.'**
  String get auth_security_note;

  /// No description provided for @auth_debug_tools_label.
  ///
  /// In en, this message translates to:
  /// **'Local Dev Role Preview'**
  String get auth_debug_tools_label;

  /// No description provided for @auth_login_redirect_notice.
  ///
  /// In en, this message translates to:
  /// **'Sign in is required to continue to {targetPath}.'**
  String auth_login_redirect_notice(String targetPath);

  /// No description provided for @auth_debug_sign_in_reader.
  ///
  /// In en, this message translates to:
  /// **'Preview as Reader'**
  String get auth_debug_sign_in_reader;

  /// No description provided for @auth_debug_sign_in_creator.
  ///
  /// In en, this message translates to:
  /// **'Preview as Creator'**
  String get auth_debug_sign_in_creator;

  /// No description provided for @auth_debug_sign_in_admin.
  ///
  /// In en, this message translates to:
  /// **'Preview as Admin'**
  String get auth_debug_sign_in_admin;

  /// No description provided for @auth_debug_sign_out.
  ///
  /// In en, this message translates to:
  /// **'Reset to Guest'**
  String get auth_debug_sign_out;

  /// No description provided for @profile_page_title.
  ///
  /// In en, this message translates to:
  /// **'Reader Profile'**
  String get profile_page_title;

  /// No description provided for @profile_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Protected route for authenticated users. Progress and preferences land in Phase 1.'**
  String get profile_page_subtitle;

  /// No description provided for @studio_page_title.
  ///
  /// In en, this message translates to:
  /// **'Creator Studio'**
  String get studio_page_title;

  /// No description provided for @studio_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Protected route restricted to the Creator role.'**
  String get studio_page_subtitle;

  /// No description provided for @admin_page_title.
  ///
  /// In en, this message translates to:
  /// **'Admin Console'**
  String get admin_page_title;

  /// No description provided for @admin_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Protected route restricted to the Admin role.'**
  String get admin_page_subtitle;

  /// No description provided for @coming_soon_page_title.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get coming_soon_page_title;

  /// No description provided for @coming_soon_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'This feature is disabled in MVP via feature flags.'**
  String get coming_soon_page_subtitle;

  /// No description provided for @not_found_page_title.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get not_found_page_title;

  /// No description provided for @not_found_page_subtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested page does not exist or is unavailable.'**
  String get not_found_page_subtitle;

  /// No description provided for @role_guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get role_guest;

  /// No description provided for @role_reader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get role_reader;

  /// No description provided for @role_vip_reader.
  ///
  /// In en, this message translates to:
  /// **'VIP Reader'**
  String get role_vip_reader;

  /// No description provided for @role_creator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get role_creator;

  /// No description provided for @role_admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get role_admin;

  /// No description provided for @debug_role_switcher_label.
  ///
  /// In en, this message translates to:
  /// **'Dev Role'**
  String get debug_role_switcher_label;

  /// No description provided for @error_network_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach DocViet. Check your internet connection and try again.'**
  String get error_network_unavailable;

  /// No description provided for @error_request_timeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long to respond. Please try again.'**
  String get error_request_timeout;

  /// No description provided for @error_request_cancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get error_request_cancelled;

  /// No description provided for @error_validation_failed.
  ///
  /// In en, this message translates to:
  /// **'Some entered details are invalid. Please review and try again.'**
  String get error_validation_failed;

  /// No description provided for @error_invalid_request.
  ///
  /// In en, this message translates to:
  /// **'The request format is invalid.'**
  String get error_invalid_request;

  /// No description provided for @error_auth_required.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get error_auth_required;

  /// No description provided for @error_auth_token_expired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get error_auth_token_expired;

  /// No description provided for @error_auth_token_reused.
  ///
  /// In en, this message translates to:
  /// **'Your session was revoked for security reasons. Please sign in again.'**
  String get error_auth_token_reused;

  /// No description provided for @error_auth_user_banned.
  ///
  /// In en, this message translates to:
  /// **'This account has been suspended and cannot sign in.'**
  String get error_auth_user_banned;

  /// No description provided for @error_auth_oauth_state_invalid.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in session expired or became invalid. Please try again.'**
  String get error_auth_oauth_state_invalid;

  /// No description provided for @error_auth_oauth_failed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in could not be verified. Please try again.'**
  String get error_auth_oauth_failed;

  /// No description provided for @error_auth_email_not_verified.
  ///
  /// In en, this message translates to:
  /// **'Your Google account email must be verified before signing in.'**
  String get error_auth_email_not_verified;

  /// No description provided for @error_auth_csrf_validation_failed.
  ///
  /// In en, this message translates to:
  /// **'Security check failed for this request. Please reload the page and try again.'**
  String get error_auth_csrf_validation_failed;

  /// No description provided for @error_forbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get error_forbidden;

  /// No description provided for @error_chapter_locked.
  ///
  /// In en, this message translates to:
  /// **'This chapter is currently locked for your account.'**
  String get error_chapter_locked;

  /// No description provided for @error_age_confirmation_required.
  ///
  /// In en, this message translates to:
  /// **'Age confirmation (18+) is required before reading this story.'**
  String get error_age_confirmation_required;

  /// No description provided for @error_resource_not_found.
  ///
  /// In en, this message translates to:
  /// **'The requested item could not be found.'**
  String get error_resource_not_found;

  /// No description provided for @error_story_not_found.
  ///
  /// In en, this message translates to:
  /// **'This story could not be found or is no longer available.'**
  String get error_story_not_found;

  /// No description provided for @error_conflict.
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with the current state of the resource.'**
  String get error_conflict;

  /// No description provided for @error_chapter_number_taken.
  ///
  /// In en, this message translates to:
  /// **'This chapter number is already used in the story.'**
  String get error_chapter_number_taken;

  /// No description provided for @error_chapter_already_published.
  ///
  /// In en, this message translates to:
  /// **'This chapter has already been published.'**
  String get error_chapter_already_published;

  /// No description provided for @error_stale_version.
  ///
  /// In en, this message translates to:
  /// **'This item was updated elsewhere. Refresh to load the latest version.'**
  String get error_stale_version;

  /// No description provided for @error_rate_limited.
  ///
  /// In en, this message translates to:
  /// **'You are making requests too quickly. Please wait a moment and try again.'**
  String get error_rate_limited;

  /// No description provided for @error_rate_limited_with_retry.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again in {seconds} seconds.'**
  String error_rate_limited_with_retry(int seconds);

  /// No description provided for @error_internal_server.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get error_internal_server;

  /// No description provided for @error_unexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get error_unexpected;

  /// No description provided for @error_trace_id.
  ///
  /// In en, this message translates to:
  /// **'Reference ID: {traceId}'**
  String error_trace_id(String traceId);

  /// No description provided for @error_field_required.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get error_field_required;

  /// No description provided for @error_field_invalid.
  ///
  /// In en, this message translates to:
  /// **'This value is invalid.'**
  String get error_field_invalid;

  /// No description provided for @error_field_story_title_required.
  ///
  /// In en, this message translates to:
  /// **'Please enter a story title.'**
  String get error_field_story_title_required;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
