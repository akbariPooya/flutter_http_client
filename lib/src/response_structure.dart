class ResponseStructure {
  final String messageKey;
  final String dataKey;
  final String? errorsKey;
  final String? messageCodeKey;

  ResponseStructure({
    this.messageKey = "message",
    this.dataKey = "data",
    this.errorsKey = "errors",
    this.messageCodeKey = "code",
  });
}
