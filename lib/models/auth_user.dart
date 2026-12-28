import 'package:agroekoturizam/models/user_role.dart';

/// The signed-in user, as returned in the `user` field of the login
/// response.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.roles,
    this.firstName,
    this.lastName,
    this.displayName,
    this.phone,
    this.status,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.phoneCompletionRequired = false,
    this.twoFactorEnabled = false,
    this.providerProfileStatus,
    this.providerQuestionnaireRequired = false,
    this.preferredCurrencyCode,
    this.preferredLanguage,
    this.city,
    this.settlementId,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      roles: [
        for (final role in json['roles'] as List<dynamic>? ?? const [])
          role as String,
      ],
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      displayName: json['displayName'] as String?,
      phone: json['phone'] as String?,
      status: json['status'] as String?,
      emailVerified: json['emailVerified'] as bool? ?? false,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      phoneCompletionRequired:
          json['phoneCompletionRequired'] as bool? ?? false,
      twoFactorEnabled: json['twoFactorEnabled'] as bool? ?? false,
      providerProfileStatus: json['providerProfileStatus'] as String?,
      providerQuestionnaireRequired:
          json['providerQuestionnaireRequired'] as bool? ?? false,
      preferredCurrencyCode: json['preferredCurrencyCode'] as String?,
      preferredLanguage: json['preferredLanguage'] as String?,
      city: json['city'] is Map<String, dynamic>
          ? AuthUserCity.fromJson(json['city'] as Map<String, dynamic>)
          : null,
    );
  }

  final String id;
  final String email;

  /// Backend role names, e.g. "Admin". Use [role] for the app's own
  /// Tourist/Provider split.
  final List<String> roles;
  final String? firstName;
  final String? lastName;
  final String? displayName;
  final String? phone;
  final String? status;
  final bool emailVerified;
  final bool phoneVerified;
  final bool phoneCompletionRequired;
  final bool twoFactorEnabled;
  final String? providerProfileStatus;
  final bool providerQuestionnaireRequired;

  /// Kept only to be sent back unchanged with a profile update
  /// (`PUT /api/users/me` replaces them too); the app doesn't show them.
  final String? preferredCurrencyCode;

  /// The user's city (`city.settlementId`), see [preferredCurrencyCode].
  final String? settlementId;

  /// e.g. `MKD`; sent back unchanged when the profile is saved.
  final String? preferredCurrencyCode;

  /// The language the backend uses for this user's emails (`mk`, `en`).
  final String? preferredLanguage;

  /// The user's place, picked from the backend's settlements (the website
  /// has a picker; the app only shows it for now).
  final AuthUserCity? city;

  /// Which side of the app this account uses, or null for accounts the
  /// mobile app doesn't support (e.g. "Admin"). Provider accounts also have
  /// the "Buyer" role (`["Buyer", "Provider"]`), so Provider is checked
  /// first.
  UserRole? get role {
    final lower = roles.map((r) => r.toLowerCase());
    if (lower.contains('provider')) return UserRole.owner;
    if (lower.contains('buyer')) return UserRole.buyer;
    return null;
  }

  String get fullName {
    final name = [
      firstName,
      lastName,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
    if (name.isNotEmpty) return name;
    return displayName ?? email;
  }
}

/// `city` in the user JSON: a settlement and its municipality. Field names
/// from the website (`settlementId`, `municipalityId`, `name`,
/// `municipalityName`); not yet seen from the app.
class AuthUserCity {
  const AuthUserCity({
    this.settlementId,
    this.municipalityId,
    this.name,
    this.municipalityName,
  });

  factory AuthUserCity.fromJson(Map<String, dynamic> json) => AuthUserCity(
    settlementId: json['settlementId']?.toString(),
    municipalityId: json['municipalityId']?.toString(),
    name: json['name'] as String?,
    municipalityName: json['municipalityName'] as String?,
  );

  final String? settlementId;
  final String? municipalityId;
  final String? name;
  final String? municipalityName;

  /// "Башино Село, Велес", as the website shows it.
  String get label => [
    name,
    municipalityName,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
}
