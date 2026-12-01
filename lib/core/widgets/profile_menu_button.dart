import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../data/repositories/auth_repository.dart';
import '../routes/app_routes.dart';

enum _ProfileAction { profile, appointments, schedule, logout }

/// Avatar com as iniciais no canto superior, ao lado do botão de tema.
/// Abre um menu com o nome e o e-mail do paciente e os atalhos: Meu perfil,
/// Minhas consultas, Agendar consulta e Sair.
class ProfileMenuButton extends StatelessWidget {
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAppointments;

  /// Volta para a Home, onde se escolhe especialidade e médico.
  final VoidCallback onSchedule;

  const ProfileMenuButton({
    super.key,
    required this.onOpenProfile,
    required this.onOpenAppointments,
    required this.onSchedule,
  });

  /// Sai da conta e volta para o Login (também usado no Perfil).
  static void logout(BuildContext context) {
    context.read<AuthRepository>().logout();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  void _onSelected(BuildContext context, _ProfileAction action) {
    HapticFeedback.selectionClick();
    switch (action) {
      case _ProfileAction.profile:
        onOpenProfile();
      case _ProfileAction.appointments:
        onOpenAppointments();
      case _ProfileAction.schedule:
        onSchedule();
      case _ProfileAction.logout:
        logout(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser;
    final colors = context.colors;

    PopupMenuItem<_ProfileAction> item(
      _ProfileAction value,
      IconData icon,
      String label, {
      Color? color,
    }) => PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? colors.primary),
          const SizedBox(width: AppSpacing.ms),
          Text(
            label,
            style: context.typography.body.copyWith(
              color: color ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );

    return PopupMenuButton<_ProfileAction>(
      tooltip: 'Menu do perfil',
      position: PopupMenuPosition.under,
      offset: const Offset(0, AppSpacing.xs),
      color: colors.surface,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.border),
      ),
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 320),
      onSelected: (action) => _onSelected(context, action),
      itemBuilder: (context) => [
        // Cabeçalho: quem está logado (não é clicável).
        PopupMenuItem(
          enabled: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                _Avatar(initials: user?.initials ?? '?', size: 44),
                const SizedBox(width: AppSpacing.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? '-',
                        style: context.typography.bodyStrong,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.email ?? '',
                        style: context.typography.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (user?.healthPlan != null)
                        Text(
                          user!.healthPlan!,
                          style: context.typography.caption.copyWith(
                            color: colors.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const PopupMenuDivider(),
        item(_ProfileAction.profile, Icons.person_outline, 'Meu perfil'),
        item(
          _ProfileAction.appointments,
          Icons.calendar_month_outlined,
          'Minhas consultas',
        ),
        item(
          _ProfileAction.schedule,
          Icons.add_circle_outline,
          'Agendar consulta',
        ),
        const PopupMenuDivider(),
        item(_ProfileAction.logout, Icons.logout, 'Sair', color: colors.error),
      ],
      // 36 + 6 de cada lado = 48, a área de toque mínima.
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: _Avatar(initials: user?.initials ?? '?', size: 36),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initials;
  final double size;

  const _Avatar({required this.initials, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: context.typography.label.copyWith(
          color: context.colors.onPrimary,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
