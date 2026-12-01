import 'package:flutter/material.dart';

import '../core/constants/api_config.dart';
import '../core/constants/app_strings.dart';
import '../core/formatters/cnic_input_formatter.dart';
import '../core/network/api_exception.dart';
import '../models/auth_session.dart';
import '../models/login_credentials.dart';
import '../services/auth_service.dart';
import '../services/device_registrar.dart';
import '../services/session_store.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    AuthService? authService,
    SessionStore? sessionStore,
  })  : _authService = authService ?? AuthService(),
        _sessionStore = sessionStore ?? SessionStore.instance;

  final AuthService _authService;
  final SessionStore _sessionStore;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final hostController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  SchoolHostType hostType = SchoolHostType.subdomain;
  LoginAccountType accountType = LoginAccountType.parent;
  bool obscurePassword = true;
  bool isLoading = false;
  String? errorMessage;

  bool get isSubdomain => hostType == SchoolHostType.subdomain;

  bool get isParentLogin => accountType == LoginAccountType.parent;

  String get usernameFieldLabel =>
      isParentLogin ? AppStrings.cnicLabel : AppStrings.emailLabel;

  String get usernameFieldHint =>
      isParentLogin ? AppStrings.cnicHint : AppStrings.emailHint;

  String get hostLabel => isSubdomain ? AppStrings.subdomainFieldLabel : 'Domain';

  String get hostHint => isSubdomain
      ? 'Enter school code or domain, e.g. sls'
      : 'Enter domain, e.g. sls.198.211.105.64.nip.io';

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void setHostType(SchoolHostType? type) {
    if (type == null || hostType == type) return;
    hostType = type;
    hostController.clear();
    notifyListeners();
  }

  void setAccountType(LoginAccountType? type) {
    if (type == null || accountType == type) return;
    accountType = type;
    usernameController.clear();
    notifyListeners();
  }

  void clearError() {
    if (errorMessage == null) return;
    errorMessage = null;
    notifyListeners();
  }

  String? validateHost(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$hostLabel is required';
    }
    var host = text.toLowerCase();
    host = host.replaceFirst(RegExp(r'^https?://'), '');
    host = host.split('/').first;

    final subdomain = RegExp(r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$');
    final domain = RegExp(
      r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+(?::\d{2,5})?$',
    );

    if (isSubdomain) {
      if (!subdomain.hasMatch(host) && !domain.hasMatch(host)) {
        return 'Enter a school code or domain, e.g. sls';
      }
    } else if (!domain.hasMatch(host)) {
      return 'Enter a valid domain, e.g. sls.198.211.105.64.nip.io';
    }
    return null;
  }

  String? validateUsername(String? value) {
    final text = value?.trim() ?? '';
    if (isParentLogin) {
      if (text.isEmpty) {
        return 'CNIC is required';
      }
      if (!CnicInputFormatter.isComplete(text)) {
        return 'Enter a valid CNIC (00000-0000000-0)';
      }
      return null;
    }

    if (text.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(text)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  LoginCredentials? submit() {
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) {
      return null;
    }

    final host = hostController.text.trim();

    return LoginCredentials(
      hostType: hostType,
      host: host,
      schoolDomain: ApiConfig.schoolDomain(hostType: hostType, host: host),
      username: usernameController.text.trim(),
      password: passwordController.text,
    );
  }

  Future<AuthSession?> login() async {
    if (isLoading) return null;

    errorMessage = null;
    final credentials = submit();
    if (credentials == null) return null;

    isLoading = true;
    notifyListeners();

    try {
      final session = await _authService.login(credentials);
      await _sessionStore.save(session);
      await DeviceRegistrar.instance().sync(session);
      return session;
    } on ApiException catch (error) {
      errorMessage = error.message;
      return null;
    } catch (_) {
      errorMessage = 'Unable to sign in. Please try again.';
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    hostController.dispose();
    super.dispose();
  }
}
