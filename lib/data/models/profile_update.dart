/// Corpo do PATCH /users/me: só os campos que o paciente pode alterar.
/// Campo null não é enviado (fica como está).
class ProfileUpdate {
  /// Texto vazio remove o nome social.
  final String? socialName;
  final String? email;
  final String? phone;

  /// Nos três abaixo, texto vazio remove a informação.
  final String? healthPlan;
  final String? cns;
  final String? bloodType;

  const ProfileUpdate({
    this.socialName,
    this.email,
    this.phone,
    this.healthPlan,
    this.cns,
    this.bloodType,
  });

  Map<String, dynamic> toJson() => {
    'socialName': ?socialName,
    'email': ?email,
    'phone': ?phone,
    'healthPlan': ?healthPlan,
    'cns': ?cns,
    'bloodType': ?bloodType,
  };
}
