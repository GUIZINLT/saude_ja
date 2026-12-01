import 'package:flutter/services.dart';

import 'birth_date.dart';

/// Formata CPF e CNS (cartão do SUS) para exibição, inteiros ou com parte
/// escondida (para não deixar o número todo à vista na tela).
abstract final class DocumentFormatter {
  /// 52998224725 → 529.982.247-25. Outro tamanho: devolve como veio.
  static String cpf(String digits) {
    final d = _digits(digits);
    if (d.length != 11) return digits;
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.'
        '${d.substring(6, 9)}-${d.substring(9)}';
  }

  /// 52998224725 → •••.982.247-•• (só o meio aparece).
  static String maskedCpf(String digits) {
    final d = _digits(digits);
    if (d.length != 11) return '•••';
    return '•••.${d.substring(3, 6)}.${d.substring(6, 9)}-••';
  }

  /// 700123456789002 → 700 1234 5678 9002. Outro tamanho: como veio.
  static String cns(String digits) {
    final d = _digits(digits);
    if (d.length != 15) return digits;
    return '${d.substring(0, 3)} ${d.substring(3, 7)} '
        '${d.substring(7, 11)} ${d.substring(11)}';
  }

  /// 700123456789002 → ••• •••• •••• 9002 (só os 4 últimos).
  static String maskedCns(String digits) {
    final d = _digits(digits);
    if (d.length != 15) return '•••';
    return '••• •••• •••• ${d.substring(11)}';
  }

  /// Formata o que houver de dígitos, mesmo incompleto (máscara enquanto
  /// digita): "529982" → "529.982".
  static String partialCpf(String value) {
    final d = _digits(value);
    final digits = d.length > 11 ? d.substring(0, 11) : d;
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) b.write('.');
      if (i == 9) b.write('-');
      b.write(digits[i]);
    }
    return b.toString();
  }

  /// Máscara do CNS enquanto digita: "7001234" → "700 1234".
  static String partialCns(String value) {
    final d = _digits(value);
    final digits = d.length > 15 ? d.substring(0, 15) : d;
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 7 || i == 11) b.write(' ');
      b.write(digits[i]);
    }
    return b.toString();
  }

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');
}

/// Máscara de CPF (000.000.000-00) para campos de texto.
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = DocumentFormatter.partialCpf(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Máscara de CNS (000 0000 0000 0000) para campos de texto.
class CnsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = DocumentFormatter.partialCns(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Máscara de data (DD/MM/AAAA) para campos de texto.
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = BirthDate.partialBr(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
