import 'dart:async';

import 'package:flutter/material.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

import 'connectivity_service.dart';

/// Fica em volta do app inteiro: quando a internet cai, cobre a tela com
/// "Você está sem internet"; quando volta, a tela some sozinha e o app
/// continua de onde estava.
class OfflineGate extends StatefulWidget {
  final ConnectivityService connectivity;
  final Widget child;

  /// Chamado no botão "Encerrar simulação" (só no modo de demonstração).
  final VoidCallback? onEndSimulation;

  const OfflineGate({
    super.key,
    required this.connectivity,
    required this.child,
    this.onEndSimulation,
  });

  @override
  State<OfflineGate> createState() => _OfflineGateState();
}

class _OfflineGateState extends State<OfflineGate> {
  bool _online = true;
  bool _checking = false;
  StreamSubscription<bool>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.connectivity.changes.listen(_update);
    unawaited(widget.connectivity.check().then(_update));
  }

  void _update(bool online) {
    if (mounted && online != _online) setState(() => _online = online);
  }

  Future<void> _recheck() async {
    setState(() => _checking = true);
    final online = await widget.connectivity.check();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _online = online;
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // O app continua montado por baixo (não perde o estado).
        ExcludeSemantics(excluding: !_online, child: widget.child),
        if (!_online)
          Positioned.fill(
            child: Material(
              color: context.colors.background,
              child: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: AppStatusView(
                        icon: Icons.wifi_off_rounded,
                        iconColor: context.colors.warning,
                        title: 'Você está sem internet',
                        message:
                            'O SaúdeJá precisa de internet para falar com o '
                            'servidor. Assim que a conexão voltar, esta tela '
                            'some sozinha.',
                        actionLabel: 'Verificar de novo',
                        isLoading: _checking,
                        onAction: _recheck,
                      ),
                    ),
                    if (widget.onEndSimulation != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: TextButton.icon(
                          onPressed: widget.onEndSimulation,
                          icon: const Icon(Icons.science_outlined),
                          label: const Text('Encerrar simulação'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
