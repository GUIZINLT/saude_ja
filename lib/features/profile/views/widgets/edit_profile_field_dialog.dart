import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../../../core/utils/document_formatter.dart';
import '../../../../core/utils/documents.dart';
import '../../../../core/utils/phone_formatter.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../viewmodels/edit_profile_field_viewmodel.dart';

/// Janela para editar um campo do perfil (o lápis ao lado de nome social,
/// e-mail, telefone, plano de saúde, CNS e tipo sanguíneo).
class EditProfileFieldDialog extends StatefulWidget {
  const EditProfileFieldDialog({super.key});

  /// Abre a janela; ao salvar, mostra uma confirmação embaixo da tela.
  static Future<void> show(BuildContext context, ProfileField field) async {
    final auth = context.read<AuthRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => EditProfileFieldViewModel(auth, field),
        child: const EditProfileFieldDialog(),
      ),
    );
    if (saved == true) {
      final label = field.label[0].toUpperCase() + field.label.substring(1);
      messenger.showSnackBar(SnackBar(content: Text('$label atualizado.')));
    }
  }

  @override
  State<EditProfileFieldDialog> createState() => _EditProfileFieldDialogState();
}

class _EditProfileFieldDialogState extends State<EditProfileFieldDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<EditProfileFieldViewModel>().initialValue,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(EditProfileFieldViewModel vm) async {
    if (vm.isSaving) return;
    final ok = await vm.save();
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EditProfileFieldViewModel>();
    final (icon, hint, help, keyboard) = switch (vm.field) {
      ProfileField.socialName => (
        Icons.person_outline,
        'Nome social',
        'Como você prefere ser chamado(a). Ele aparece na saudação e no '
            'avatar. Deixe em branco para não usar.',
        TextInputType.name,
      ),
      ProfileField.email => (
        Icons.email_outlined,
        'E-mail',
        'Você passa a entrar no app com este e-mail.',
        TextInputType.emailAddress,
      ),
      ProfileField.phone => (
        Icons.phone_outlined,
        '(63) 99999-0000',
        'Com DDD. Usado para avisos sobre as suas consultas.',
        TextInputType.phone,
      ),
      ProfileField.healthPlan => (
        Icons.health_and_safety_outlined,
        'Nome do plano',
        'Como aparece na carteirinha. Deixe em branco se usa o SUS ou '
            'consulta particular.',
        TextInputType.text,
      ),
      ProfileField.cns => (
        Icons.credit_card_outlined,
        '000 0000 0000 0000',
        'Os 15 números do cartão do SUS. Deixe em branco para remover.',
        TextInputType.number,
      ),
      ProfileField.bloodType => (
        Icons.bloodtype_outlined,
        '',
        'Escolha o seu tipo sanguíneo. Ajuda a equipe em uma emergência.',
        TextInputType.text,
      ),
    };

    return Dialog(
      backgroundColor: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Editar ${vm.field.label}',
                  style: context.typography.title,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(help, style: context.typography.bodySmall),
              const SizedBox(height: AppSpacing.md),
              if (vm.field == ProfileField.bloodType)
                _BloodTypePicker(
                  value: vm.value,
                  error: vm.error,
                  onChanged: vm.isSaving ? null : vm.setValue,
                )
              else
                AppTextField(
                  hint: hint,
                  prefixIcon: icon,
                  controller: _controller,
                  keyboardType: keyboard,
                  inputFormatters: switch (vm.field) {
                    ProfileField.phone => [PhoneInputFormatter()],
                    ProfileField.cns => [CnsInputFormatter()],
                    _ => null,
                  },
                  errorText: vm.error,
                  textInputAction: TextInputAction.done,
                  enabled: !vm.isSaving,
                  onChanged: vm.setValue,
                  onSubmitted: (_) => _save(vm),
                ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Salvar',
                icon: Icons.check,
                isLoading: vm.isSaving,
                onPressed: () => _save(vm),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Cancelar',
                isSecondary: true,
                onPressed: vm.isSaving
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Os 8 tipos sanguíneos em botões, mais "Não sei" (remove).
class _BloodTypePicker extends StatelessWidget {
  final String value;
  final String? error;
  final ValueChanged<String>? onChanged;

  const _BloodTypePicker({
    required this.value,
    required this.error,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget chip(String type, String label) => ChoiceChip(
      label: Text(label),
      selected: value == type,
      showCheckmark: false,
      selectedColor: context.colors.primary,
      labelStyle: context.typography.label.copyWith(
        color: value == type
            ? context.colors.onPrimary
            : context.colors.textPrimary,
      ),
      onSelected: onChanged == null ? null : (_) => onChanged!(type),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final t in Documents.bloodTypes) chip(t, t),
            chip('', 'Não sei'),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              error!,
              style: context.typography.caption.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }
}
