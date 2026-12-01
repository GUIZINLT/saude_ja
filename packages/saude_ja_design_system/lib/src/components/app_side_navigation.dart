import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_bottom_navigation.dart';
import 'app_logo.dart';

/// Menu lateral para telas largas (web e tablet): o mesmo conteúdo do
/// [AppBottomNavigation], com a marca no topo.
class AppSideNavigation extends StatelessWidget {
  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Mostra os nomes ao lado dos ícones (telas bem largas).
  final bool extended;

  const AppSideNavigation({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.extended = true,
  });

  @override
  Widget build(BuildContext context) {
    // O NavigationRail não herda a fonte do tema nos rótulos: parte do
    // estilo padrão do tema e aplica o token por cima.
    final base = Theme.of(
      context,
    ).textTheme.labelLarge!.merge(context.typography.label);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(right: BorderSide(color: context.colors.border)),
      ),
      child: NavigationRail(
        extended: extended,
        minExtendedWidth: 232,
        backgroundColor: Colors.transparent,
        indicatorColor: context.colors.secondary.withValues(alpha: 0.2),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        selectedIconTheme: IconThemeData(color: context.colors.primary),
        unselectedIconTheme: IconThemeData(color: context.colors.textSecondary),
        selectedLabelTextStyle: base.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: base.copyWith(
          color: context.colors.textSecondary,
        ),
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.lg,
          ),
          child: _Brand(extended: extended),
        ),
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: Text(item.label),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  final bool extended;

  const _Brand({required this.extended});

  @override
  Widget build(BuildContext context) {
    const logo = AppLogo();
    if (!extended) return logo;
    return Semantics(
      header: true,
      label: 'SaúdeJá',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          logo,
          const SizedBox(width: AppSpacing.ms),
          Text(
            'SaúdeJá',
            style: context.typography.title.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
