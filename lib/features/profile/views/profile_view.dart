import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../../core/layout/responsive.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/birth_date.dart';
import '../../../core/utils/document_formatter.dart';
import '../../../core/utils/phone_formatter.dart';
import '../../../core/widgets/profile_menu_button.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/auth_repository.dart';
import '../viewmodels/edit_profile_field_viewmodel.dart';
import 'widgets/demo_mode_section.dart';
import 'widgets/edit_profile_field_dialog.dart';

/// Perfil: dados pessoais e de saúde do paciente, tema, modo de
/// demonstração e Sair. Em tela larga, os cards ficam lado a lado.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser;
    final wide = Responsive.isWide(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? 960 : Responsive.narrowContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text('Perfil', style: context.typography.heading),
              const SizedBox(height: AppSpacing.lg),
              _ProfileHeader(user: user),
              const SizedBox(height: AppSpacing.lg),
              AdaptiveGrid(
                columns: wide ? 2 : 1,
                spacing: AppSpacing.lg,
                equalHeight: false,
                children: [
                  _PersonalData(user: user),
                  _HealthData(user: user),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AdaptiveGrid(
                columns: wide ? 2 : 1,
                spacing: AppSpacing.lg,
                equalHeight: false,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aparência', style: context.typography.title),
                      const SizedBox(height: AppSpacing.sm),
                      const _ThemeSelector(),
                    ],
                  ),
                  const DemoModeSection(),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Align(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: AppButton(
                    label: 'Sair',
                    isSecondary: true,
                    icon: Icons.logout,
                    onPressed: () => ProfileMenuButton.logout(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar com as iniciais, nome (o social, se houver) e e-mail.
class _ProfileHeader extends StatelessWidget {
  final User? user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.primary,
            shape: BoxShape.circle,
          ),
          child: ExcludeSemantics(
            child: Text(
              user?.initials ?? '?',
              style: context.typography.title.copyWith(
                color: context.colors.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.displayName ?? '-',
                style: context.typography.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(user?.email ?? '', style: context.typography.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonalData extends StatelessWidget {
  final User? user;

  const _PersonalData({required this.user});

  @override
  Widget build(BuildContext context) {
    final cpf = user?.cpf;
    return _InfoSection(
      title: 'Dados pessoais',
      rows: [
        _InfoRow(
          icon: Icons.badge_outlined,
          label: 'Nome completo',
          value: user?.name,
        ),
        _InfoRow(
          icon: Icons.person_outline,
          label: 'Nome social',
          value: user?.socialName,
          editField: ProfileField.socialName,
        ),
        _InfoRow(
          icon: Icons.cake_outlined,
          label: 'Data de nascimento',
          value: user?.birthDate == null
              ? null
              : '${BirthDate.toBr(user!.birthDate!)} '
                    '(${BirthDate.age(user!.birthDate!, DateTime.now())} anos)',
        ),
        _InfoRow(
          icon: Icons.fingerprint,
          label: 'CPF',
          value: cpf == null ? null : DocumentFormatter.cpf(cpf),
          maskedValue: cpf == null ? null : DocumentFormatter.maskedCpf(cpf),
        ),
        _InfoRow(
          icon: Icons.email_outlined,
          label: 'E-mail',
          value: user?.email,
          editField: ProfileField.email,
        ),
        _InfoRow(
          icon: Icons.phone_outlined,
          label: 'Telefone',
          value: user == null ? null : PhoneFormatter.format(user!.phone),
          editField: ProfileField.phone,
        ),
      ],
    );
  }
}

class _HealthData extends StatelessWidget {
  final User? user;

  const _HealthData({required this.user});

  @override
  Widget build(BuildContext context) {
    final cns = user?.cns;
    return _InfoSection(
      title: 'Saúde',
      rows: [
        _InfoRow(
          icon: Icons.credit_card_outlined,
          label: 'CNS (cartão do SUS)',
          value: cns == null ? null : DocumentFormatter.cns(cns),
          maskedValue: cns == null ? null : DocumentFormatter.maskedCns(cns),
          editField: ProfileField.cns,
        ),
        _InfoRow(
          icon: Icons.health_and_safety_outlined,
          label: 'Plano de saúde',
          value: user?.healthPlan,
          emptyText: 'Sem plano (SUS ou particular)',
          editField: ProfileField.healthPlan,
        ),
        _InfoRow(
          icon: Icons.wc_outlined,
          label: 'Sexo biológico',
          value: user?.biologicalSex?.label,
        ),
        _InfoRow(
          icon: Icons.bloodtype_outlined,
          label: 'Tipo sanguíneo',
          value: user?.bloodType,
          editField: ProfileField.bloodType,
        ),
      ],
    );
  }
}

/// Título e um card com as linhas separadas por divisórias.
class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const _InfoSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.typography.title),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const Divider(height: AppSpacing.lg),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Escolha do tema: Sistema, Claro ou Escuro.
class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.brightness_auto_outlined),
            label: Text('Sistema'),
          ),
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_outlined),
            label: Text('Claro'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_outlined),
            label: Text('Escuro'),
          ),
        ],
        selected: {theme.mode},
        onSelectionChanged: (selection) => theme.setMode(selection.first),
      ),
    );
  }
}

/// Uma informação: ícone, rótulo pequeno e valor. Sem valor, mostra
/// "Não informado". Com [maskedValue] (CPF, CNS), começa escondido e o
/// botão de olho mostra o número inteiro. Com [editField], ganha um lápis
/// que abre a edição.
class _InfoRow extends StatefulWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String? maskedValue;
  final String emptyText;
  final ProfileField? editField;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.maskedValue,
    this.emptyText = 'Não informado',
    this.editField,
  });

  @override
  State<_InfoRow> createState() => _InfoRowState();
}

class _InfoRowState extends State<_InfoRow> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final value = widget.value?.trim() ?? '';
    final empty = value.isEmpty;
    final canHide = !empty && widget.maskedValue != null;
    final hidden = canHide && !_revealed;
    final shown = empty
        ? widget.emptyText
        : (hidden ? widget.maskedValue! : value);

    return Row(
      children: [
        Icon(widget.icon, color: context.colors.primary, size: 22),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Semantics(
            label: hidden
                ? '${widget.label}: escondido'
                : '${widget.label}: $shown',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.label, style: context.typography.caption),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  shown,
                  style: empty
                      ? context.typography.body.copyWith(
                          color: context.colors.textSecondary,
                          fontStyle: FontStyle.italic,
                        )
                      : context.typography.body,
                ),
              ],
            ),
          ),
        ),
        if (canHide)
          IconButton(
            tooltip: _revealed
                ? 'Esconder ${widget.label}'
                : 'Mostrar ${widget.label}',
            icon: Icon(
              _revealed
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: context.colors.textSecondary,
            ),
            onPressed: () => setState(() => _revealed = !_revealed),
          ),
        if (widget.editField != null)
          IconButton(
            tooltip: 'Editar ${widget.label}',
            icon: Icon(Icons.edit_outlined, color: context.colors.primary),
            onPressed: () =>
                EditProfileFieldDialog.show(context, widget.editField!),
          ),
      ],
    );
  }
}
