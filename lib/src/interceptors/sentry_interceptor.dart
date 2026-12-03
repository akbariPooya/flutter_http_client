import 'package:dio/dio.dart';
import 'package:http_service/src/extensions/dio_exception.dart';
import 'package:http_service/src/http_log_settings.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class SentryInterceptor extends Interceptor {
  final HttpLogSettings logSettings;

  SentryInterceptor({required this.logSettings});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!logSettings.sendToSentry || !_statusCodeFilter(err.statusCode)) return;

    await Sentry.captureException(
      err,
      stackTrace: err.stackTrace,
      withScope: (scope) {
        scope.setExtra('request', {
          'method': err.requestOptions.method,
          'url': err.requestOptions.uri.toString(),
          'headers': err.requestOptions.headers,
          'body': err.requestOptions.data,
        });
        if (err.response != null) {
          scope.setExtra('response', {
            'statusCode': err.response?.statusCode,
            'headers': err.response?.headers.map,
            'body': err.response?.data,
          });
        }
      },
    );

    return handler.next(err);
  }

  bool _statusCodeFilter(int? code) {
    final isExcluded = logSettings.excludeSentryStatusCode?.contains(code) ?? false;
    final isIncluded = logSettings.includeSentryStatusCode.contains(code);

    return isIncluded && !isExcluded;
  }
}
