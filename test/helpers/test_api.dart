import 'dart:io';

import 'package:saude_ja/data/services/mock/mock_backend.dart';
import 'package:saude_ja/data/services/mock_api_service.dart';

const _mockFiles = [
  'users.json',
  'specialties.json',
  'doctors.json',
  'schedules.json',
  'appointments.json',
];

final Map<String, String> _cache = {};

/// Lê os JSONs de assets/mock uma vez. Chame em setUpAll, fora do
/// testWidgets, porque leitura de arquivo não roda no relógio falso.
Future<void> loadMockAssets() async {
  for (final f in _mockFiles) {
    _cache[f] ??= await File('assets/mock/$f').readAsString();
  }
}

/// MockBackend com os dados de assets/mock, relógio fixo
/// (ter, 24/11/2026 07:00) e código de recuperação de senha fixo
/// ("123456").
MockBackend createTestBackend({DateTime Function()? clock, MockStore? store}) =>
    MockBackend(
      loader: (f) async => _cache[f]!,
      store: store,
      clock: clock ?? () => DateTime(2026, 11, 24, 7),
      resetCodeGenerator: () => '123456',
    );

/// MockApiService sem atraso, sobre o [createTestBackend].
MockApiService createTestApi({MockStore? store}) => MockApiService(
  latency: Duration.zero,
  backend: createTestBackend(store: store),
);

/// Banco do mock só na memória: simula o que fica salvo no aparelho entre
/// uma abertura do app e outra.
class MemoryMockStore implements MockStore {
  String? data;
  int writes = 0;

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String value) async {
    data = value;
    writes++;
  }

  @override
  Future<void> clear() async => data = null;
}
