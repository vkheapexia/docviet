import 'package:dio/dio.dart';

/// IO / VM default adapter configuration (Mobile & `flutter test`).
void configurePlatformHttpClientAdapter(Dio dio) {
  // Default IOHttpClientAdapter is already configured by Dio on IO platforms.
}
