import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'api_exception.dart';
import 'json_api_service.dart';
import 'mock/mock_backend.dart';
import 'mock/prefs_mock_store.dart';

/// Falha que o mock pode simular, para demonstrar as telas de erro sem
/// desligar a internet de verdade.
enum MockFailure {
  /// Funciona normalmente.
  none,

  /// Como se o aparelho estivesse sem internet.
  network,

  /// Como se o servidor estivesse fora do ar (erro 503).
  server,
}

/// Implementação da API sem servidor: lê `assets/mock/*.json` e simula a
/// latência da rede com `Future.delayed`. Com um [MockStore] (no app, o
/// [PrefsMockStore]), o que muda fica salvo no aparelho.
///
/// Monta a mesma requisição que iria para o backend real (método, rota,
/// query, corpo, header Authorization) e entrega ao [MockBackend]. Assim, o
/// formato é exatamente o de docs/API.md.
class MockApiService extends JsonApiService {
  MockApiService({
    MockBackend? backend,
    MockStore? store,
    this.latency = const Duration(milliseconds: 600),
  }) : _backend =
           backend ??
           MockBackend(
             loader: (file) => rootBundle.loadString('assets/mock/$file'),
             store: store,
           );

  final MockBackend _backend;

  /// Atraso de cada chamada. Use Duration.zero nos testes.
  final Duration latency;

  /// Falha simulada nas próximas chamadas (Perfil › Modo de demonstração).
  MockFailure failure = MockFailure.none;

  /// Apaga o banco local e volta aos dados de exemplo.
  Future<void> resetData() => _backend.resetData();

  @override
  Future<Object?> send(
    String method,
    String path, {
    Map<String, String> query = const {},
    Map<String, dynamic>? body,
  }) async {
    await Future<void>.delayed(latency);
    switch (failure) {
      case MockFailure.network:
        throw const ApiException.network();
      case MockFailure.server:
        throw const ApiException.serverUnavailable();
      case MockFailure.none:
        break;
    }
    final response = await _backend.handle(
      method,
      path,
      query: query,
      // Passa pelo JSON como numa requisição de verdade.
      body: body == null ? null : jsonDecode(jsonEncode(body)),
      authorization: authorization,
    );
    if (!response.isSuccess) {
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
    return response.body;
  }
}
