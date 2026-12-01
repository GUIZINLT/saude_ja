import 'package:flutter/material.dart';
import 'package:saude_ja_design_system/saude_ja_design_system.dart';

/// Tamanhos de tela: celular (estreito) ou web/tablet deitado (largo).
abstract final class Responsive {
  /// A partir desta largura o app usa menu lateral e conteúdo em colunas.
  static const wideBreakpoint = 900.0;

  /// Largura máxima do conteúdo em tela larga (não estica demais em
  /// monitores grandes).
  static const wideContentWidth = 1120.0;

  /// Largura máxima do conteúdo em tela estreita.
  static const narrowContentWidth = 600.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;

  static double contentWidth(BuildContext context) =>
      isWide(context) ? wideContentWidth : narrowContentWidth;
}

/// Grade simples: distribui os filhos em [columns] colunas. Com
/// [equalHeight], os itens de cada linha ficam com a mesma altura (bom
/// para cards; evite com conteúdo que não sabe medir a própria altura,
/// como SwitchListTile).
class AdaptiveGrid extends StatelessWidget {
  final int columns;
  final List<Widget> children;
  final double spacing;
  final bool equalHeight;

  const AdaptiveGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = AppSpacing.md,
    this.equalHeight = true,
  });

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(height: spacing),
            child,
          ],
        ],
      );
    }
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final row = children.skip(start).take(columns).toList();
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      final line = Row(
        crossAxisAlignment: equalHeight
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(child: i < row.length ? row[i] : const SizedBox()),
          ],
        ],
      );
      rows.add(equalHeight ? IntrinsicHeight(child: line) : line);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
