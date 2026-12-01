import '../../core/utils/birth_date.dart';

/// Sexo biológico, como no cadastro do SUS.
enum BiologicalSex {
  female('female', 'Feminino'),
  male('male', 'Masculino'),
  intersex('intersex', 'Intersexo');

  final String value;
  final String label;

  const BiologicalSex(this.value, this.label);

  static BiologicalSex? fromValue(Object? value) =>
      values.where((s) => s.value == value).firstOrNull;
}

class User {
  final String id;

  /// Nome completo (civil).
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;

  // Dados pessoais e de saúde. Todos opcionais: quem acabou de se
  // cadastrar ainda não informou.

  /// Nome social, quando a pessoa usa um. Tem prioridade na saudação.
  final String? socialName;

  /// CPF só com os 11 dígitos.
  final String? cpf;

  /// Cartão Nacional de Saúde (cartão do SUS), só com os 15 dígitos.
  final String? cns;

  /// Nome do plano de saúde. null: atendimento pelo SUS ou particular.
  final String? healthPlan;
  final BiologicalSex? biologicalSex;

  /// Tipo sanguíneo com o fator Rh, ex.: "O+".
  final String? bloodType;

  /// Data de nascimento (só o dia; vem como "AAAA-MM-DD" na API).
  final DateTime? birthDate;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    this.socialName,
    this.cpf,
    this.cns,
    this.healthPlan,
    this.biologicalSex,
    this.bloodType,
    this.birthDate,
  });

  /// Nome usado no app: o social, se houver; senão, o completo.
  String get displayName {
    final social = socialName?.trim() ?? '';
    return social.isEmpty ? name : social;
  }

  /// Primeiro nome, para a saudação da Home ("Olá, Maria").
  String get firstName => displayName.split(' ').first;

  /// Iniciais para o avatar ("Maria Souza" → "MS").
  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    socialName: json['socialName'] as String?,
    cpf: json['cpf'] as String?,
    cns: json['cns'] as String?,
    healthPlan: json['healthPlan'] as String?,
    biologicalSex: BiologicalSex.fromValue(json['biologicalSex']),
    bloodType: json['bloodType'] as String?,
    birthDate: json['birthDate'] is String
        ? BirthDate.parseIso(json['birthDate'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'createdAt': createdAt.toIso8601String(),
    'socialName': socialName,
    'cpf': cpf,
    'cns': cns,
    'healthPlan': healthPlan,
    'biologicalSex': biologicalSex?.value,
    'bloodType': bloodType,
    'birthDate': birthDate == null ? null : BirthDate.toIso(birthDate!),
  };
}
