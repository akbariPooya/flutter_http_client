import 'package:dio/dio.dart';

extension DioResponseExtension on Response {
  String? get message {
    if (data is! Map<String, dynamic>) return null;
    if (!data!.containsKey("message")) return null;
    return data!["message"];
  }

  int? get messageId {
    if (data is! Map<String, dynamic>) return null;
    if (!data.containsKey("id")) return null;
    return data!["id"];
  }

  T? bodyData<T>() {
    if (data == null || data is! Map<String, dynamic>) return null;
    if (!data.containsKey("data")) return null;
    return data["data"] as T;
  }
}
