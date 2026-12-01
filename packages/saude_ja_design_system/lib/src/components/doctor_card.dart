import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_pressable.dart';

class DoctorCard extends StatelessWidget {
  final String name;
  final String specialty;
  final double rating;
  final VoidCallback? onTap;

  const DoctorCard({
    super.key,
    required this.name,
    required this.specialty,
    this.rating = 5.0,
    this.onTap,
  });

  /// Nota com uma casa e vírgula: 4,9.
  String get _ratingText => rating.toStringAsFixed(1).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return AppPressable.builder(
      enabled: onTap != null,
      borderRadius: radius,
      builder: (context, hovered) => Semantics(
        button: onTap != null,
        label: '$name, $specialty, nota $_ratingText',
        onTap: onTap,
        excludeSemantics: true,
        child: Card(
          color: context.colors.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: hovered ? context.colors.primary : context.colors.border,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.ms),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: context.colors.secondary.withValues(
                      alpha: 0.2,
                    ),
                    child: Icon(
                      Icons.person,
                      color: context.colors.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.ms),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: context.typography.bodyStrong),
                        const SizedBox(height: AppSpacing.xs),
                        Text(specialty, style: context.typography.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: context.colors.rating,
                              size: 17,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(_ratingText, style: context.typography.body),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // A seta anda um pouco para a direita com o mouse.
                  AnimatedSlide(
                    offset: Offset(hovered ? 0.25 : 0, 0),
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      Icons.chevron_right,
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
