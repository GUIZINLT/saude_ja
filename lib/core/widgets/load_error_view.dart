import 'package:flutter/material.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../data/services/api_exception.dart';

/// Tela de erro ao carregar dados, com mensagem certa para cada caso:
///
/// - sem conexão (internet caiu ou o servidor não responde);
/// - servidor fora do ar (erro 5xx);
/// - qualquer outro erro, com a mensagem da API.
class LoadErrorView extends StatelessWidget {
  /// Erro da API, se houver. Define o ícone, o título e o texto.
  final ApiException? error;

  /// Mensagem usada quando o erro não é de conexão nem de servidor.
  final String message;

  /// Botão "Tentar novamente" (sem ele, a tela não tem botão).
  final VoidCallback? onRetry;

  const LoadErrorView({
    super.key,
    required this.error,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final retryLabel = onRetry == null ? null : 'Tentar novamente';
    final e = error;

    if (e != null && e.isNetworkError) {
      return AppStatusView(
        icon: Icons.wifi_off_rounded,
        iconColor: colors.warning,
        title: 'Sem conexão',
        message:
            'Não conseguimos falar com o servidor. Confira sua internet e '
            'tente de novo.',
        actionLabel: retryLabel,
        onAction: onRetry,
      );
    }
    if (e != null && e.isServerError) {
      return AppStatusView(
        icon: Icons.cloud_off_outlined,
        iconColor: colors.error,
        title: 'Serviço fora do ar',
        message:
            'O servidor está indisponível no momento. Tente de novo em '
            'alguns minutos.',
        actionLabel: retryLabel,
        onAction: onRetry,
      );
    }
    return AppStatusView(
      icon: Icons.error_outline,
      iconColor: colors.error,
      title: 'Algo deu errado',
      message: message,
      actionLabel: retryLabel,
      onAction: onRetry,
    );
  }
}
