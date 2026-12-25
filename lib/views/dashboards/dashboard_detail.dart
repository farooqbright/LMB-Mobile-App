import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class DashboardDetail {
  const DashboardDetail({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
}

class DashboardDetailRow extends StatelessWidget {
  const DashboardDetailRow({super.key, required this.detail});

  final DashboardDetail detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            detail.label,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: detail.onTap == null
              ? Text(
                  detail.value,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                )
              : InkWell(
                  onTap: detail.onTap,
                  child: Text(
                    detail.value,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.navy,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
