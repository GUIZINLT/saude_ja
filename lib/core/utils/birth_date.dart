/// Data de nascimento: leitura do que a pessoa digita (DD/MM/AAAA), formato
/// da API (AAAA-MM-DD), validação e idade.
///
/// Dart puro: usado pela tela de Cadastro, pelo Perfil e pelo backend
/// simulado.
abstract final class BirthDate {
  /// Idade máxima aceita.
  static const maxAge = 130;

  /// "15/03/1990" → 1990-03-15. Null se não for uma data de verdade
  /// (ex.: 31/02/1990).
  static DateTime? parseBr(String value) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(value.trim());
    if (m == null) return null;
    return _date(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  }

  /// "1990-03-15" → 1990-03-15. Null se não for uma data de verdade.
  static DateTime? parseIso(String value) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (m == null) return null;
    return _date(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  static DateTime? _date(int y, int mo, int d) {
    final date = DateTime(y, mo, d);
    if (date.year != y || date.month != mo || date.day != d) return null;
    return date;
  }

  /// 1990-03-15 → "1990-03-15" (formato da API).
  static String toIso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// 1990-03-15 → "15/03/1990".
  static String toBr(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year.toString().padLeft(4, '0')}';

  /// Anos completos em [today].
  static int age(DateTime birth, DateTime today) {
    var years = today.year - birth.year;
    if (today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day)) {
      years--;
    }
    return years;
  }

  /// Mensagem de erro, ou null se a data serve como nascimento: não pode
  /// ser no futuro nem de mais de [maxAge] anos atrás.
  static String? check(DateTime? birth, DateTime today) {
    if (birth == null) return 'Data inválida. Use DD/MM/AAAA.';
    final day = DateTime(today.year, today.month, today.day);
    if (birth.isAfter(day)) {
      return 'A data de nascimento não pode ser no futuro.';
    }
    if (age(birth, day) > maxAge) return 'Confira o ano de nascimento.';
    return null;
  }

  /// Máscara enquanto digita: "15031990" → "15/03/1990".
  static String partialBr(String value) {
    final d = value.replaceAll(RegExp(r'\D'), '');
    final digits = d.length > 8 ? d.substring(0, 8) : d;
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) b.write('/');
      b.write(digits[i]);
    }
    return b.toString();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
