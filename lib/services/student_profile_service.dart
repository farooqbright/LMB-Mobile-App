import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/student_profile.dart';

class StudentProfileService {
  StudentProfileService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<StudentProfile> fetch(AuthSession session, int studentId) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }
    if (studentId < 1) {
      throw const ApiException('Student is missing.');
    }
    if (!session.isParent) {
      throw const ApiException('Student information is not available in the teacher app.');
    }

    final json = await _client.get(
      ApiEndpoints.parentStudentProfile,
      token: session.token,
      query: {
        'domain': domain,
        'student_id': '$studentId',
      },
    );

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected student profile response.');
    }

    return StudentProfile.fromJson(data);
  }
}
