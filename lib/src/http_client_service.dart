import 'package:dio/dio.dart';
import 'package:http_service/src/error_messages.dart';
import 'package:http_service/src/response_structure.dart';

import 'config/http_config.dart';
import 'extensions/map_extension.dart';
import 'http_log_settings.dart';
import 'interceptors/apply_message_error_interceptor.dart';
import 'interceptors/logger_interceptor.dart';
import 'interceptors/restructure_response_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/sentry_interceptor.dart';

typedef RefreshTokenRequest = RequestOptions Function(String token);

class HttpClientService {
  late final Dio _dio;

  final Future<String?> Function() getAccessToken;
  final Future<String?> Function() getRefreshToken;
  final void Function(Response response)? onRefreshToken;
  final HttpConfig? httpConfig;
  final HttpLogSettings? logSettings;

  Dio get raw => _dio;

  HttpClientService({
    required this.getAccessToken,
    required this.getRefreshToken,
    required this.onRefreshToken,
    BaseOptions? options,
    List<Interceptor>? interceptors,
    this.httpConfig,
    this.logSettings,
    ResponseStructure? structure,
    ErrorMessages? errorMessages,
    String contentType = "Application/json",
  }) {
    _dio = Dio(
      (options ?? BaseOptions()).copyWith(
        maxRedirects: httpConfig?.max_redirects,
        baseUrl: httpConfig?.base_url ?? "",
        contentType: contentType,
        connectTimeout: httpConfig?.connect_timeout,
        sendTimeout: httpConfig?.request_timeout,
        receiveTimeout: httpConfig?.response_timeout,
      ),
    );

    if (structure != null) {
      _dio.interceptors.add(RestructureInterceptor(structure));
      _dio.interceptors.add(ApplyMessageErrorInterceptor(errorMessages ?? const ErrorMessages(), structure));
    }

    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
    }

    if (logSettings?.enable ?? false) {
      _dio.interceptors.add(talkerDioLogger(logSettings!));
    }

    if ((httpConfig?.max_retries ?? 0) > 0) {
      _dio.interceptors.add(RetryInterceptor(_dio, maxRetries: httpConfig!.max_retries));
    }

    if (logSettings?.sendToSentry ?? false) {
      _dio.interceptors.add(SentryInterceptor(logSettings: logSettings!));
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    bool auth = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
  }) async {
    return _request(
      "get",
      path,
      onReceiveProgress: onReceiveProgress,
      auth: auth,
      cancelToken: cancelToken,
      logSettings: logSettings,
      options: options,
      queryParameters: queryParameters,
      maxRetries: maxRetries,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    data,
    bool auth = false,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
  }) async {
    return await _request<T>(
      "post",
      path,
      data: data,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      auth: auth,
      cancelToken: cancelToken,
      logSettings: logSettings,
      options: options,
      queryParameters: queryParameters,
      headers: headers,
      maxRetries: maxRetries,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    data,
    bool auth = false,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
  }) async {
    return _request(
      "put",
      path,
      data: data,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      auth: auth,
      cancelToken: cancelToken,
      logSettings: logSettings,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      maxRetries: maxRetries,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    data,
    bool auth = false,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    HttpLogSettings? logSettings,
  }) async {
    return _request(
      "delete",
      path,
      data: data,
      auth: auth,
      cancelToken: cancelToken,
      logSettings: logSettings,
      options: options,
      headers: headers,
      queryParameters: queryParameters,
      maxRetries: maxRetries,
    );
  }

  Future<Response<T>> postFormData<T>(
    String path, {
    required Map<String, dynamic> data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    bool auth = false,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
  }) async {
    final formData = FormData.fromMap(data);

    return _request(
      "post",
      path,
      data: formData,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      auth: auth,
      headers: headers,
      cancelToken: cancelToken,
      logSettings: logSettings,
      options: (options ?? Options()).copyWith(
        contentType: 'multipart/form-data',
      ),
      queryParameters: queryParameters,
      maxRetries: maxRetries,
    );
  }

  Future<Response<T>> _request<T>(
    String method,
    String path, {
    data,
    bool auth = false,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    int? maxRetries,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
    bool filterNullQuery = true,
    bool filterNullHeader = false,
  }) async {
    final dio = _dio.clone();

    Map<String, dynamic> header = options?.headers ?? {};

    header.addAll(await _header(auth: auth));

    if (logSettings != null && logSettings.enable) {
      dio.interceptors.add(talkerDioLogger(logSettings));
    }
    if (maxRetries != null && maxRetries > 0) {
      dio.interceptors.add(RetryInterceptor(dio, maxRetries: maxRetries));
    }

    if (filterNullHeader) {
      header = header.filterNulls();
    }

    if (filterNullQuery) {
      queryParameters = queryParameters?.filterNulls();
    }

    final response = await dio.request<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: (options ?? Options()).copyWith(
        headers: header,
        method: method,
      ),
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _attemptRefreshToken(dio, response);
  }

  Future<Response<T>> _attemptRefreshToken<T>(Dio dio, Response<T> response) async {
    if (response.statusCode == 401 && (httpConfig?.automatic_refresh_token ?? false)) {
      if ((await getRefreshToken()) != null) {
        final r = await refreshToken();

        if (r.statusCode != 200) return response;
      }

      return await dio.fetch(response.requestOptions);
    }

    return response;
  }

  Future<Response<T>> refreshToken<T>({
    Options? options,
    int? maxRetries,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    HttpLogSettings? logSettings,
  }) async {
    final request = httpConfig?.refresh_token_request((await getRefreshToken.call())!);

    if (request == null) {
      throw Exception("Refresh Token is not configured. Please config in HttpConfig");
    }

    final res = await _request<T>(
      auth: true,
      request.method,
      request.path,
      headers: request.headers,
      cancelToken: request.cancelToken,
      queryParameters: request.queryParameters,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      logSettings: logSettings,
      maxRetries: maxRetries,
      options: options,
    );

    onRefreshToken?.call(res);

    return res;
  }

  Future<Map<String, dynamic>> _header({required bool auth}) async {
    var header = <String, dynamic>{};

    if (auth) {
      var assesToken = await getAccessToken.call();
      if (assesToken != null && !assesToken.startsWith("Bearer")) {
        assesToken = "Bearer $assesToken";
      }
      header["Authorization"] = assesToken;
    }

    return header;
  }
}
