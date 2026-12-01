import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saude_ja/data/services/mock/mock_backend.dart';
import 'package:saude_ja/features/profile/views/profile_view.dart';
import 'package:saude_ja/main.dart';

import 'helpers/test_api.dart';

void main() {
  setUpAll(loadMockAssets);

  Future<String> login(
    MockBackend backend, [
    String email = 'maria@saudeja.com',
  ]) async {
    final r = await backend.handle(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': '123456'},
    );
    return 'Bearer ${(r.body! as Map)['token']}';
  }

  Future<MockResponse> patchMe(
    MockBackend backend,
    String auth,
    Map<String, dynamic> body,
  ) => backend.handle('PATCH', '/users/me', body: body, authorization: auth);

  group('banco de dados local do mock', () {
    test('cadastro e consulta continuam lá depois de reabrir', () async {
      final store = MemoryMockStore();
      final first = createTestBackend(store: store);
      final created = await first.handle(
        'POST',
        '/auth/register',
        body: {
          'name': 'João Silva',
          'email': 'joao@email.com',
          'phone': '63988887777',
          'password': 'segredo1',
          'acceptedTerms': true,
          'cpf': '111.444.777-35',
          'biologicalSex': 'male',
          'birthDate': '1995-06-20',
        },
      );
      expect(created.statusCode, 201);
      final token = 'Bearer ${(created.body! as Map)['token']}';
      final booked = await first.handle(
        'POST',
        '/appointments',
        body: {'doctorId': 'd1', 'date': '2026-11-25', 'time': '10:00'},
        authorization: token,
      );
      expect(booked.statusCode, 201);

      // "Fecha o navegador": backend novo, mesmo banco.
      final second = createTestBackend(store: store);
      final relogin = await second.handle(
        'POST',
        '/auth/login',
        body: {'email': 'joao@email.com', 'password': 'segredo1'},
      );
      expect(relogin.statusCode, 200);
      // O token antigo também continua valendo (sessão salva).
      final list = await second.handle(
        'GET',
        '/appointments',
        authorization: token,
      );
      expect(list.statusCode, 200);
      expect(list.body! as List, hasLength(1));
    });

    test('leituras não gravam; restaurar volta aos dados de exemplo', () async {
      final store = MemoryMockStore();
      final backend = createTestBackend(store: store);
      await backend.handle('GET', '/specialties');
      expect(store.writes, 0);

      final auth = await login(backend);
      await patchMe(backend, auth, {'socialName': 'Mari'});
      expect(store.data, contains('Mari'));

      await backend.resetData();
      expect(store.data, isNull);
      final me = await backend.handle('GET', '/users/me', authorization: auth);
      expect((me.body! as Map)['socialName'], isNull);
    });

    test('banco corrompido é ignorado', () async {
      final store = MemoryMockStore()..data = '{isso não é json';
      final backend = createTestBackend(store: store);
      final r = await backend.handle(
        'POST',
        '/auth/login',
        body: {'email': 'maria@saudeja.com', 'password': '123456'},
      );
      expect(r.statusCode, 200);
    });
  });

  group('PATCH /users/me', () {
    test('altera só o que veio no corpo', () async {
      final backend = createTestBackend();
      final auth = await login(backend);
      final r = await patchMe(backend, auth, {
        'socialName': '  Mari Souza ',
        'phone': '(63) 98888-1111',
      });
      expect(r.statusCode, 200);
      final user = r.body! as Map;
      expect(user['socialName'], 'Mari Souza');
      expect(user['phone'], '63988881111');
      expect(user['email'], 'maria@saudeja.com');
      expect(user['cpf'], '52998224725');

      // Vazio remove o nome social.
      final cleared = await patchMe(backend, auth, {'socialName': ''});
      expect((cleared.body! as Map)['socialName'], isNull);
    });

    test('valida os campos', () async {
      final backend = createTestBackend();
      final auth = await login(backend);
      final r = await patchMe(backend, auth, {
        'email': 'sem-arroba',
        'phone': '123',
        'socialName': 'M',
      });
      expect(r.statusCode, 422);
      final fields = ((r.body! as Map)['error'] as Map)['fields'] as Map;
      expect(fields.keys, containsAll(['email', 'phone', 'socialName']));
    });

    test('e-mail de outra conta: 409; o próprio e-mail: ok', () async {
      final backend = createTestBackend();
      await backend.handle(
        'POST',
        '/auth/register',
        body: {
          'name': 'João Silva',
          'email': 'joao@email.com',
          'phone': '63988887777',
          'password': 'segredo1',
          'acceptedTerms': true,
          'cpf': '111.444.777-35',
          'biologicalSex': 'male',
          'birthDate': '1995-06-20',
        },
      );
      final auth = await login(backend);
      final conflict = await patchMe(backend, auth, {
        'email': 'JOAO@email.com',
      });
      expect(conflict.statusCode, 409);
      final same = await patchMe(backend, auth, {'email': 'maria@saudeja.com'});
      expect(same.statusCode, 200);

      // Com o e-mail novo, entra com ele.
      await patchMe(backend, auth, {'email': 'maria.souza@saudeja.com'});
      final r = await backend.handle(
        'POST',
        '/auth/login',
        body: {'email': 'maria.souza@saudeja.com', 'password': '123456'},
      );
      expect(r.statusCode, 200);
    });

    test('plano, CNS e tipo sanguíneo: altera, valida e remove', () async {
      final backend = createTestBackend();
      final auth = await login(backend);
      final r = await patchMe(backend, auth, {
        'healthPlan': 'Plano Vida',
        'cns': '898 0011 6006 9818',
        'bloodType': 'ab-',
      });
      expect(r.statusCode, 200, reason: '${r.body}');
      final user = r.body! as Map;
      expect(user['healthPlan'], 'Plano Vida');
      expect(user['cns'], '898001160069818');
      expect(user['bloodType'], 'AB-');

      final bad = await patchMe(backend, auth, {
        'cns': '700123456789000',
        'bloodType': 'C+',
      });
      expect(bad.statusCode, 422);
      final fields = ((bad.body! as Map)['error'] as Map)['fields'] as Map;
      expect(fields.keys, containsAll(['cns', 'bloodType']));

      final cleared = await patchMe(backend, auth, {
        'healthPlan': '',
        'cns': '',
        'bloodType': '',
      });
      final c = cleared.body! as Map;
      expect([c['healthPlan'], c['cns'], c['bloodType']], [null, null, null]);
    });

    test('sem login: 401', () async {
      final r = await createTestBackend().handle(
        'PATCH',
        '/users/me',
        body: {'socialName': 'X'},
      );
      expect(r.statusCode, 401);
    });
  });

  group('editar no Perfil', () {
    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openProfile(WidgetTester tester) async {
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
      await tap(tester, find.text('Perfil'));
    }

    testWidgets('nome social pelo lápis muda a saudação', (tester) async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Editar Nome social'));
      expect(find.text('Editar nome social'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        'Mari Souza',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));

      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Nome social atualizado.'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ProfileView),
          matching: find.text('Mari Souza'),
        ),
        findsWidgets,
      );
      await tap(tester, find.text('Home'));
      expect(find.text('Olá, Mari'), findsOneWidget);
    });

    testWidgets('e-mail inválido mostra o erro e não fecha', (tester) async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Editar E-mail'));
      final field = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, 'maria-sem-arroba');
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      expect(find.text('E-mail inválido.'), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);

      await tap(tester, find.widgetWithText(OutlinedButton, 'Cancelar'));
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('maria@saudeja.com'), findsWidgets);
    });

    testWidgets('tipo sanguíneo pelos botões', (tester) async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Editar Tipo sanguíneo'));
      await tap(tester, find.widgetWithText(ChoiceChip, 'AB-'));
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      expect(find.text('Tipo sanguíneo atualizado.'), findsOneWidget);
      expect(find.text('AB-'), findsOneWidget);
    });

    testWidgets('plano e CNS com máscara e validação', (tester) async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Editar Plano de saúde'));
      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        'Plano Vida',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      expect(find.text('Plano Vida'), findsOneWidget);

      await tap(tester, find.byTooltip('Editar CNS (cartão do SUS)'));
      final cns = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(cns, '700123456789000');
      expect(find.text('700 1234 5678 9000'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      expect(
        find.text('CNS inválido. Confira os 15 números do cartão do SUS.'),
        findsOneWidget,
      );
      await tester.enterText(cns, '898001160069818');
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      // O aviso de salvo fica na fila atrás do anterior; basta a janela
      // ter fechado.
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('••• •••• •••• 9818'), findsOneWidget);
    });

    testWidgets('telefone com máscara', (tester) async {
      await openProfile(tester);
      await tap(tester, find.byTooltip('Editar Telefone'));
      final field = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, '63988881111');
      await tap(tester, find.widgetWithText(FilledButton, 'Salvar'));
      expect(find.text('(63) 98888-1111'), findsOneWidget);
    });
  });
}
