import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/login_credentials.dart';

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AuthSession> login(LoginCredentials credentials) async {
    final json = await _client.post(
      ApiEndpoints.login,
      body: {
        'domain': credentials.schoolDomain,
        'username': credentials.username,
        'password': credentials.password,
      },
    );

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected login response.');
    }

    try {
      return AuthSession.fromJson(data);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<AuthSession> refreshSession(AuthSession session) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }

    final json = await _client.get(
      ApiEndpoints.me,
      token: session.token,
      query: {'domain': domain},
    );

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected profile response.');
    }

    try {
      return session.mergingProfile(data);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<void> changePassword({
    required AuthSession session,
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }

    await _client.post(
      ApiEndpoints.changePassword,
      token: session.token,
      body: {
        'domain': domain,
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> registerDevice(
    AuthSession session, {
    required String deviceId,
    required String token,
    required String platform,
  }) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }

    await _client.post(
      ApiEndpoints.device,
      token: session.token,
      body: {
        'domain': domain,
        'device_id': deviceId,
        'token': token,
        'platform': platform,
      },
    );
  }

  Future<void> deleteAccount(AuthSession session) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) {
      throw const ApiException('School domain is missing. Please sign in again.');
    }

    await _client.delete(
      ApiEndpoints.deleteAccount,
      token: session.token,
      body: {'domain': domain},
    );
  }

  Future<void> logout(AuthSession session, {String? deviceId}) async {
    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty) return;

    await _client.post(
      ApiEndpoints.logout,
      token: session.token,
      body: {
        'domain': domain,
        if (deviceId != null && deviceId.isNotEmpty) 'device_id': deviceId,
      },
    );
  }
}
