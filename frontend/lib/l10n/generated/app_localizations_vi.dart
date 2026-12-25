// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get app_title => 'DocViet';

  @override
  String get nav_home => 'Trang chủ';

  @override
  String get nav_stories => 'Truyện';

  @override
  String get nav_profile => 'Hồ sơ';

  @override
  String get nav_studio => 'Studio';

  @override
  String get nav_admin => 'Quản trị';

  @override
  String get nav_login => 'Đăng nhập';

  @override
  String get nav_logout => 'Đăng xuất';

  @override
  String get nav_coming_soon => 'Sắp ra mắt';

  @override
  String get nav_locked_preview => 'Xem trước khóa';

  @override
  String get nav_section_discover => 'Khám phá';

  @override
  String get nav_section_workspace => 'Không gian';

  @override
  String get nav_section_preview => 'Cờ MVP';

  @override
  String get nav_collapse_sidebar => 'Thu gọn thanh bên';

  @override
  String get nav_expand_sidebar => 'Mở rộng thanh bên';

  @override
  String get top_bar_search_placeholder => 'Tìm truyện, thể loại, chương...';

  @override
  String get common_back_home => 'Về trang chủ';

  @override
  String get common_role_label => 'Vai trò hiện tại';

  @override
  String get common_api_base_url_label => 'Địa chỉ API';

  @override
  String get common_feature_flags_label => 'Cờ tính năng';

  @override
  String get common_language_label => 'Ngôn ngữ';

  @override
  String get common_enabled => 'Đang bật';

  @override
  String get common_disabled => 'Đang khóa MVP';

  @override
  String get locale_switcher_tooltip => 'Chuyển đổi ngôn ngữ';

  @override
  String get locale_en_short => 'EN';

  @override
  String get locale_vi_short => 'VI';

  @override
  String get locale_en_name => 'Tiếng Anh';

  @override
  String get locale_vi_name => 'Tiếng Việt';

  @override
  String get home_page_title => 'Khám phá truyện';

  @override
  String get home_page_subtitle =>
      'Không gian đọc Liquid Glass tràn viền — điều khiển nổi êm dịu, tôn trọn từng khung tranh.';

  @override
  String get home_hero_badge => 'Nổi bật · Đọc thử Chương 1';

  @override
  String get home_hero_title => 'Đèn Lồng Lặng Gió';

  @override
  String get home_hero_synopsis =>
      'Tuyển tập truyện tranh minh họa màn đêm kèm thoại bong bóng tương tác và nhạc nền không gian, để từng bức họa trải rộng mượt mà dưới lớp điều khiển Liquid Glass.';

  @override
  String get home_shelf_weekly_title => 'Nổi bật tuần này';

  @override
  String get home_shelf_weekly_subtitle =>
      'Kệ truyện tự thích ứng đa cột — mở rộng linh hoạt trên màn hình desktop và siêu rộng.';

  @override
  String get home_shelf_status_title => 'Trạng thái nền tảng';

  @override
  String home_story_chapter_meta(int count) {
    return 'Ch. $count · Đọc thử miễn phí';
  }

  @override
  String get home_story_sample_1 => 'Đèn Lồng Lặng Gió';

  @override
  String get home_story_sample_2 => 'Hạc Giấy Lúc Hoàng Hôn';

  @override
  String get home_story_sample_3 => 'Sân Mưa Mùa Gió';

  @override
  String get home_story_sample_4 => 'Bến Cảng Pha Lê';

  @override
  String get home_story_sample_5 => 'Âm Vang Cố Đô';

  @override
  String get home_story_sample_6 => 'Chuyến Tàu Đêm Phương Bắc';

  @override
  String get home_see_all_stories => 'Xem tất cả truyện';

  @override
  String get home_open_stories_cta => 'Bắt đầu đọc';

  @override
  String get home_open_studio_cta => 'Mở Studio';

  @override
  String get home_open_coming_soon_cta => 'Tính năng đang khóa';

  @override
  String get stories_page_title => 'Tất cả truyện';

  @override
  String get stories_page_subtitle =>
      'Danh mục công khai dành cho Khách và Độc giả đã đăng nhập.';

  @override
  String get auth_login_title => 'Đăng nhập DocViet';

  @override
  String get auth_login_subtitle =>
      'Tiếp tục với tài khoản Google để lưu tiến độ đọc, bình luận và đánh giá truyện.';

  @override
  String get auth_continue_with_google => 'Tiếp tục với Google';

  @override
  String get auth_signing_in => 'Đang chuyển đến Google...';

  @override
  String get auth_callback_title => 'Đang hoàn tất đăng nhập';

  @override
  String get auth_callback_verifying =>
      'Đang xác thực phiên DocViet an toàn...';

  @override
  String get auth_callback_failed_title => 'Không thể hoàn tất đăng nhập';

  @override
  String get auth_retry_sign_in => 'Thử đăng nhập lại';

  @override
  String get auth_security_note =>
      'Không lưu mật khẩu. Phiên dùng token ngắn hạn trong bộ nhớ và cookie HttpOnly.';

  @override
  String get auth_debug_tools_label => 'Chế độ xem thử vai trò (Dev)';

  @override
  String auth_login_redirect_notice(String targetPath) {
    return 'Vui lòng đăng nhập để tiếp tục truy cập $targetPath.';
  }

  @override
  String get auth_debug_sign_in_reader => 'Xem thử vai Độc giả';

  @override
  String get auth_debug_sign_in_creator => 'Xem thử vai Tác giả';

  @override
  String get auth_debug_sign_in_admin => 'Xem thử vai Quản trị';

  @override
  String get auth_debug_sign_out => 'Trở về vai Khách';

  @override
  String get profile_page_title => 'Hồ sơ độc giả';

  @override
  String get profile_page_subtitle =>
      'Trang bảo vệ dành cho người dùng đã đăng nhập. Tiến độ đọc và tùy chọn sẽ hoàn thiện ở Phase 1.';

  @override
  String get studio_page_title => 'Studio Tác giả';

  @override
  String get studio_page_subtitle =>
      'Khu vực bảo vệ chỉ dành cho tài khoản Tác giả.';

  @override
  String get admin_page_title => 'Bảng quản trị';

  @override
  String get admin_page_subtitle =>
      'Khu vực bảo vệ chỉ dành cho Quản trị viên.';

  @override
  String get coming_soon_page_title => 'Sắp ra mắt';

  @override
  String get coming_soon_page_subtitle =>
      'Tính năng này đang tạm khóa ở bản MVP thông qua feature flags.';

  @override
  String get not_found_page_title => 'Không tìm thấy trang';

  @override
  String get not_found_page_subtitle =>
      'Trang bạn yêu cầu không tồn tại hoặc hiện không khả dụng.';

  @override
  String get role_guest => 'Khách';

  @override
  String get role_reader => 'Độc giả';

  @override
  String get role_vip_reader => 'Độc giả VIP';

  @override
  String get role_creator => 'Tác giả';

  @override
  String get role_admin => 'Quản trị';

  @override
  String get debug_role_switcher_label => 'Vai thử';

  @override
  String get error_network_unavailable =>
      'Không thể kết nối đến DocViet. Vui lòng kiểm tra mạng và thử lại.';

  @override
  String get error_request_timeout =>
      'Yêu cầu phản hồi quá lâu. Vui lòng thử lại.';

  @override
  String get error_request_cancelled => 'Yêu cầu đã bị hủy.';

  @override
  String get error_validation_failed =>
      'Một số thông tin nhập chưa hợp lệ. Vui lòng kiểm tra lại.';

  @override
  String get error_invalid_request => 'Định dạng yêu cầu không hợp lệ.';

  @override
  String get error_auth_required => 'Vui lòng đăng nhập để tiếp tục.';

  @override
  String get error_auth_token_expired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get error_auth_token_reused =>
      'Phiên đăng nhập đã bị thu hồi vì lý do bảo mật. Vui lòng đăng nhập lại.';

  @override
  String get error_auth_user_banned =>
      'Tài khoản này đã bị tạm khóa và không thể đăng nhập.';

  @override
  String get error_auth_oauth_state_invalid =>
      'Phiên xác thực đã hết hạn hoặc không hợp lệ. Vui lòng thử lại.';

  @override
  String get error_auth_oauth_failed =>
      'Không thể xác minh đăng nhập Google. Vui lòng thử lại.';

  @override
  String get error_auth_email_not_verified =>
      'Email tài khoản Google của bạn cần được xác minh trước khi đăng nhập.';

  @override
  String get error_auth_csrf_validation_failed =>
      'Kiểm tra bảo mật cho yêu cầu thất bại. Hãy tải lại trang và thử lại.';

  @override
  String get error_forbidden => 'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get error_chapter_locked =>
      'Chương này hiện đang bị khóa đối với tài khoản của bạn.';

  @override
  String get error_age_confirmation_required =>
      'Bạn cần xác nhận đủ 18 tuổi trước khi đọc tác phẩm này.';

  @override
  String get error_resource_not_found =>
      'Không tìm thấy nội dung được yêu cầu.';

  @override
  String get error_story_not_found =>
      'Không tìm thấy truyện này hoặc nội dung không còn khả dụng.';

  @override
  String get error_conflict =>
      'Thao tác xung đột với trạng thái hiện tại của dữ liệu.';

  @override
  String get error_chapter_number_taken =>
      'Số chương này đã được sử dụng trong truyện.';

  @override
  String get error_chapter_already_published =>
      'Chương này đã được xuất bản trước đó.';

  @override
  String get error_stale_version =>
      'Nội dung đã được cập nhật ở nơi khác. Hãy tải lại phiên bản mới nhất.';

  @override
  String get error_rate_limited =>
      'Bạn thao tác quá nhanh. Vui lòng chờ một lát rồi thử lại.';

  @override
  String error_rate_limited_with_retry(int seconds) {
    return 'Quá nhiều yêu cầu. Vui lòng thử lại sau $seconds giây.';
  }

  @override
  String get error_internal_server =>
      'Hệ thống gặp sự cố tạm thời. Vui lòng thử lại sau.';

  @override
  String get error_unexpected =>
      'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.';

  @override
  String error_trace_id(String traceId) {
    return 'Mã tra cứu: $traceId';
  }

  @override
  String get error_field_required => 'Trường này là bắt buộc.';

  @override
  String get error_field_invalid => 'Giá trị này không hợp lệ.';

  @override
  String get error_field_story_title_required =>
      'Vui lòng nhập tiêu đề truyện.';
}
