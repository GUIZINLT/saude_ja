import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../../core/layout/responsive.dart';
import '../../../core/theme/theme_mode_button.dart';
import '../../../core/widgets/profile_menu_button.dart';
import '../../appointments/viewmodels/appointment_list_viewmodel.dart';
import '../../appointments/views/appointments_view.dart';
import '../../history/views/history_view.dart';
import '../../profile/views/profile_view.dart';
import '../viewmodels/home_viewmodel.dart';
import 'home_view.dart';

/// Tela principal depois do login: as 4 abas.
///
/// No celular, o menu fica embaixo; em tela larga (web), vira um menu
/// lateral e o conteúdo usa a largura toda. Tema e menu do perfil ficam
/// sempre no canto superior direito.
///
/// Usa IndexedStack para cada aba manter o estado (busca, rolagem) ao
/// trocar de aba.
class MainView extends StatefulWidget {
  const MainView({super.key});

  static const items = [
    AppNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    AppNavItem(
      label: 'Consultas',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
    ),
    AppNavItem(
      label: 'Histórico',
      icon: Icons.history,
      selectedIcon: Icons.history,
    ),
    AppNavItem(
      label: 'Perfil',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _index = 0;

  /// Troca de aba e atualiza os dados dela, para refletir o que mudou
  /// nas outras (agendou na Home, cancelou em Consultas...).
  void _select(int index) {
    if (index != _index) {
      switch (index) {
        case 0:
          context.read<HomeViewModel>().load();
        case 1:
          context.read<UpcomingAppointmentsViewModel>().load();
        case 2:
          context.read<AppointmentHistoryViewModel>().load();
      }
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = IndexedStack(
      index: _index,
      children: [
        HomeView(onOpenAppointments: () => _select(1)),
        AppointmentsView(onSchedule: () => _select(0)),
        const HistoryView(),
        const ProfileView(),
      ],
    );
    final actions = _TopActions(
      onOpenProfile: () => _select(3),
      onOpenAppointments: () => _select(1),
      onSchedule: () => _select(0),
    );

    if (Responsive.isWide(context)) {
      final width = MediaQuery.sizeOf(context).width;
      return Scaffold(
        body: Row(
          children: [
            AppSideNavigation(
              items: MainView.items,
              currentIndex: _index,
              onTap: _select,
              // Abaixo de 1200 px, só os ícones (sobra mais espaço).
              extended: width >= 1200,
            ),
            Expanded(
              child: SafeArea(
                left: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: actions,
                      ),
                    ),
                    Expanded(child: tabs),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          tabs,
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                // Fundo próprio: o conteúdo rola por baixo sem misturar
                // com os botões.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(AppRadius.xl * 2),
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: actions,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        items: MainView.items,
        currentIndex: _index,
        onTap: _select,
      ),
    );
  }
}

/// Botão de tema e menu do perfil, lado a lado.
class _TopActions extends StatelessWidget {
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAppointments;
  final VoidCallback onSchedule;

  const _TopActions({
    required this.onOpenProfile,
    required this.onOpenAppointments,
    required this.onSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ThemeModeButton(),
        const SizedBox(width: AppSpacing.xs),
        ProfileMenuButton(
          onOpenProfile: onOpenProfile,
          onOpenAppointments: onOpenAppointments,
          onSchedule: onSchedule,
        ),
      ],
    );
  }
}
