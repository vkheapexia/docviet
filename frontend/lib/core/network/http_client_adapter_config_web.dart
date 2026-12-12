import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Web adapter configuration enabling `withCredentials` so `HttpOnly; Secure;
/// SameSite=Strict` refresh cookies flow cleanly between web app and `api.`.
void configurePlatformHttpClientAdapter(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}
