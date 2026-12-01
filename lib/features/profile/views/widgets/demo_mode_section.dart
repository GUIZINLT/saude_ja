import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../../../core/widgets/profile_menu_button.dart';
import '../../../../data/services/api_service.dart';
import '../../../../data/services/mock_api_service.dart';

/// Modo de demonstração (só com o mock): simula falhas para mostrar as
/// telas de erro sem desligar a internet de verdade.
///
/// Não aparece quando o app usa a API pela rede.
class DemoModeSection extends StatefulWidget {
  const DemoModeSection({super.key});

  @override
  State<DemoModeSection> createState() => _DemoModeSectionState();
}

class _DemoModeSectionState extends State<DemoModeSection> {
  void _setServerDown(MockApiService mock, bool down) {
    setState(() {
      mock.failure = down ? MockFailure.server : MockFailure.none;
    });
    if (down) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Servidor "fora do ar". Abra outra aba para ver a tela de erro.',
          ),
        ),
      );
    }
  }

  void _setOffline(
    MockApiService mock,
    SimulatedConnectivityService? network,
    bool offline,
  ) {
    setState(() {
      mock.failure = offline ? MockFailure.network : MockFailure.none;
    });
    network?.setOnline(!offline);
  }

  /// Apaga o banco local (cadastros, consultas e edições) e volta aos
  /// dados de exemplo. Sai da conta, porque ela pode não existir mais.
  Future<void> _resetData(MockApiService mock) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Restaurar dados de exemplo?',
      message:
          'Cadastros, consultas e edições do perfil feitos neste aparelho '
          'serão apagados, e você volta para o login.',
      confirmLabel: 'Restaurar',
      icon: Icons.restart_alt,
      iconColor: context.colors.error,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await mock.resetData();
    if (!mounted) return;
    ProfileMenuButton.logout(context);
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    if (api is! MockApiService) return const SizedBox.shrink();
    final connectivity = context.read<ConnectivityService?>();
    final network = connectivity is SimulatedConnectivityService
        ? connectivity
        : null;

    Widget switches() => AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.cloud_off_outlined),
            title: const Text('Simular servidor fora do ar'),
            subtitle: const Text(
              'Ao carregar dados, as telas mostram "Serviço fora do ar".',
            ),
            value: api.failure == MockFailure.server,
            onChanged: (v) => _setServerDown(api, v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.wifi_off_rounded),
            title: const Text('Simular sem internet'),
            subtitle: const Text('Mostra a tela "Você está sem internet".'),
            value: api.failure == MockFailure.network,
            onChanged: (v) => _setOffline(api, network, v),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text('Restaurar dados de exemplo'),
            subtitle: const Text(
              'Apaga o que foi salvo neste aparelho (banco local).',
            ),
            onTap: () => _resetData(api),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Modo de demonstração', style: context.typography.title),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Simula falhas e cuida do banco local. Só existe com o mock.',
          style: context.typography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        // Redesenha quando a simulação termina pelo botão da tela
        // "sem internet".
        if (network != null)
          ListenableBuilder(listenable: network, builder: (_, _) => switches())
        else
          switches(),
      ],
    );
  }
}
