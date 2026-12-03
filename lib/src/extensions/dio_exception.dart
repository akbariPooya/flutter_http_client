import 'package:dio/dio.dart';

extension DioExceptionExtension on DioException {
  int? get statusCode => response?.statusCode;

  int? get messageCode => response?.data['code'];

  String? get message => response?.data['message'];
}
