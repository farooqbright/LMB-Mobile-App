import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/auth_session.dart';
import 'student_profile_view.dart';

void openStudentProfile(
  BuildContext context, {
  required AuthSession session,
  required int studentId,
}) {
  if (!session.isParent || studentId < 1) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => StudentProfileView(
        session: session,
        studentId: studentId,
        service: StudentProfileView.debugService,
      ),
    ),
  );
}

class StudentNameLink extends StatelessWidget {
  const StudentNameLink({
    super.key,
    required this.name,
    required this.session,
    required this.studentId,
    this.style,
    this.prefix = '',
  });

  final String name;
  final AuthSession session;
  final int studentId;
  final TextStyle? style;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final label = '$prefix$name';
    final canOpen = session.isParent && studentId > 0;
    final textStyle = (style ??
            const TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ))
        .copyWith(
          color: AppColors.navy,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.navy,
        );

    if (!canOpen) {
      return Text(label, style: style);
    }

    return InkWell(
      onTap: () => openStudentProfile(
        context,
        session: session,
        studentId: studentId,
      ),
      child: Text(label, style: textStyle),
    );
  }
}
