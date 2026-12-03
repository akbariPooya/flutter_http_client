import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;

  RetryInterceptor(this.dio, {required this.maxRetries});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    RequestOptions requestOptions = err.requestOptions;

    int retryCount = requestOptions.extra["retry_count"] ?? 0;

    if (retryCount < maxRetries) {
      requestOptions.extra["retry_count"] = retryCount + 1;

      try {
        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
}
