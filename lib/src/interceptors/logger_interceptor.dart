import 'package:talker/talker.dart';
import 'package:talker_dio_logger/talker_dio_logger_interceptor.dart';
import 'package:talker_dio_logger/talker_dio_logger_settings.dart';

import '../http_log_settings.dart';

TalkerDioLogger talkerDioLogger(HttpLogSettings settings) {
  return TalkerDioLogger(
    settings: TalkerDioLoggerSettings(
      enabled: settings.enable,
      printResponseData: settings.response,
      printRequestData: settings.request,
      printErrorData: true,
      printErrorHeaders: false,
      printResponseHeaders: settings.responseHeader,
      printRequestHeaders: settings.requestHeader,
      printResponseRedirects: true,
      requestFilter: settings.requestFilter,
      responseFilter: settings.responseFilter,
      requestPen: AnsiPen()..gray,
      responsePen: AnsiPen()..gray,
    ),
  );
}
