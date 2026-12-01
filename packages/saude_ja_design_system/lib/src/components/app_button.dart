import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// Botão principal (preenchido) ou secundário (contorno).
///
/// Ao tocar: encolhe um pouco, vibra de leve no celular e, com
/// [isLoading], troca o texto pelo indicador de carregamento com uma
/// transição suave.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSecondary;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSecondary = false,
    this.icon,
  });

  bool get _enabled => onPressed != null && !isLoading;

  void _handlePressed() {
    HapticFeedback.selectionClick();
    onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spinnerColor = isSecondary ? colors.primary : colors.onPrimary;

    final Widget content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: isLoading
          ? SizedBox(
              key: const ValueKey('carregando'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: spinnerColor,
              ),
            )
          : Row(
              key: const ValueKey('texto'),
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                ],
                // Flexible: com fonte grande, o texto quebra em vez de
                // passar da borda do botão.
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final onTap = _enabled ? _handlePressed : null;

    // Altura mínima de 52; cresce se o texto quebrar em duas linhas.
    return AppPressable(
      // O botão já ganha sombra com o mouse; não precisa subir.
      hoverLift: 0,
      enabled: _enabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: double.infinity,
          minHeight: 52,
        ),
        child: isSecondary
            ? OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary),
                  shape: shape,
                ),
                child: content,
              )
            : FilledButton(
                onPressed: onTap,
                style:
                    FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: shape,
                      // Sombra leve ao passar o mouse (web e desktop).
                      elevation: 0,
                    ).copyWith(
                      elevation: WidgetStateProperty.resolveWith(
                        (states) =>
                            states.contains(WidgetState.hovered) ? 3 : 0,
                      ),
                    ),
                child: content,
              ),
      ),
    );
  }
}
