import 'package:shared_preferences/shared_preferences.dart';

import 'mock_backend.dart';

/// Banco de dados do mock dentro do app: um documento JSON guardado no
/// aparelho (SharedPreferences no Android/iOS, localStorage do navegador
/// na web). Cadastros, consultas e edições do perfil continuam lá depois
/// de fechar o app ou o navegador.
///
/// Só para o modo mock: com a API pela rede, quem guarda os dados é o
/// servidor.
class PrefsMockStore implements MockStore {
  PrefsMockStore([SharedPreferences? prefs]) : _prefs = prefs;

  static const _key = 'saude_ja.mock_db';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<String?> read() async => (await _instance).getString(_key);

  @override
  Future<void> write(String data) async =>
      (await _instance).setString(_key, data);

  @override
  Future<void> clear() async => (await _instance).remove(_key);
}
