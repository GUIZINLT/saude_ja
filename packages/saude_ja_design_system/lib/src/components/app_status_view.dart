import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_button.dart';

/// Tela de estado: erro, sem conexão, lista vazia... Ícone num círculo,
/// título, explicação e um botão de ação opcional.
///
/// Ocupa o espaço disponível e centraliza o conteúdo; com pouco espaço
/// (ex.: fonte grande), rola.
class AppStatusView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  /// Cor do ícone (padrão: verde principal).
  final Color? iconColor;

  final String? actionLabel;
  final VoidCallback? onAction;

  /// Ícone do botão (padrão: recarregar).
  final IconData actionIcon;

  /// Mostra o carregando no botão (ex.: enquanto tenta de novo).
  final bool isLoading;

  const AppStatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.refresh,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? context.colors.primary;
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: color),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.typography.title,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.typography.subtitle,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: AppButton(
                label: actionLabel!,
                icon: actionIcon,
                isLoading: isLoading,
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 0,
          ),
          child: Center(child: content),
        ),
      ),
    );
  }
}
