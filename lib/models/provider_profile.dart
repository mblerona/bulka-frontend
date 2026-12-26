import 'package:agroekoturizam/models/public_listing.dart' show resolveMediaUrl;

/// Where the host's profile is in the backend's review process.
enum ProviderProfileStatus {
  draft,
  submitted,
  approved,
  rejected,
  suspended,
  blocked,
  unknown;

  static ProviderProfileStatus fromApi(String? value) {
    switch (value?.toLowerCase()) {
      case 'draft':
        return draft;
      case 'submitted':
      case 'pendingreview':
        return submitted;
      case 'approved':
        return approved;
      case 'rejected':
        return rejected;
      case 'suspended':
        return suspended;
      case 'blocked':
        return blocked;
      default:
        return unknown;
    }
  }

  /// Saved directly with `PUT /api/provider-profile/me`. An approved
  /// profile is changed through a change request instead, which an admin
  /// approves; a suspended or blocked one can't be changed.
  bool get isEditable => this == draft || this == rejected || this == unknown;

  /// Can be sent for review (`POST /api/provider-profile/me/submit`).
  bool get canSubmit => this == draft || this == rejected;
}

/// `GET /api/provider-profile/me`. Field names come from the website
/// (`ProviderPages`), which reads and sends the same ones; checked live on
/// 2026-12-26 (approved individual profile). Every field stays optional.
class ProviderProfile {
  const ProviderProfile({
    this.status = ProviderProfileStatus.unknown,
    this.rejectionReason,
    this.businessName = '',
    this.slug = '',
    this.translations = const [],
    this.isCompany = false,
    this.companyName,
    this.companyTaxNumber,
    this.companyAddress,
    this.companyBankAccount,
    this.responsiblePerson = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.additionalContacts = const [],
  });

  factory ProviderProfile.fromJson(Map<String, dynamic> json) {
    String? text(String key) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty ? value : null;
    }

    return ProviderProfile(
      status: ProviderProfileStatus.fromApi(json['status'] as String?),
      rejectionReason: text('rejectionReason') ?? text('reviewNote'),
      businessName: text('businessName') ?? '',
      slug: text('slug') ?? '',
      translations: [
        for (final item in json['translations'] as List<dynamic>? ?? const [])
          if (item is Map<String, dynamic>) Map<String, Object?>.of(item),
      ],
      isCompany: (json['legalType'] as String?)?.toLowerCase() == 'company',
      companyName: text('companyName'),
      companyTaxNumber: text('companyTaxNumber'),
      companyAddress: text('companyAddress'),
      companyBankAccount: text('companyBankAccount'),
      responsiblePerson: text('responsiblePerson') ?? '',
      contactEmail: text('contactEmail') ?? '',
      contactPhone: text('contactPhone') ?? '',
      additionalContacts: [
        for (final item
            in json['additionalContacts'] as List<dynamic>? ?? const [])
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ],
    );
  }

  final ProviderProfileStatus status;
  final String? rejectionReason;
  final String businessName;
  final String slug;

  /// Kept as the backend sent them and sent back unchanged (the app has no
  /// description fields).
  final List<Map<String, Object?>> translations;

  /// `legalType` "Company" (Правно лице) or "Individual" (Физичко лице).
  final bool isCompany;
  final String? companyName;
  final String? companyTaxNumber;
  final String? companyAddress;
  final String? companyBankAccount;
  final String responsiblePerson;
  final String contactEmail;
  final String contactPhone;
  final List<String> additionalContacts;

  /// The body of `PUT /api/provider-profile/me` (and of a change request,
  /// without the slug), as the website builds it.
  Map<String, Object?> toRequest({bool includeSlug = true}) {
    String? trimmed(String? value) {
      final t = value?.trim() ?? '';
      return t.isEmpty ? null : t;
    }

    final seen = <String>{};
    return {
      'businessName': businessName.trim(),
      if (includeSlug) 'slug': slug,
      'translations': translations.isEmpty
          ? [
              {'languageCode': 'mk', 'shortDescription': '', 'description': ''},
            ]
          : translations,
      'legalType': isCompany ? 'Company' : 'Individual',
      'companyName': isCompany ? trimmed(companyName) : null,
      'companyTaxNumber': isCompany ? trimmed(companyTaxNumber) ?? '' : null,
      // Физичко лице: the app's "Локација" field is kept here too.
      'companyAddress': trimmed(companyAddress) ?? (isCompany ? '' : null),
      'companyBankAccount': isCompany
          ? trimmed(companyBankAccount) ?? ''
          : null,
      'responsiblePerson': responsiblePerson.trim(),
      'contactEmail': contactEmail.trim(),
      'contactPhone': contactPhone.trim(),
      'additionalContacts': [
        for (final contact in additionalContacts)
          if (contact.trim().isNotEmpty &&
              seen.add(contact.trim().toLowerCase()))
            contact.trim().replaceAll(RegExp(r'\s+'), ' '),
      ],
    };
  }

  ProviderProfile copyWith({
    String? businessName,
    bool? isCompany,
    String? companyName,
    String? companyTaxNumber,
    String? companyAddress,
    String? responsiblePerson,
    String? contactEmail,
    String? contactPhone,
    List<String>? additionalContacts,
  }) => ProviderProfile(
    status: status,
    rejectionReason: rejectionReason,
    businessName: businessName ?? this.businessName,
    slug: slug,
    translations: translations,
    isCompany: isCompany ?? this.isCompany,
    companyName: companyName ?? this.companyName,
    companyTaxNumber: companyTaxNumber ?? this.companyTaxNumber,
    companyAddress: companyAddress ?? this.companyAddress,
    companyBankAccount: companyBankAccount,
    responsiblePerson: responsiblePerson ?? this.responsiblePerson,
    contactEmail: contactEmail ?? this.contactEmail,
    contactPhone: contactPhone ?? this.contactPhone,
    additionalContacts: additionalContacts ?? this.additionalContacts,
  );

  /// The website's phone check: international format, e.g. +38970111222.
  static bool isValidPhone(String value) {
    final t = value.trim();
    if (!RegExp(r'^\+[0-9 .()\-]+$').hasMatch(t)) return false;
    final digits = t.substring(1).replaceAll(RegExp(r'\D'), '');
    return digits.length >= 8 && digits.length <= 15 && digits[0] != '0';
  }

  static bool isValidEmail(String value) {
    final t = value.trim();
    return t.length <= 320 && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(t);
  }
}

/// One picture of the host's profile (`GET /api/provider-profile/me/media`).
class ProviderProfileMedia {
  const ProviderProfileMedia({
    required this.id,
    required this.type,
    this.imageUrl,
    this.status,
  });

  factory ProviderProfileMedia.fromJson(Map<String, dynamic> json) =>
      ProviderProfileMedia(
        id: json['id']?.toString() ?? '',
        type: json['type'] as String? ?? '',
        imageUrl: resolveMediaUrl(json['publicUrl'] as String?),
        status: json['status'] as String?,
      );

  final String id;

  /// "Avatar" (the logo / profile picture) or "Gallery".
  final String type;
  final String? imageUrl;

  /// Moderation status; a picture is public only once approved.
  final String? status;

  bool get isAvatar => type.toLowerCase() == 'avatar';
}
