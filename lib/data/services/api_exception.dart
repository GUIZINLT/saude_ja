/// Erro devolvido pela API (formato `{ "error": { code, message, fields } }`).
///
/// O ViewModel pode mostrar [message] direto na tela e usar [fields] para
/// marcar o campo com erro no formulário.
class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final Map<String, String> fields;

  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.fields = const {},
  });

  /// A requisição nem chegou ao servidor: sem internet, servidor desligado
  /// ou demorou demais para responder.
  const ApiException.network()
    : statusCode = 0,
      code = 'NETWORK_ERROR',
      message = 'Não foi possível conectar ao servidor. Verifique a conexão.',
      fields = const {};

  /// O servidor respondeu, mas está com problema (erro 5xx).
  const ApiException.serverUnavailable([this.statusCode = 503])
    : code = 'SERVER_UNAVAILABLE',
      message =
          'O servidor está fora do ar no momento. Tente de novo em alguns '
          'minutos.',
      fields = const {};

  factory ApiException.fromResponse(int statusCode, Object? body) {
    final error = body is Map && body['error'] is Map
        ? body['error'] as Map
        : const <String, dynamic>{};
    // 5xx sem o formato de erro da API (ex.: página de erro de um proxy).
    if (statusCode >= 500 && error.isEmpty) {
      return ApiException.serverUnavailable(statusCode);
    }
    final fields = error['fields'] is Map
        ? (error['fields'] as Map).map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          )
        : const <String, String>{};
    return ApiException(
      statusCode: statusCode,
      code: error['code']?.toString() ?? 'UNKNOWN_ERROR',
      message:
          error['message']?.toString() ?? 'Erro inesperado. Tente novamente.',
      fields: fields,
    );
  }

  bool get isUnauthorized => statusCode == 401;

  /// Sem conexão com o servidor (a requisição não chegou).
  bool get isNetworkError => statusCode == 0;

  /// Servidor fora do ar ou com erro interno.
  bool get isServerError => statusCode >= 500 || code == 'INVALID_RESPONSE';

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
