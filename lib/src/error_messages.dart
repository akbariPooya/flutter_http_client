class ErrorMessages {
  final String? connectionTimeout;
  final String? sendTimeout;
  final String? receiveTimeout;
  final String? badCertificate;
  final String? serverError;
  final String? errorLogin;
  final String? badRequest;
  final String? requestCancelled;
  final String? connectionError;
  final String? noInternetConnection;
  final String? unknownError;

  const ErrorMessages({
    this.connectionTimeout = "Connection timeout. Please try again.",
    this.sendTimeout = "Request send timeout.",
    this.receiveTimeout = "Response receive timeout.",
    this.badCertificate = "Bad SSL certificate.",
    this.serverError = "Server error. Please try again later.",
    this.errorLogin = "Login failed. Please check your credentials.",
    this.badRequest = "Bad request.",
    this.requestCancelled = "Request was cancelled.",
    this.connectionError = "Connection error occurred.",
    this.noInternetConnection = "No internet connection.",
    this.unknownError = "An unknown error occurred.",
  });
}
