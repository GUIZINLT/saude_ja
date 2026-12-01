import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saude_ja/core/network/connectivity_service.dart';
import 'package:saude_ja/core/theme/theme_controller.dart';
import 'package:saude_ja/data/services/api_exception.dart';
import 'package:saude_ja/data/services/http_api_service.dart';
import 'package:saude_ja/data/services/mock_api_service.dart';
import 'package:saude_ja/features/profile/views/profile_view.dart';
import 'package:saude_ja/main.dart';

import 'helpers/test_api.dart';

void main() {
  setUpAll(loadMockAssets);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester) async {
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

  group('erros da API', () {
    test('503 sem JSON vira "servidor fora do ar"', () {
      final e = ApiException.fromResponse(503, '<html>Bad gateway</html>');
      expect(e.code, 'SERVER_UNAVAILABLE');
      expect(e.isServerError, isTrue);
      expect(e.isNetworkError, isFalse);
    });

    test('sem conexão é erro de rede', () {
      const e = ApiException.network();
      expect(e.isNetworkError, isTrue);
      expect(e.isServerError, isFalse);
    });

    test('HttpApiService: página de erro 502 vira servidor fora do ar', () {
      final api = HttpApiService(
        baseUrl: 'http://localhost:8080',
        client: MockClient(
          (_) async => http.Response('<h1>502 Bad Gateway</h1>', 502),
        ),
      );
      expect(
        api.getSpecialties(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            'SERVER_UNAVAILABLE',
          ),
        ),
      );
    });

    test('MockApiService simula as duas falhas', () async {
      final api = createTestApi()..failure = MockFailure.network;
      await expectLater(
        api.getSpecialties(),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'rede', true),
        ),
      );
      api.failure = MockFailure.server;
      await expectLater(
        api.getSpecialties(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 503)),
      );
      api.failure = MockFailure.none;
      expect(await api.getSpecialties(), hasLength(6));
    });
  });

  testWidgets('botão de tema alterna claro e escuro', (tester) async {
    final theme = ThemeController()..setMode(ThemeMode.light);
    await tester.pumpWidget(
      SaudeJaApp(api: createTestApi(), themeController: theme),
    );
    await tester.pumpAndSettle();

    await tap(tester, find.byTooltip('Usar tema escuro'));
    expect(theme.mode, ThemeMode.dark);
    expect(find.byTooltip('Usar tema claro'), findsOneWidget);

    await tap(tester, find.byTooltip('Usar tema claro'));
    expect(theme.mode, ThemeMode.light);
  });

  testWidgets('servidor fora do ar mostra a tela de erro e volta', (
    tester,
  ) async {
    final api = createTestApi();
    await tester.pumpWidget(SaudeJaApp(api: api));
    await login(tester);
    expect(find.text('Olá, Maria'), findsOneWidget);

    // Como o Perfil › Modo de demonstração faz.
    api.failure = MockFailure.server;
    await tap(tester, find.text('Consultas'));
    expect(find.text('Serviço fora do ar'), findsOneWidget);

    api.failure = MockFailure.none;
    await tap(tester, find.widgetWithText(FilledButton, 'Tentar novamente'));
    expect(find.text('Serviço fora do ar'), findsNothing);
    expect(find.text('Minhas consultas'), findsOneWidget);
  });

  testWidgets('sem conexão mostra "Sem conexão" ao carregar', (tester) async {
    final api = createTestApi();
    await tester.pumpWidget(SaudeJaApp(api: api));
    await login(tester);

    api.failure = MockFailure.network;
    await tap(tester, find.text('Histórico'));
    expect(find.text('Sem conexão'), findsOneWidget);
  });

  testWidgets('internet caiu: tela cobre o app e some quando volta', (
    tester,
  ) async {
    final api = createTestApi();
    final network = SimulatedConnectivityService();
    await tester.pumpWidget(SaudeJaApp(api: api, connectivity: network));
    await login(tester);
    expect(find.text('Você está sem internet'), findsNothing);

    network.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('Você está sem internet'), findsOneWidget);

    // A conexão volta sozinha: a tela some e o app continua onde estava.
    network.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text('Você está sem internet'), findsNothing);
    expect(find.text('Olá, Maria'), findsOneWidget);

    // Pelo botão do modo de demonstração.
    network.setOnline(false);
    api.failure = MockFailure.network;
    await tester.pumpAndSettle();
    await tap(tester, find.text('Encerrar simulação'));
    expect(find.text('Você está sem internet'), findsNothing);
    expect(api.failure, MockFailure.none);
  });

  testWidgets('modo de demonstração aparece no Perfil com o mock', (
    tester,
  ) async {
    final api = createTestApi();
    final network = SimulatedConnectivityService();
    await tester.pumpWidget(SaudeJaApp(api: api, connectivity: network));
    await login(tester);
    await tap(tester, find.text('Perfil'));

    final offline = find.widgetWithText(SwitchListTile, 'Simular sem internet');
    // Rola até o fim (o "Sair"), para o switch não ficar atrás da barra de abas.
    await tester.scrollUntilVisible(
      find.widgetWithText(OutlinedButton, 'Sair'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProfileView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tap(tester, offline);
    expect(find.text('Você está sem internet'), findsOneWidget);
    expect(api.failure, MockFailure.network);

    await tap(tester, find.text('Encerrar simulação'));
    expect(network.isOnline, isTrue);
  });
}
