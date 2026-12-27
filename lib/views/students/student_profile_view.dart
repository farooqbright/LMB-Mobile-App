import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/media_url.dart';
import '../../core/network/api_exception.dart';
import '../../models/auth_session.dart';
import '../../models/student_profile.dart';
import '../../parent/widgets/parent_student_photo.dart';
import '../../services/student_profile_service.dart';
import '../widgets/pull_to_refresh.dart';

class StudentProfileView extends StatefulWidget {
  const StudentProfileView({
    super.key,
    required this.session,
    required this.studentId,
    this.service,
  });

  final AuthSession session;
  final int studentId;
  final StudentProfileService? service;

  /// Used by widget tests so opening a profile does not hit the network.
  static StudentProfileService? debugService;

  @override
  State<StudentProfileView> createState() => _StudentProfileViewState();
}

class _StudentProfileViewState extends State<StudentProfileView> {
  late final StudentProfileService _service =
      widget.service ?? StudentProfileView.debugService ?? StudentProfileService();
  bool _loading = true;
  String? _errorMessage;
  StudentProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (!widget.session.isParent) {
      setState(() {
        _loading = false;
        _errorMessage = 'Student information is not available in the teacher app.';
      });
      return;
    }

    if (!refresh) {
      setState(() {
        _loading = true;
        _errorMessage = null;
      });
    }

    try {
      final profile = await _service.fetch(widget.session, widget.studentId);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load student profile. Please try again.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.studentProfile)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _profile == null) {
      return Center(child: CircularProgressIndicator(color: AppColors.navy));
    }

    if (_errorMessage != null && _profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.text, fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _load,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                ),
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        ),
      );
    }

    final profile = _profile!;
    final photoUrl = MediaUrl.resolve(
      profile.photoUrl,
      schoolDomain: widget.session.school?.domain,
    );
    final details = <(String, String)>[
      ('Roll no.', _text(profile.rollNumber)),
      ('Class', _text(profile.classLabel)),
      ('Session', _text(profile.sessionName)),
      ('Branch', _text(profile.branchName)),
      ('Status', _text(profile.statusLabel)),
      ('Gender', _titleCase(profile.gender)),
      ('Date of birth', _text(profile.dateOfBirth)),
      ('B-Form', _text(profile.bForm)),
      ('Religion', _text(profile.religion)),
      ('City', _text(profile.city)),
      ('Address', _text(profile.residentialAddress)),
      ('Father', _text(profile.fatherName)),
      ('Father phone', _text(profile.fatherPhone)),
      ('Father CNIC', _text(profile.fatherCnic)),
      ('Mother', _text(profile.motherName)),
      ('Mother phone', _text(profile.motherPhone)),
    ];

    return PullToRefresh(
      color: AppColors.navy,
      onRefresh: () => _load(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                ParentStudentPhoto(
                  name: profile.initials,
                  photoUrl: photoUrl,
                  size: 96,
                ),
                const SizedBox(height: 14),
                Text(
                  profile.displayName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (profile.classLabel.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    profile.classLabel,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (final row in details)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 118,
                          child: Text(
                            row.$1,
                            style: const TextStyle(color: AppColors.muted, fontSize: 13),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            row.$2,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _text(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? '—' : text;
  }

  String _titleCase(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '—';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}
