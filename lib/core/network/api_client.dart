import 'package:dio/dio.dart';
import '../../config/api_endpoints.dart';
import '../../config/app_config.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(milliseconds: AppConfig.connectTimeoutMs),
        sendTimeout: const Duration(milliseconds: AppConfig.sendTimeoutMs),
        receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeoutMs),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(AuthInterceptor());
  }

  static final _pendingPosts = <String>{};
  static DateTime? _lastSuccess;
  static Future<void>? _starting;

  Future<void> _ensureReady() async {
    final last = _lastSuccess;
    if (last != null && DateTime.now().difference(last).inMinutes < 10) return;
    await (_starting ??= _checkHealth().whenComplete(() => _starting = null));
  }

  Future<void> _checkHealth() async {
    final result = await get(ApiEndpoints.health);
    if (result is! Map || result['success'] != true) {
      throw ApiException(message: 'Server is starting or unavailable. Please try again shortly.');
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await dio.get(
          path,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        );
        if (path != ApiEndpoints.health) _lastSuccess = DateTime.now();
        return response.data;
      } on DioException catch (e) {
        final transient = e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError ||
            [502, 503, 504].contains(e.response?.statusCode);
        if (attempt != 0 || !transient || cancelToken?.isCancelled == true) {
          throw ApiException.fromDioException(e);
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    if (!_pendingPosts.add(path)) {
      throw ApiException(message: 'This request is already in progress.');
    }
    try {
      if (path == ApiEndpoints.register || path == ApiEndpoints.login) {
        await _ensureReady();
      }
      final response = await dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );
      _lastSuccess = DateTime.now();
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } finally {
      _pendingPosts.remove(path);
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
