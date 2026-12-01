/// Regras dos documentos brasileiros (CPF e CNS) e dos tipos sanguíneos.
///
/// Dart puro: usado tanto pelas validações das telas quanto pelo backend
/// simulado (inclusive no `tool/mock_server.dart`).
abstract final class Documents {
  /// Tipos sanguíneos aceitos, com fator Rh.
  static const bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  static String digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  /// CPF com 11 dígitos e os dois dígitos verificadores corretos.
  /// Sequências repetidas (111.111.111-11) não valem.
  static bool isValidCpf(String value) {
    final d = digits(value);
    if (d.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(d)) return false;
    final n = d.split('').map(int.parse).toList();
    for (final k in [9, 10]) {
      var sum = 0;
      for (var i = 0; i < k; i++) {
        sum += n[i] * (k + 1 - i);
      }
      if ((sum * 10) % 11 % 10 != n[k]) return false;
    }
    return true;
  }

  /// CNS (cartão do SUS) com 15 dígitos, começando com 1, 2, 7, 8 ou 9, e
  /// soma ponderada (pesos 15 a 1) divisível por 11, como na regra do
  /// Ministério da Saúde.
  static bool isValidCns(String value) {
    final d = digits(value);
    if (d.length != 15 || !'12789'.contains(d[0])) return false;
    var sum = 0;
    for (var i = 0; i < 15; i++) {
      sum += int.parse(d[i]) * (15 - i);
    }
    return sum % 11 == 0;
  }
}
