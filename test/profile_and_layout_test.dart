import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saude_ja/core/utils/birth_date.dart';
import 'package:saude_ja/core/utils/document_formatter.dart';
import 'package:saude_ja/data/models/user.dart';
import 'package:saude_ja/main.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import 'helpers/test_api.dart';

void main() {
  setUpAll(loadMockAssets);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester, {Size? size}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(SaudeJaApp(api: createTestApi()));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'E-mail'),
      'maria@saudeja.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha'),
      '123456',
    );
    await tap(tester, find.widgetWithText(FilledButton, 'Entrar'));
  }

  group('documentos', () {
    test('CPF e CNS inteiros e escondidos', () {
      expect(DocumentFormatter.cpf('52998224725'), '529.982.247-25');
      expect(DocumentFormatter.maskedCpf('52998224725'), '•••.982.247-••');
      expect(DocumentFormatter.cns('700123456789002'), '700 1234 5678 9002');
      expect(
        DocumentFormatter.maskedCns('700123456789002'),
        '••• •••• •••• 9002',
      );
      // Tamanho errado: não inventa pontuação.
      expect(DocumentFormatter.cpf('123'), '123');
    });
  });

  group('data de nascimento', () {
    test('lê, formata e calcula a idade', () {
      final d = BirthDate.parseBr('15/03/1990')!;
      expect(BirthDate.toIso(d), '1990-03-15');
      expect(BirthDate.toBr(BirthDate.parseIso('1990-03-15')!), '15/03/1990');
      expect(BirthDate.age(d, DateTime(2026, 3, 14)), 35);
      expect(BirthDate.age(d, DateTime(2026, 3, 15)), 36);
      expect(BirthDate.partialBr('150319'), '15/03/19');
    });

    test('rejeita datas impossíveis, futuras e antigas demais', () {
      final today = DateTime(2026, 11, 24);
      expect(BirthDate.parseBr('31/02/1990'), isNull);
      expect(BirthDate.check(null, today), isNotNull);
      expect(BirthDate.check(DateTime(2026, 11, 25), today), isNotNull);
      expect(BirthDate.check(DateTime(1850), today), isNotNull);
      expect(BirthDate.check(DateTime(2026, 11, 24), today), isNull);
    });
  });

  group('User', () {
    final base = {
      'id': 'u9',
      'name': 'João Pedro Lima',
      'email': 'joao@x.com',
      'phone': '63999990000',
      'createdAt': '2026-11-01T10:00:00-03:00',
    };

    test('sem os dados novos (conta recém-criada) continua funcionando', () {
      final u = User.fromJson(base);
      expect(u.cpf, isNull);
      expect(u.biologicalSex, isNull);
      expect(u.displayName, 'João Pedro Lima');
      expect(u.initials, 'JL');
    });

    test('nome social tem prioridade na saudação e no avatar', () {
      final u = User.fromJson({
        ...base,
        'socialName': 'Joana Lima',
        'biologicalSex': 'male',
        'bloodType': 'A-',
      });
      expect(u.firstName, 'Joana');
      expect(u.initials, 'JL');
      expect(u.biologicalSex, BiologicalSex.male);
      expect(User.fromJson(u.toJson()).bloodType, 'A-');
    });
  });

  testWidgets('Perfil mostra os dados pessoais e de saúde', (tester) async {
    await login(tester);
    await tap(tester, find.text('Perfil'));

    expect(find.text('Maria Souza'), findsWidgets);
    expect(find.text('Nome social'), findsOneWidget);
    expect(find.textContaining('15/03/1990'), findsOneWidget);
    // CPF começa escondido; o olho mostra o número inteiro.
    expect(find.text('•••.982.247-••'), findsOneWidget);
    await tap(tester, find.byTooltip('Mostrar CPF'));
    expect(find.text('529.982.247-25'), findsOneWidget);

    expect(find.text('••• •••• •••• 9002'), findsOneWidget);
    expect(find.text('SaúdeJá Essencial'), findsOneWidget);
    expect(find.text('Feminino'), findsOneWidget);
    expect(find.text('O+'), findsOneWidget);
  });

  testWidgets('menu do perfil: atalhos e sair', (tester) async {
    await login(tester);

    await tap(tester, find.byTooltip('Menu do perfil'));
    expect(find.text('Maria Souza'), findsOneWidget);
    expect(find.text('Minhas consultas'), findsWidgets);
    await tap(tester, find.text('Meu perfil'));
    expect(find.text('Dados pessoais'), findsOneWidget);

    await tap(tester, find.byTooltip('Menu do perfil'));
    await tap(tester, find.text('Minhas consultas').last);
    expect(
      find.text('Consultas confirmadas, da mais próxima para a mais distante.'),
      findsOneWidget,
    );

    await tap(tester, find.byTooltip('Menu do perfil'));
    await tap(tester, find.text('Sair'));
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('tela larga (web): menu lateral e especialidades em grade', (
    tester,
  ) async {
    await login(tester, size: const Size(1366, 900));

    expect(find.byType(AppSideNavigation), findsOneWidget);
    expect(find.byType(AppBottomNavigation), findsNothing);
    // As 6 especialidades aparecem juntas, sem rolar para o lado.
    expect(find.byType(SpecialtyCard), findsNWidgets(6));
    for (final card in tester.widgetList<SpecialtyCard>(
      find.byType(SpecialtyCard),
    )) {
      expect(tester.getRect(find.byWidget(card)).right, lessThan(1366));
    }

    // Troca de aba pelo menu lateral.
    await tap(
      tester,
      find.descendant(
        of: find.byType(AppSideNavigation),
        matching: find.text('Perfil'),
      ),
    );
    expect(find.text('Dados pessoais'), findsOneWidget);
  });

  testWidgets('celular: menu inferior', (tester) async {
    await login(tester, size: const Size(390, 844));
    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.byType(AppSideNavigation), findsNothing);
  });
}
