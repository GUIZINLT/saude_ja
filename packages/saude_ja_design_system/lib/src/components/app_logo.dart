import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Marca do SaúdeJá: escudo com cruz, branco, num quadrado verde de cantos
/// arredondados. É o mesmo desenho do ícone do app, do favicon do site e
/// da imagem do README no GitHub (`assets/brand/icon.png`).
class AppLogo extends StatelessWidget {
  /// Lado do quadrado.
  final double size;

  const AppLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    // Sempre o verde da marca, mesmo no tema escuro, para ficar igual ao
    // ícone.
    const colors = AppColors.light;
    return Semantics(
      label: 'Logo do SaúdeJá',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(size * 0.24),
        ),
        child: Icon(
          Icons.health_and_safety_outlined,
          color: colors.onPrimary,
          size: size * 0.62,
        ),
      ),
    );
  }
}
