import 'package:flutter/foundation.dart';

import '../../../core/utils/document_formatter.dart';
import '../../../core/utils/documents.dart';
import '../../../core/utils/phone_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/profile_update.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/api_exception.dart';

/// Campos do perfil que o paciente pode editar.
enum ProfileField {
  socialName('socialName', 'nome social'),
  email('email', 'e-mail'),
  phone('phone', 'telefone'),
  healthPlan('healthPlan', 'plano de saúde'),
  cns('cns', 'CNS'),
  bloodType('bloodType', 'tipo sanguíneo');

  /// Nome do campo na API (e em `error.fields`).
  final String apiName;

  /// Nome para as mensagens ("Editar nome social").
  final String label;

  const ProfileField(this.apiName, this.label);
}

/// Edição de um campo do perfil (nome social, e-mail, telefone, plano de
/// saúde, CNS ou tipo sanguíneo): valida
/// antes de enviar com as mesmas regras da API e mostra os erros dela
/// (ex.: e-mail já usado por outra conta).
class EditProfileFieldViewModel extends ChangeNotifier {
  EditProfileFieldViewModel(this._auth, this.field)
    : _value = _initialValue(_auth, field),
      _initial = _initialValue(_auth, field);

  final AuthRepository _auth;
  final ProfileField field;

  String _value;
  final String _initial;
  bool _submitted = false;
  bool _isSaving = false;
  String? _serverError;

  static String _initialValue(AuthRepository auth, ProfileField field) {
    final user = auth.currentUser;
    if (user == null) return '';
    return switch (field) {
      ProfileField.socialName => user.socialName ?? '',
      ProfileField.email => user.email,
      ProfileField.phone => PhoneFormatter.format(user.phone),
      ProfileField.healthPlan => user.healthPlan ?? '',
      ProfileField.cns => DocumentFormatter.partialCns(user.cns ?? ''),
      ProfileField.bloodType => user.bloodType ?? '',
    };
  }

  String get initialValue => _initial;

  /// Valor atual (o tipo sanguíneo é escolhido em botões, não digitado).
  String get value => _value;
  bool get isSaving => _isSaving;

  /// Erro do campo: o da API ou, depois de tentar salvar, o da validação.
  String? get error => _serverError ?? (_submitted ? _validate() : null);

  String? _validate() {
    switch (field) {
      case ProfileField.email:
        return Validators.email(_value);
      case ProfileField.phone:
        return Validators.phone(_value);
      case ProfileField.socialName:
        final v = _value.trim();
        if (v.length > 80) return 'O nome social pode ter até 80 caracteres.';
        if (v.length == 1) return 'O nome social precisa de 2 letras ou mais.';
        return null;
      case ProfileField.healthPlan:
        return _value.trim().length > 60
            ? 'O nome do plano pode ter até 60 caracteres.'
            : null;
      case ProfileField.cns:
        return Validators.cns(_value);
      case ProfileField.bloodType:
        return _value.isEmpty || Documents.bloodTypes.contains(_value)
            ? null
            : 'Tipo sanguíneo inválido.';
    }
  }

  void setValue(String value) {
    _value = value;
    _serverError = null;
    notifyListeners();
  }

  /// Salva. Devolve true se deu certo (ou se nada mudou).
  Future<bool> save() async {
    _submitted = true;
    if (_validate() != null) {
      notifyListeners();
      return false;
    }
    final value = _value.trim();
    if (value == _initial.trim()) return true;

    _isSaving = true;
    _serverError = null;
    notifyListeners();
    try {
      await _auth.updateProfile(switch (field) {
        ProfileField.socialName => ProfileUpdate(socialName: value),
        ProfileField.email => ProfileUpdate(email: value),
        ProfileField.phone => ProfileUpdate(phone: value),
        ProfileField.healthPlan => ProfileUpdate(healthPlan: value),
        ProfileField.cns => ProfileUpdate(cns: value),
        ProfileField.bloodType => ProfileUpdate(bloodType: value),
      });
      return true;
    } on ApiException catch (e) {
      _serverError = e.fields[field.apiName] ?? e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
