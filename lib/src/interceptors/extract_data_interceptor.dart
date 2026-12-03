import 'package:dio/dio.dart';

class ExtractDataInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data.containsKey('data')) {
      response.data = response.data['data'];
    }
    super.onResponse(response, handler);
  }
}
