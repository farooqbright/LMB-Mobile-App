import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:laravel_reverb/laravel_reverb.dart';

import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/auth_session.dart';
import '../models/teacher_special_task.dart';

class SpecialTaskCommentRealtime {
  SpecialTaskCommentRealtime({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  Reverb? _reverb;
  Subscription? _subscription;
  String? _channel;

  Future<void> connect({
    required AuthSession session,
    required SpecialTaskRealtimeConfig config,
    required void Function(SpecialTaskComment comment) onComment,
  }) async {
    if (!config.isReady) return;
    if (_reverb != null && _channel == config.channel) return;

    await disconnect();

    final domain = session.school?.domain?.trim() ?? '';
    if (domain.isEmpty || session.token.trim().isEmpty) return;

    final reverb = Reverb(
      host: socketHost(config.host),
      port: config.port,
      appKey: config.key,
      useTls: config.useTls,
      authorizer: (channelName, socketId) async {
        final json = await _client.post(
          ApiEndpoints.mobileBroadcastAuth,
          token: session.token,
          body: {
            'domain': domain,
            'socket_id': socketId,
            'channel_name': channelName,
          },
        );
        final auth = json['auth']?.toString() ?? '';
        if (auth.isEmpty) {
          throw ReverbAuthException(channelName, 200, 'Missing channel auth.');
        }
        final channelData = json['channel_data'];
        return ReverbAuth(
          auth: auth,
          channelData: channelData is String ? channelData : null,
        );
      },
    );

    _reverb = reverb;
    _channel = config.channel;

    try {
      await reverb.connect();
      _subscription = reverb.private(config.channel).listen(
        '.${config.event}',
        (payload) {
          if (config.tenantId.isNotEmpty &&
              payload['tenant_id'] != null &&
              '${payload['tenant_id']}' != config.tenantId) {
            return;
          }
          if (config.taskId > 0 &&
              payload['task_id'] != null &&
              '${payload['task_id']}' != '${config.taskId}') {
            return;
          }
          final raw = payload['comment'];
          if (raw is! Map) return;
          final comment = SpecialTaskComment.fromJson(Map<String, dynamic>.from(raw));
          if (comment.id > 0) onComment(comment);
        },
      );
    } catch (_) {
      await disconnect();
    }
  }

  Future<void> disconnect() async {
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    final reverb = _reverb;
    _reverb = null;
    reverb?.dispose();
  }

  static String socketHost(String host) {
    final value = host.trim();
    final lower = value.toLowerCase();
    final local = lower == 'localhost' ||
        lower == '127.0.0.1' ||
        lower == '::1' ||
        lower.endsWith('.localhost');
    if (!kIsWeb && Platform.isAndroid && local) {
      return '10.0.2.2';
    }
    if (lower == 'localhost') return '127.0.0.1';
    return value;
  }
}
