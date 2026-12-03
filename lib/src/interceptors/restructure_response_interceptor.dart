import 'package:dio/dio.dart';
import 'package:http_service/src/response_structure.dart';

class RestructureInterceptor extends Interceptor {
  final ResponseStructure structure;

  RestructureInterceptor(this.structure);

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is Map) {
      response.data = {
        "data": response.data[structure.dataKey],
        "message": response.data[structure.messageKey],
        if (structure.messageCodeKey != null) "code": response.data[structure.messageCodeKey],
        if (structure.errorsKey != null) "errors": response.data[structure.errorsKey],
      };
    }

    return handler.next(response);
  }
}
