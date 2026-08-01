import '../User/UserModel.dart';

/// Mirrors the backend's `AuthResponseDto`, returned by `/auth/register` and
/// `/auth/login`.
///
/// [status] is always `AUTHENTICATED` today, and is still checked rather than
/// assumed — the backend keeps the field so a second outcome (an unverified
/// email, an expired trial) can be added without every caller here breaking.
class AuthResponse {
  final String status;
  final String? accessToken;
  final String? refreshToken;
  final TenantSummary? tenant;
  final UserModel? user;

  AuthResponse({
    required this.status,
    this.accessToken,
    this.refreshToken,
    this.tenant,
    this.user,
  });

  bool get isAuthenticated => status == 'AUTHENTICATED';

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      status: json['status'] ?? '',
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      tenant: json['tenant'] != null
          ? TenantSummary.fromJson(json['tenant'])
          : null,
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}

/// The business this session is signed in to.
class TenantSummary {
  final String tenantId;
  final String name;
  final String slug;
  final String status;
  final List<String> roles;
  final bool selectable;

  TenantSummary({
    required this.tenantId,
    required this.name,
    required this.slug,
    required this.status,
    required this.roles,
    required this.selectable,
  });

  factory TenantSummary.fromJson(Map<String, dynamic> json) {
    return TenantSummary(
      tenantId: json['tenantId'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      status: json['status'] ?? '',
      roles: json['roles'] != null
          ? List<String>.from(json['roles'])
          : [],
      selectable: json['selectable'] ?? false,
    );
  }
}
