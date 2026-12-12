import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/error/error_mapper.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:flutter/foundation.dart';

/// Discriminated result type for domain repositories and use cases.
@immutable
sealed class AppResult<T> {
  const AppResult();

  const factory AppResult.success(T value) = AppSuccess<T>;

  const factory AppResult.failure(Failure failure) = AppFailure<T>;

  bool get isSuccess => this is AppSuccess<T>;

  bool get isFailure => this is AppFailure<T>;

  T? get valueOrNull => switch (this) {
    AppSuccess<T>(:final value) => value,
    AppFailure<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    AppSuccess<T>() => null,
    AppFailure<T>(:final failure) => failure,
  };

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      AppSuccess<T>(:final value) => onSuccess(value),
      AppFailure<T>(:final failure) => onFailure(failure),
    };
  }

  AppResult<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      AppSuccess<T>(:final value) => AppSuccess<R>(transform(value)),
      AppFailure<T>(:final failure) => AppFailure<R>(failure),
    };
  }
}

final class AppSuccess<T> extends AppResult<T> {
  const AppSuccess(this.value);

  final T value;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppSuccess<T> && other.value == value);
  }

  @override
  int get hashCode => value.hashCode;
}

final class AppFailure<T> extends AppResult<T> {
  const AppFailure(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppFailure<T> && other.failure == failure);
  }

  @override
  int get hashCode => failure.hashCode;
}

/// Executes an async API/repository call and converts thrown [Failure] or
/// [DioException] instances into [AppFailure].
Future<AppResult<T>> guardApiCall<T>(Future<T> Function() action) async {
  try {
    final value = await action();
    return AppSuccess<T>(value);
  } on Failure catch (failure) {
    return AppFailure<T>(failure);
  } on DioException catch (exception) {
    return AppFailure<T>(ErrorMapper.fromDioException(exception));
  } on Exception catch (exception) {
    return AppFailure<T>(ErrorMapper.fromObject(exception));
  }
}
