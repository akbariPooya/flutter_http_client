import 'package:dio/dio.dart';

class HttpLogSettings {
  HttpLogSettings({
    required this.enable,
    required this.response,
    required this.request,
    required this.responseHeader,
    required this.requestHeader,
    this.sendToSentry = false,
    List<int>? includeSentryStatusCode,
    this.excludeSentryStatusCode,
    this.responseFilter,
    this.requestFilter,
    this.includeUrls = "*",
    this.excludeUrls,
  }) {
    this.includeSentryStatusCode = includeSentryStatusCode ?? List.generate(600 - 400, (i) => i + 400);
  }

  final bool enable;

  final bool response;

  final bool request;

  final bool responseHeader;

  final bool requestHeader;

  final bool sendToSentry;

  final bool Function(Response response)? responseFilter;

  final bool Function(RequestOptions request)? requestFilter;

  final dynamic includeUrls;

  final dynamic excludeUrls;

  late final List<int> includeSentryStatusCode;
  final List<int>? excludeSentryStatusCode;
}
