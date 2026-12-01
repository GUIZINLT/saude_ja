import '../../core/utils/birth_date.dart';
import 'user.dart';

/// Corpo de POST /auth/register.
///
/// A confirmação de senha da tela de Cadastro é validada só no app
/// (ViewModel) e não é enviada para a API.
class RegisterRequest {
  final String name;
  final String email;
  final String phone;
  final String password;
  final bool acceptedTerms;

  /// CPF (com ou sem pontuação; a API guarda só os dígitos).
  final String cpf;
  final BiologicalSex biologicalSex;
  final DateTime birthDate;

  const RegisterRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.acceptedTerms,
    required this.cpf,
    required this.biologicalSex,
    required this.birthDate,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'password': password,
    'acceptedTerms': acceptedTerms,
    'cpf': cpf,
    'biologicalSex': biologicalSex.value,
    'birthDate': BirthDate.toIso(birthDate),
  };
}
