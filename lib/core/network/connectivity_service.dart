import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Diz se o aparelho está com internet e avisa quando isso muda.
abstract interface class ConnectivityService {
  /// true = com conexão, false = sem conexão. Emite a cada mudança.
  Stream<bool> get changes;

  /// Confere agora.
  Future<bool> check();
}

/// Conexão real do aparelho (Wi-Fi, dados móveis, cabo...). Na web, usa o
/// estado de conexão do navegador.
class PlatformConnectivityService implements ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  static bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Stream<bool> get changes =>
      _connectivity.onConnectivityChanged.map(_isOnline).distinct();

  @override
  Future<bool> check() async =>
      _isOnline(await _connectivity.checkConnectivity());
}

/// Conexão simulada, usada no modo mock: o app funciona sem internet, mas
/// dá para simular a queda (Perfil › Modo de demonstração) e ver a tela de
/// "sem internet".
class SimulatedConnectivityService extends ChangeNotifier
    implements ConnectivityService {
  final _controller = StreamController<bool>.broadcast();
  bool _online = true;

  bool get isOnline => _online;

  void setOnline(bool online) {
    if (online == _online) return;
    _online = online;
    _controller.add(online);
    notifyListeners();
  }

  @override
  Stream<bool> get changes => _controller.stream;

  @override
  Future<bool> check() async => _online;

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }
}
