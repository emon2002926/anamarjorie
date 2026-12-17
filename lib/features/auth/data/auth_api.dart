import '../../../core/services/api/services/api_services.dart';
import '../models/plan_model.dart';
import '../models/user_model.dart';

class AuthSession {
  const AuthSession({
    required this.access,
    required this.refresh,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    access: json['access'] as String? ?? '',
    refresh: json['refresh'] as String? ?? '',
    user: UserModel.fromJson(json['user'] as Map<String, dynamic>? ?? const {}),
  );

  final String access;
  final String refresh;
  final UserModel user;
}

class AuthApi {
  AuthApi(this._api);

  final ApiServices _api;

  static const _login = '/auth/login';
  static const _register = '/auth/register';
  static const _registerCode = '/auth/register/send-code';
  static const _forgot = '/auth/forgot-password';
  static const _verifyOtp = '/auth/verify-otp';
  static const _reset = '/auth/reset-password';
  static const _plans = '/plans';

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.post(
      _login,
      body: {'email': email, 'password': password},
    );
    return AuthSession.fromJson(res.asMap ?? const {});
  }

  /// Emails a 5-digit code to confirm the address before sign-up.
  Future<String?> sendSignUpCode(String email) async {
    final res = await _api.post(_registerCode, body: {'email': email});
    return res.message;
  }

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    required String code,
    int? regionId,
    List<String> children = const [],
  }) async {
    final res = await _api.post(
      _register,
      body: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'code': code,
        'region': ?regionId,
        'children': children,
      },
    );
    return AuthSession.fromJson(res.asMap ?? const {});
  }

  Future<String?> forgotPassword(String email) async {
    final res = await _api.post(_forgot, body: {'email': email});
    return res.message;
  }

  /// Returns the one-time reset token.
  Future<String> verifyOtp({
    required String email,
    required String code,
  }) async {
    final res = await _api.post(
      _verifyOtp,
      body: {'email': email, 'code': code},
    );
    return res.get<String>('reset_token') ?? '';
  }

  Future<String?> resetPassword({
    required String email,
    required String resetToken,
    required String password,
  }) async {
    final res = await _api.post(
      _reset,
      body: {'email': email, 'reset_token': resetToken, 'password': password},
    );
    return res.message;
  }

  Future<List<PlanModel>> fetchPlans({bool silent = true}) async {
    final res = await _api.get(_plans, silent: silent);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PlanModel.fromJson)
        .toList();
  }
}
