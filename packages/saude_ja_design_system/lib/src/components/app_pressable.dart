import 'package:flutter/material.dart';

/// Dá resposta visual ao mouse e ao toque:
///
/// - **mouse por cima** (web e desktop): o conteúdo sobe um pouco, ganha
///   sombra (se [borderRadius] for informado) e o cursor vira a mãozinha;
/// - **pressionando**: o conteúdo encolhe um pouco e volta ao soltar.
///
/// Os componentes leem se o mouse está em cima com [AppPressable.isHovered]
/// (ou usam [AppPressable.builder]) para mudar cor de borda, ícone etc.
///
/// Não interfere no toque em si (o InkWell/botão de dentro continua
/// recebendo o clique). Quando o aparelho pede menos animações, nada se
/// mexe; só as cores mudam.
class AppPressable extends StatefulWidget {
  final Widget? child;

  /// Monta o conteúdo sabendo se o mouse está em cima (ver [AppPressable.builder]).
  final Widget Function(BuildContext context, bool hovered)? builder;

  /// false: sem efeito (ex.: botão desabilitado).
  final bool enabled;

  /// Tamanho enquanto pressionado (1 = sem mudança).
  final double pressedScale;

  /// Quanto o conteúdo sobe com o mouse por cima (0 = não sobe).
  final double hoverLift;

  /// Cantos da sombra com o mouse por cima. null = sem sombra.
  final BorderRadius? borderRadius;

  const AppPressable({
    super.key,
    required Widget this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
    this.hoverLift = 3,
    this.borderRadius,
  }) : builder = null;

  /// Como [AppPressable.new], mas o conteúdo é montado sabendo se o mouse
  /// está em cima.
  const AppPressable.builder({
    super.key,
    required Widget Function(BuildContext context, bool hovered) this.builder,
    this.enabled = true,
    this.pressedScale = 0.97,
    this.hoverLift = 3,
    this.borderRadius,
  }) : child = null;

  /// Se o mouse está em cima do [AppPressable] mais próximo.
  static bool isHovered(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HoverScope>()?.hovered ??
      false;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  void didUpdateWidget(AppPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final hovered = enabled && _hovered;
    final content = _HoverScope(
      hovered: hovered,
      child: widget.builder != null
          ? Builder(builder: (context) => widget.builder!(context, hovered))
          : widget.child!,
    );
    if (!enabled) return content;

    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 160);
    final radius = widget.borderRadius;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed && !still ? widget.pressedScale : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              0,
              hovered && !still ? -widget.hoverLift : 0,
              0,
            ),
            decoration: radius == null
                ? null
                : BoxDecoration(
                    borderRadius: radius,
                    boxShadow: [
                      if (hovered)
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                    ],
                  ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _HoverScope extends InheritedWidget {
  final bool hovered;

  const _HoverScope({required this.hovered, required super.child});

  @override
  bool updateShouldNotify(_HoverScope oldWidget) =>
      hovered != oldWidget.hovered;
}
