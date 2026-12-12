import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/error/error_mapper.dart';

/// Final interceptor in the Dio pipeline: normalizes every [DioException] into
/// DocViet's sealed `Failure` stored in `DioException.error`.
class ErrorInterceptor extends Interceptor {
  const ErrorInterceptor();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = ErrorMapper.fromDioException(err);
    handler.next(err.copyWith(error: failure));
  }
}
