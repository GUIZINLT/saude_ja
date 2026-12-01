// Interação com mouse e toque (AppPressable) e o menu lateral.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  Color borderOf(WidgetTester tester) {
    // O AnimatedContainer do card é o que tem borda.
    final border = tester
        .widgetList<AnimatedContainer>(
          find.descendant(
            of: find.byType(SpecialtyCard),
            matching: find.byType(AnimatedContainer),
          ),
        )
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.border)
        .whereType<Border>()
        .single;
    return border.top.color;
  }

  testWidgets('mouse por cima: borda verde, sobe e cursor de clique', (
    tester,
  ) async {
    await pump(
      tester,
      SpecialtyCard(
        title: 'Cardiologia',
        icon: Icons.favorite_border,
        onTap: () {},
      ),
    );
    const colors = AppColors.light;
    expect(borderOf(tester), colors.border);
    final before = tester.getRect(find.text('Cardiologia'));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(SpecialtyCard)));
    await tester.pumpAndSettle();

    expect(borderOf(tester), colors.primary);
    expect(tester.getRect(find.text('Cardiologia')).top, lessThan(before.top));
    expect(
      tester
          .widget<MouseRegion>(
            find
                .descendant(
                  of: find.byType(AppPressable),
                  matching: find.byType(MouseRegion),
                )
                .first,
          )
          .cursor,
      SystemMouseCursors.click,
    );

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(borderOf(tester), colors.border);
  });

  testWidgets('sem onTap, o mouse não muda nada', (tester) async {
    await pump(
      tester,
      const SpecialtyCard(title: 'Cardiologia', icon: Icons.favorite_border),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(SpecialtyCard)));
    await tester.pumpAndSettle();
    expect(borderOf(tester), AppColors.light.border);
  });

  testWidgets('pressionar encolhe e soltar volta', (tester) async {
    var taps = 0;
    await pump(tester, AppButton(label: 'Agendar', onPressed: () => taps++));
    double scale() => tester
        .widget<AnimatedScale>(
          find.descendant(
            of: find.byType(AppPressable),
            matching: find.byType(AnimatedScale),
          ),
        )
        .scale;

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Agendar')),
    );
    await tester.pump();
    expect(scale(), lessThan(1));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  testWidgets('menu lateral troca de item', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Row(
              children: [
                AppSideNavigation(
                  currentIndex: index,
                  onTap: (i) => setState(() => index = i),
                  items: const [
                    AppNavItem(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home,
                    ),
                    AppNavItem(
                      label: 'Perfil',
                      icon: Icons.person_outline,
                      selectedIcon: Icons.person,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('SaúdeJá'), findsOneWidget);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(index, 1);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('logo: quadrado verde da marca, nos dois temas', (tester) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: Center(child: AppLogo(size: 80))),
        ),
      );
      final box = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppLogo),
          matching: find.byType(Container),
        ),
      );
      expect((box.decoration! as BoxDecoration).color, AppColors.light.primary);
      expect(find.bySemanticsLabel('Logo do SaúdeJá'), findsOneWidget);
    }
  });
}
