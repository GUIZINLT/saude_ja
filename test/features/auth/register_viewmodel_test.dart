import 'package:flutter_test/flutter_test.dart';
import 'package:saude_ja/data/models/user.dart';
import 'package:saude_ja/data/repositories/auth_repository.dart';
import 'package:saude_ja/features/auth/viewmodels/register_viewmodel.dart';

import '../../helpers/test_api.dart';

void main() {
  late AuthRepository auth;
  late RegisterViewModel vm;

  setUpAll(loadMockAssets);

  setUp(() {
    auth = AuthRepository(createTestApi());
    vm = RegisterViewModel(auth);
  });

  void fillValid({String email = 'joao@email.com'}) {
    vm
      ..setName('João Silva')
      ..setEmail(email)
      ..setPhone('(63) 98888-7777')
      ..setCpf('111.444.777-35')
      ..setBirthDate('20/06/1995')
      ..setBiologicalSex(BiologicalSex.male)
      ..setPassword('segredo1')
      ..setConfirmPassword('segredo1')
      ..setAcceptedTerms(true);
  }

  test('formulário vazio mostra todos os erros', () async {
    expect(await vm.submit(), isFalse);
    expect(vm.nameError, isNotNull);
    expect(vm.emailError, isNotNull);
    expect(vm.phoneError, isNotNull);
    expect(vm.cpfError, 'Informe o CPF.');
    expect(vm.biologicalSexError, 'Escolha o sexo biológico.');
    expect(vm.birthDateError, 'Informe a data de nascimento.');
    expect(vm.passwordError, isNotNull);
    expect(vm.confirmPasswordError, isNotNull);
    expect(vm.termsError, 'É preciso aceitar os termos de uso.');
  });

  test('senhas diferentes', () async {
    fillValid();
    vm.setConfirmPassword('outra123');
    expect(await vm.submit(), isFalse);
    expect(vm.confirmPasswordError, 'As senhas não conferem.');
    expect(auth.isLoggedIn, isFalse);
  });

  test('CPF com dígito errado não envia', () async {
    fillValid();
    vm.setCpf('111.444.777-36');
    expect(await vm.submit(), isFalse);
    expect(vm.cpfError, 'CPF inválido.');
  });

  test('CPF de outra conta aparece no campo de CPF', () async {
    fillValid();
    vm.setCpf('529.982.247-25');
    expect(await vm.submit(), isFalse);
    expect(vm.cpfError, 'Já existe uma conta com este CPF.');
  });

  test('data de nascimento inválida ou no futuro', () async {
    fillValid();
    vm.setBirthDate('31/02/1995');
    expect(await vm.submit(), isFalse);
    expect(vm.birthDateError, 'Data inválida. Use DD/MM/AAAA.');
    vm.setBirthDate('01/01/2999');
    expect(vm.birthDateError, 'A data de nascimento não pode ser no futuro.');
  });

  test('sem aceitar os termos não envia', () async {
    fillValid();
    vm.setAcceptedTerms(false);
    expect(await vm.submit(), isFalse);
    expect(vm.termsError, isNotNull);
  });

  test('e-mail já cadastrado aparece no campo de e-mail', () async {
    fillValid(email: 'maria@saudeja.com');
    expect(await vm.submit(), isFalse);
    expect(vm.emailError, 'Já existe uma conta com este e-mail.');
    expect(vm.errorMessage, isNull);

    vm.setEmail('maria2@saudeja.com');
    expect(vm.emailError, isNull);
  });

  test('cadastro válido já deixa o usuário logado', () async {
    fillValid();
    expect(await vm.submit(), isTrue);
    expect(auth.currentUser?.name, 'João Silva');
    expect(auth.currentUser?.phone, '63988887777');
  });
}
