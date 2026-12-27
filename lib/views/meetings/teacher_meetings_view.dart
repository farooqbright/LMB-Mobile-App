import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../../models/teacher_meeting.dart';
import '../../services/teacher_meeting_service.dart';
import '../widgets/pull_to_refresh.dart';

class TeacherMeetingsView extends StatefulWidget {
  const TeacherMeetingsView({
    super.key,
    required this.session,
    this.service,
    this.openMeeting,
  });

  final AuthSession session;
  final TeacherMeetingService? service;
  final Future<bool> Function(Uri uri)? openMeeting;

  @override
  State<TeacherMeetingsView> createState() => _TeacherMeetingsViewState();
}

class _TeacherMeetingsViewState extends State<TeacherMeetingsView> {
  late final TeacherMeetingService _service =
      widget.service ?? TeacherMeetingService();

  bool _loading = true;
  String? _error;
  List<TeacherMeeting> _meetings = const [];
  int? _joiningId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _meetings.isEmpty;
      _error = null;
    });
    try {
      final meetings = await _service.fetch(widget.session);
      if (!mounted) return;
      setState(() {
        _meetings = meetings;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load meetings. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _join(TeacherMeeting meeting) async {
    final url = meeting.meetUrl?.trim() ?? '';
    final uri = Uri.tryParse(url);
    if (!meeting.canJoin || uri == null || !uri.hasScheme) {
      _show(AppStrings.meetingJoinFailed);
      return;
    }

    setState(() => _joiningId = meeting.id);
    try {
      final opener = widget.openMeeting ??
          (target) => launchUrl(target, mode: LaunchMode.externalApplication);
      final opened = await opener(uri);
      if (!opened && mounted) {
        _show(AppStrings.meetingJoinFailed);
      }
    } catch (_) {
      if (mounted) _show(AppStrings.meetingJoinFailed);
    } finally {
      if (mounted) setState(() => _joiningId = null);
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.meetings)),
      body: PullToRefresh(
        onRefresh: _load,
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 72, 28, 24),
        children: [
          const Icon(Icons.wifi_off_rounded, size: 42, color: AppColors.muted),
          const SizedBox(height: 14),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.text, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              onPressed: _load,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
              ),
              child: const Text(AppStrings.retry),
            ),
          ),
        ],
      );
    }
    if (_meetings.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 72, 28, 24),
        children: const [
          Icon(Icons.videocam_outlined, size: 48, color: AppColors.muted),
          SizedBox(height: 16),
          Text(
            AppStrings.meetingsEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          SizedBox(height: 8),
          Text(
            AppStrings.meetingsEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.45),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: _meetings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final meeting = _meetings[index];
        return _MeetingCard(
          meeting: meeting,
          joining: _joiningId == meeting.id,
          onJoin: meeting.canJoin ? () => _join(meeting) : null,
        );
      },
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({
    required this.meeting,
    required this.joining,
    required this.onJoin,
  });

  final TeacherMeeting meeting;
  final bool joining;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final when = [
      if ((meeting.startsAtLabel ?? '').isNotEmpty) meeting.startsAtLabel!,
      if ((meeting.endsAtLabel ?? '').isNotEmpty) 'Ends ${meeting.endsAtLabel}',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.videocam_rounded, color: AppColors.navy, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  meeting.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.text,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          if ((meeting.agenda ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              meeting.agenda!,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          if (when.isNotEmpty) ...[
            const SizedBox(height: 10),
            _MetaLine(icon: Icons.schedule_rounded, text: when),
          ],
          if ((meeting.arrangedBy ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            _MetaLine(
              icon: Icons.person_outline_rounded,
              text: '${AppStrings.arrangedBy} ${meeting.arrangedBy}',
            ),
          ],
          if (onJoin != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: joining ? null : onJoin,
                icon: joining
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.video_call_rounded),
                label: const Text(AppStrings.joinMeeting),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
