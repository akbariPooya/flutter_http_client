import 'package:dio/dio.dart';
import 'package:http_service/src/http_client_service.dart';

class HttpConfig {
  String? get base_url => null;

  Duration get connect_timeout => const Duration(seconds: 60);

  Duration get request_timeout => const Duration(seconds: 60);

  Duration get response_timeout => const Duration(seconds: 60);

  int get max_retries => 0;

  int? get max_redirects => null;

  bool get automatic_refresh_token => true;

  RefreshTokenRequest get refresh_token_request => (String token) {
        return RequestOptions(
          baseUrl: base_url,
          path: "",
          method: "post",
          data: {
            "refreshToken": token,
          },
        );
      };
}
