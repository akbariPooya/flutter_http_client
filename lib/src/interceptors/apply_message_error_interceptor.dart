import 'package:dio/dio.dart';
import 'package:http_service/src/error_messages.dart';
import 'package:http_service/src/response_structure.dart';

class ApplyMessageErrorInterceptor extends Interceptor {
  final ErrorMessages errorMessages;
  final ResponseStructure structure;

  ApplyMessageErrorInterceptor(this.errorMessages, this.structure);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    return handler.next(err.copyWith(message: _getMessage(err)));
  }

  String? _getMessage(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        return errorMessages.connectionTimeout;

      case DioExceptionType.sendTimeout:
        return errorMessages.sendTimeout;

      case DioExceptionType.receiveTimeout:
        return errorMessages.receiveTimeout;

      case DioExceptionType.badCertificate:
        return errorMessages.badCertificate;

      case DioExceptionType.badResponse:
        if (err.response != null && err.response!.statusCode! >= 500) {
          return errorMessages.serverError;
        }

        if (err.response != null && err.response!.statusCode! == 401) {
          return errorMessages.errorLogin;
        }

        if (err.response?.data is Map && err.response?.data[structure.messageKey] != null) {
          return err.response!.data[structure.messageKey];
        } else {
          return errorMessages.badRequest;
        }

      case DioExceptionType.cancel:
        return errorMessages.requestCancelled;

      case DioExceptionType.connectionError:
        return errorMessages.connectionError;

      case DioExceptionType.unknown:
        return errorMessages.unknownError;

      default:
        if (err.message?.contains('SocketException') ?? false) {
          return errorMessages.noInternetConnection;
        }
        return errorMessages.unknownError;
    }
  }
}
