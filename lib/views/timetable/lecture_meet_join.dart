import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/teacher_timetable.dart';

typedef OpenLectureMeeting = Future<bool> Function(Uri uri);

Future<bool> openLectureMeeting(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

class LectureMeetJoin extends StatelessWidget {
  const LectureMeetJoin({
    super.key,
    required this.lesson,
    this.openMeeting,
    this.compact = false,
  });

  final TimetableLesson lesson;
  final OpenLectureMeeting? openMeeting;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (lesson.canJoinMeeting) {
      return Padding(
        padding: EdgeInsets.only(top: compact ? 6 : 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => _join(context),
            icon: const Icon(Icons.videocam_outlined, size: 18),
            label: const Text(AppStrings.joinMeeting),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
      );
    }

    if (lesson.onlineClass) {
      return Padding(
        padding: EdgeInsets.only(top: compact ? 4 : 6),
        child: Text(
          AppStrings.meetLinkPending,
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _join(BuildContext context) async {
    final url = lesson.meetUrl?.trim() ?? '';
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      _show(context, AppStrings.meetingJoinFailed);
      return;
    }

    try {
      final opener = openMeeting ?? openLectureMeeting;
      final opened = await opener(uri);
      if (!opened && context.mounted) {
        _show(context, AppStrings.meetingJoinFailed);
      }
    } catch (_) {
      if (context.mounted) {
        _show(context, AppStrings.meetingJoinFailed);
      }
    }
  }

  void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
