import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/auth_session.dart';
import '../dashboards/dashboard_detail.dart';
import '../widgets/school_logo.dart';

class SchoolInfoContent extends StatelessWidget {
  const SchoolInfoContent({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final school = session.school;
    final domain = school?.domain?.trim() ?? '';
    final email = school?.email?.trim() ?? '';
    final phone = school?.phone?.trim() ?? '';
    final address = school?.address?.trim() ?? '';
    final about = school?.description?.trim() ?? '';
    final teacherBranch = session.isTeacher ? session.selectedBranchName?.trim() ?? '' : '';
    final parentBranch = session.isParent
        ? session.selectedStudent?.branchName?.trim() ?? ''
        : '';

    final details = <DashboardDetail>[
      DashboardDetail(label: 'School', value: session.schoolName),
      if (domain.isNotEmpty) DashboardDetail(label: 'Domain', value: domain),
      if (email.isNotEmpty) DashboardDetail(label: 'Email', value: email),
      if (phone.isNotEmpty) DashboardDetail(label: 'Phone', value: phone),
      if (address.isNotEmpty) DashboardDetail(label: 'Address', value: address),
      if (about.isNotEmpty) DashboardDetail(label: 'About', value: about),
      if (teacherBranch.isNotEmpty)
        DashboardDetail(label: 'Branch', value: teacherBranch),
      if (parentBranch.isNotEmpty)
        DashboardDetail(label: 'Branch', value: parentBranch),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        96,
      ),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              SchoolLogo(
                name: session.schoolName,
                logoUrl: session.schoolLogoUrl,
                size: 112,
                lightBackground: true,
              ),
              const SizedBox(height: 16),
              Text(
                session.schoolName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                AppStrings.schoolInformation,
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < details.length; i++) ...[
                if (i > 0) const Divider(height: 22),
                DashboardDetailRow(detail: details[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
