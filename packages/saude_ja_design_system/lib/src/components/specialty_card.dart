import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_pressable.dart';

class SpecialtyCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  /// Largura do card. Em grade, use `double.infinity` para ocupar a coluna.
  final double width;

  const SpecialtyCard({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
    this.width = 112,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return AppPressable.builder(
      enabled: onTap != null,
      borderRadius: radius,
      // Com o mouse por cima: borda verde e o círculo do ícone preenchido.
      builder: (context, hovered) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: width,
            // Pouco espaço nas laterais para nomes longos ("Dermatologia",
            // "Oftalmologia") caberem sem quebrar no meio da palavra.
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: radius,
              border: Border.all(
                color: hovered ? context.colors.primary : context.colors.border,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: hovered
                        ? context.colors.primary
                        : context.colors.secondary.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: hovered
                        ? context.colors.onPrimary
                        : context.colors.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.typography.label,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
