import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme_controller.dart';

/// Botão de acesso rápido ao tema, para o canto superior das telas: um
/// toque alterna entre claro e escuro. (A opção "seguir o sistema" fica
/// no Perfil.)
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return IconButton(
      tooltip: isDark ? 'Usar tema claro' : 'Usar tema escuro',
      onPressed: () {
        HapticFeedback.selectionClick();
        context.read<ThemeController>().setMode(
          isDark ? ThemeMode.light : ThemeMode.dark,
        );
      },
      // O ícone gira ao trocar entre sol e lua.
      icon: AnimatedSwitcher(
        duration: Duration(milliseconds: reduceMotion ? 0 : 300),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween<double>(begin: -0.25, end: 0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Transform.rotate(
          key: ValueKey(isDark),
          angle: isDark ? 0 : -math.pi / 12,
          child: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ),
    );
  }
}
