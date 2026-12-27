import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/network/api_response.dart';

/// The backend's error messages are always English (it ignores
/// Accept-Language), so the app shows its own text, chosen by the error's
/// `code` and `field`, in the app's current language. Returns null for
/// errors it doesn't know yet; the caller then falls back to a generic
/// message.
///
/// To support a new error, add its code here and its text to the .arb
/// files in lib/l10n/.
String? translateApiError(ApiError error) {
  final field = error.field;
  switch (error.code) {
    case 'AUTH_INVALID_CREDENTIALS':
      return AppStrings.loginErrorInvalidCredentials;
    case 'AUTH_EMAIL_VERIFICATION_INVALID':
      return AppStrings.apiErrorVerificationCodeInvalid;
    case 'AUTH_EMAIL_NOT_VERIFIED':
      return AppStrings.apiErrorEmailNotVerified;
    // A booking's quote: some picked night isn't open, or is full.
    case 'BOOKING_CAPACITY_EXCEEDED':
      return AppStrings.bookingDatesUnavailableError;
    // The host changed the price or terms after the guest saw the quote.
    case 'BOOKING_QUOTE_CHANGED':
      return AppStrings.bookingQuoteChanged;
    // A Provider rejected a request without saying why.
    case 'BOOKING_REJECT_REASON_REQUIRED':
      return AppStrings.bookingRejectReasonRequired;
    case 'ACCOUNT_DELETE_ACTIVE_BOOKINGS':
      return AppStrings.accountDeleteActiveBookings;
    case 'ACCOUNT_DELETE_CONFIRMATION_INVALID':
      return AppStrings.accountDeleteConfirmationInvalid;
    case 'ACCOUNT_DELETE_PASSWORD_INVALID':
      return AppStrings.accountDeletePasswordInvalid;
    case 'LISTING_VERSION_CONFLICT':
      return AppStrings.apiErrorListingVersionConflict;
    case 'PROVIDER_PROFILE_NOT_EDITABLE':
    case 'PROVIDER_PROFILE_INVALID_STATUS':
      return AppStrings.providerProfileNotEditable;
    case 'PROVIDER_PROFILE_MK_TRANSLATION_REQUIRED':
      return AppStrings.providerProfileMkTranslationRequired;
    case 'PROVIDER_PROFILE_NOT_FOUND':
      return AppStrings.providerProfileNotFound;
    case 'PROVIDER_PROFILE_CHANGE_REQUEST_PENDING_EXISTS':
      return AppStrings.providerProfileChangePending;
    case 'PROVIDER_PROFILE_CHANGE_REQUEST_INVALID_STATUS':
    case 'PROVIDER_PROFILE_NOT_APPROVED':
      return AppStrings.providerProfileChangeNotAllowed;
    case 'ACCOUNT_DELETE_FAILED':
      return AppStrings.accountDeleteFailed;
    case 'ACCOUNT_DELETION_POLICY_NOT_CONFIGURED':
      return AppStrings.accountDeletionNotConfigured;
    case 'ACCOUNT_SELF_DELETE_FORBIDDEN':
      return AppStrings.accountSelfDeleteForbidden;
    // Starting a chat from Listing Details without a confirmed booking with
    // that host (confirmed live).
    case 'CHAT_CONFIRMED_BOOKING_REQUIRED':
      return AppStrings.chatConfirmedBookingRequired;
    case 'VALIDATION_REQUIRED':
      return _requiredMessage(field);
    case 'VALIDATION_INVALID':
      if (field == 'password') return _passwordRule(error.message);
      return _invalidMessage(field);
  }
  return null;
}

// Functions rather than const maps, so the text is read in the current
// language every time.
String? _requiredMessage(String? field) => switch (field) {
  'email' => AppStrings.apiErrorEmailRequired,
  'firstName' => AppStrings.apiErrorFirstNameRequired,
  'lastName' => AppStrings.apiErrorLastNameRequired,
  'businessName' => AppStrings.apiErrorBusinessNameRequired,
  'phone' => AppStrings.apiErrorPhoneRequired,
  'password' => AppStrings.apiErrorPasswordRequired,
  'code' => AppStrings.apiErrorCodeRequired,
  'acceptedTerms' => AppStrings.apiErrorTermsRequired,
  'acceptedPrivacy' => AppStrings.apiErrorPrivacyRequired,
  _ => null,
};

String? _invalidMessage(String? field) => switch (field) {
  'email' => AppStrings.registerErrorEmail,
  'phone' => AppStrings.registerErrorPhone,
  _ => null,
};

/// Every password rule uses the same code, so the rule is told apart by the
/// English message text.
String _passwordRule(String? message) {
  final text = (message ?? '').toLowerCase();
  if (text.contains('at least')) return AppStrings.apiErrorPasswordTooShort;
  if (text.contains('uppercase')) {
    return AppStrings.apiErrorPasswordNeedsUppercase;
  }
  if (text.contains('lowercase')) {
    return AppStrings.apiErrorPasswordNeedsLowercase;
  }
  if (text.contains('digit')) return AppStrings.apiErrorPasswordNeedsDigit;
  if (text.contains('non-alphanumeric')) {
    return AppStrings.apiErrorPasswordNeedsSpecial;
  }
  return AppStrings.registerErrorPasswordRules;
}
