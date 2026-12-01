import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/theme_mode_button.dart';
import '../../../core/utils/document_formatter.dart';
import '../../../core/utils/phone_formatter.dart';
import '../../../data/models/user.dart';
import '../viewmodels/register_viewmodel.dart';
import 'widgets/form_error_banner.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final ok = await context.read<RegisterViewModel>().submit();
    if (ok && context.mounted) {
      // A conta já entra logada: vai para a Home e limpa a pilha.
      unawaited(
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    final passwordToggle = IconButton(
      tooltip: vm.obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
      icon: Icon(
        vm.obscurePassword
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
      ),
      onPressed: vm.togglePasswordVisibility,
    );

    return Scaffold(
      appBar: AppBar(
        actions: const [
          ThemeModeButton(),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Criar conta', style: context.typography.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Preencha seus dados para agendar consultas.',
                      style: context.typography.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Nome completo',
                      hint: 'Como está no documento',
                      prefixIcon: Icons.person_outline,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      errorText: vm.nameError,
                      onChanged: vm.setName,
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'CPF',
                      hint: '000.000.000-00',
                      prefixIcon: Icons.fingerprint,
                      keyboardType: TextInputType.number,
                      inputFormatters: [CpfInputFormatter()],
                      textInputAction: TextInputAction.next,
                      errorText: vm.cpfError,
                      onChanged: vm.setCpf,
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Data de nascimento',
                      hint: 'DD/MM/AAAA',
                      prefixIcon: Icons.cake_outlined,
                      keyboardType: TextInputType.datetime,
                      inputFormatters: [DateInputFormatter()],
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.birthday],
                      errorText: vm.birthDateError,
                      onChanged: vm.setBirthDate,
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SexSelector(
                      value: vm.biologicalSex,
                      errorText: vm.biologicalSexError,
                      onChanged: vm.isLoading ? null : vm.setBiologicalSex,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'E-mail',
                      hint: 'seuemail@exemplo.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      errorText: vm.emailError,
                      onChanged: vm.setEmail,
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Telefone',
                      hint: '(63) 99999-0000',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [PhoneInputFormatter()],
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      errorText: vm.phoneError,
                      onChanged: vm.setPhone,
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Senha',
                      hint: 'Mínimo de 6 caracteres',
                      prefixIcon: Icons.lock_outline,
                      obscureText: vm.obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      errorText: vm.passwordError,
                      onChanged: vm.setPassword,
                      enabled: !vm.isLoading,
                      suffixIcon: passwordToggle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Confirmar senha',
                      hint: 'Repita a senha',
                      prefixIcon: Icons.lock_outline,
                      obscureText: vm.obscurePassword,
                      textInputAction: TextInputAction.done,
                      errorText: vm.confirmPasswordError,
                      onChanged: vm.setConfirmPassword,
                      onSubmitted: (_) => _submit(context),
                      enabled: !vm.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _TermsCheckbox(
                      value: vm.acceptedTerms,
                      errorText: vm.termsError,
                      onChanged: vm.isLoading ? null : vm.setAcceptedTerms,
                    ),
                    if (vm.errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      FormErrorBanner(message: vm.errorMessage!),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Criar conta',
                      isLoading: vm.isLoading,
                      onPressed: () => _submit(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Já tem conta?', style: context.typography.body),
                        TextButton(
                          onPressed: vm.isLoading
                              ? null
                              : () => Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRoutes.login),
                          child: const Text('Entrar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sexo biológico: Feminino (Mulher) ou Masculino (Homem).
class _SexSelector extends StatelessWidget {
  final BiologicalSex? value;
  final String? errorText;
  final ValueChanged<BiologicalSex>? onChanged;

  const _SexSelector({
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  static const _options = [
    (BiologicalSex.female, 'Feminino', 'Mulher', Icons.female),
    (BiologicalSex.male, 'Masculino', 'Homem', Icons.male),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Sexo biológico', style: context.typography.label),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<BiologicalSex>(
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: [
            // Duas linhas iguais nas duas opções: "Feminino" e, embaixo,
            // "(Mulher)". Cabe no celular sem quebrar só uma delas.
            for (final (sex, label, detail, icon) in _options)
              ButtonSegment(
                value: sex,
                icon: Icon(icon),
                label: Semantics(
                  label: '$label ($detail)',
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label),
                      Text('($detail)', style: context.typography.caption),
                    ],
                  ),
                ),
              ),
          ],
          selected: {?value},
          onSelectionChanged: onChanged == null
              ? null
              : (s) {
                  if (s.isNotEmpty) onChanged!(s.first);
                },
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              top: AppSpacing.xs,
            ),
            child: Text(
              errorText!,
              style: context.typography.caption.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final String? errorText;
  final ValueChanged<bool>? onChanged;

  const _TermsCheckbox({
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Junta checkbox e texto num item só para o leitor de tela:
        // "Li e aceito os termos de uso, caixa de seleção".
        MergeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: onChanged == null ? null : () => onChanged!(!value),
            child: Row(
              children: [
                Checkbox(
                  value: value,
                  activeColor: context.colors.primary,
                  onChanged: onChanged == null
                      ? null
                      : (v) => onChanged!(v ?? false),
                ),
                Expanded(
                  child: Text(
                    'Li e aceito os termos de uso',
                    style: context.typography.body,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(
              errorText!,
              style: context.typography.caption.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }
}
