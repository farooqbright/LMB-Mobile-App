import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/teacher_meeting.dart';

class TeacherMeetingService {
  TeacherMeetingService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<TeacherMeeting>> fetch(AuthSession session) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }
    final branchId = session.activeBranchId;
    if (branchId == null || branchId < 1) {
      throw const ApiException('Select a branch to view meetings.');
    }

    final json = await _client.get(
      ApiEndpoints.teacherMeetings,
      token: session.token,
      query: {
        'domain': domain,
        'branch_id': '$branchId',
      },
    );
    final data = json['data'];
    final rows = data is Map ? data['meetings'] : null;
    if (rows is! List) {
      throw const ApiException('Unexpected meetings response.');
    }

    return [
      for (final row in rows)
        if (row is Map) TeacherMeeting.fromJson(Map<String, dynamic>.from(row)),
    ];
  }
}
