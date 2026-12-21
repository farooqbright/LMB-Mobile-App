import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

Color specialTaskStatusColor(String status) {
  return switch (status) {
    'completed' => AppColors.success,
    'in_progress' => AppColors.primary,
    'cancelled' => AppColors.muted,
    'overdue' => AppColors.error,
    _ => AppColors.warning,
  };
}

String specialTaskDateLabel(String? raw, {String empty = 'No due date'}) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return empty;
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

class SpecialTaskCard extends StatelessWidget {
  const SpecialTaskCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class SpecialTaskStatusPill extends StatelessWidget {
  const SpecialTaskStatusPill({super.key, required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = specialTaskStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
