// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splashTitle => 'Agro Eco Tourism';

  @override
  String get splashSubtitle =>
      'Discover the beauty of rural tourism in Macedonia';

  @override
  String get chooseLanguage => 'Choose a language';

  @override
  String get continueButton => 'Continue';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailPlaceholder => 'youremail@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get backToLoginAction => 'Log in';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginWelcomeBack => 'Welcome back!';

  @override
  String get loginWelcomeBackSubtitle => 'Log in to your account';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginSubmitButton => 'LOG IN';

  @override
  String get loginGoogleButton => 'CONTINUE WITH GOOGLE';

  @override
  String get loginFooterPrompt => 'Don\'t have an account? ';

  @override
  String get loginFooterAction => 'Sign up';

  @override
  String get loginErrorEmptyFields => 'Enter your email and password.';

  @override
  String get loginErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get loginErrorTwoFactorUnsupported =>
      'This account has two-factor authentication turned on, which the app doesn\'t support yet.';

  @override
  String get loginErrorUnsupportedAccount =>
      'The app is only for tourists and providers. This account can\'t be used here.';

  @override
  String get registerErrorFullName => 'Enter your first and last name.';

  @override
  String get registerErrorEmail => 'Enter a valid email address.';

  @override
  String get registerErrorPhone =>
      'Enter a phone number in international format, e.g. +389 70 123 456.';

  @override
  String get registerErrorPasswordRules =>
      'The password must have at least 8 characters, an uppercase letter, a digit and a special character.';

  @override
  String get registerErrorPasswordMismatch => 'The passwords don\'t match.';

  @override
  String get emailVerificationResent => 'We\'ve sent a new verification email.';

  @override
  String get apiErrorEmailRequired => 'Email is required.';

  @override
  String get apiErrorFirstNameRequired => 'First name is required.';

  @override
  String get apiErrorLastNameRequired => 'Last name is required.';

  @override
  String get apiErrorPhoneRequired => 'Phone number is required.';

  @override
  String get apiErrorPasswordRequired => 'Password is required.';

  @override
  String get apiErrorCodeRequired => 'The verification code is required.';

  @override
  String get apiErrorTermsRequired => 'You must accept the Terms of Service.';

  @override
  String get apiErrorPrivacyRequired => 'You must accept the Privacy Policy.';

  @override
  String get apiErrorPasswordTooShort =>
      'The password must have at least 8 characters.';

  @override
  String get apiErrorPasswordNeedsUppercase =>
      'The password must contain an uppercase letter.';

  @override
  String get apiErrorPasswordNeedsLowercase =>
      'The password must contain a lowercase letter.';

  @override
  String get apiErrorPasswordNeedsDigit => 'The password must contain a digit.';

  @override
  String get apiErrorPasswordNeedsSpecial =>
      'The password must contain a special character.';

  @override
  String get apiErrorVerificationCodeInvalid =>
      'The verification code is incorrect. Check your email and try again.';

  @override
  String get apiErrorInvalidInput =>
      'Some of the details you entered aren\'t valid. Check them and try again.';

  @override
  String get apiErrorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get apiErrorTimeout =>
      'The server isn\'t responding. Please try again.';

  @override
  String get apiErrorUnauthorized =>
      'Your session has expired. Please log in again.';

  @override
  String get apiErrorServer =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get apiErrorUnknown =>
      'An unexpected error occurred. Please try again.';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordHeading => 'Reset your password';

  @override
  String get forgotPasswordSubheading =>
      'Enter your email and we\'ll send you a code to reset your password.';

  @override
  String get forgotPasswordSubmitButton => 'SEND CODE';

  @override
  String get forgotPasswordSpamNote =>
      'If you didn\'t receive the email, check your spam folder.';

  @override
  String get forgotPasswordFooterPrompt => 'Remembered your password? ';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String get resetPasswordHeading => 'Enter a new password';

  @override
  String get resetPasswordSubheading =>
      'Enter the code we emailed you and choose a new password.';

  @override
  String get resetPasswordCodeLabel => 'Reset code';

  @override
  String get resetPasswordCodePlaceholder => 'Enter the code from the email';

  @override
  String get resetPasswordNewPasswordLabel => 'New password';

  @override
  String get resetPasswordSubmitButton => 'RESET PASSWORD';

  @override
  String get resetPasswordSuccess =>
      'Your password was changed. Please log in.';

  @override
  String get registerBusinessNameLabel => 'Business name';

  @override
  String get registerBusinessNamePlaceholder => 'Agro Eco Farm LLC';

  @override
  String get registerErrorBusinessName => 'Enter your business name.';

  @override
  String get apiErrorBusinessNameRequired => 'Business name is required.';

  @override
  String get apiErrorEmailNotVerified =>
      'Your email isn\'t confirmed yet. Enter the code we sent you.';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get registerRoleLabel => 'Choose a profile type';

  @override
  String get registerRoleGuest => 'Guest';

  @override
  String get registerRoleProvider => 'Provider';

  @override
  String get registerNameLabel => 'First and last name';

  @override
  String get registerNamePlaceholder => 'Jovan Jovanovski';

  @override
  String get registerPhoneLabel => 'Phone';

  @override
  String get registerConfirmPasswordLabel => 'Confirm password';

  @override
  String get registerTermsPrefix => 'I agree to the ';

  @override
  String get registerTermsOfService => 'Terms of Service';

  @override
  String get registerPrivacyPolicy => 'Privacy Policy';

  @override
  String get registerTermsSuffix => ' and the User Responsibilities.';

  @override
  String get registerSubmitButton => 'SIGN UP';

  @override
  String get registerFooterPrompt => 'Already have an account? ';

  @override
  String get termsPrivacyTitle => 'Terms and policies';

  @override
  String get termsPrivacySubtitle => 'Please read before continuing';

  @override
  String get termsPrivacyTermsHeading => '1. Terms of Service';

  @override
  String get termsPrivacyTermsBody =>
      'By using the platform you agree that offers are published by providers and that the platform acts as an intermediary between the provider and the guest. Reservations are subject to the cancellation policies defined for each offer. The platform reserves the right to moderate, approve or remove content that does not comply with the community rules.\n\nUsers agree to provide accurate and up-to-date information when registering and using the services.';

  @override
  String get termsPrivacyPolicyHeading => '2. Privacy Policy';

  @override
  String get termsPrivacyPolicyBody =>
      'Personal data is processed in accordance with the applicable data protection regulations and is used solely for reservations, communication and improving the service.';

  @override
  String get termsPrivacyConsentTerms =>
      'I have read and agree to the Terms of Service.';

  @override
  String get termsPrivacyConsentPrivacy =>
      'I have read and agree to the Privacy Policy.';

  @override
  String get termsPrivacyConsentResponsibilities =>
      'I accept the user\'s responsibilities when booking and paying.';

  @override
  String get termsPrivacySubmitButton => 'ACCEPT AND CONTINUE';

  @override
  String get emailVerificationTitle => 'Verify your email';

  @override
  String get emailVerificationSentTo => 'We sent a verification code to';

  @override
  String get emailVerificationInstructions =>
      'Enter the code from the email to activate your profile and continue using the app.';

  @override
  String get emailVerificationCodeLabel => 'Verification code';

  @override
  String get emailVerificationCodePlaceholder => 'Enter the code';

  @override
  String get emailVerificationSubmitButton => 'VERIFY';

  @override
  String get emailVerificationErrorEmptyCode =>
      'Enter the code from the email.';

  @override
  String get emailVerificationSuccess =>
      'Your email is verified. Log in to continue.';

  @override
  String get emailVerificationBadge => 'NOT VERIFIED';

  @override
  String get emailVerificationResendButton => 'SEND AGAIN';

  @override
  String get emailVerificationChangeEmail => 'Change email';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profilePersonalDataHeading => 'Personal details';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profileCityLabel => 'City / Location';

  @override
  String get profileCityPlaceholder => 'Ohrid, North Macedonia';

  @override
  String get profileReservationsLabel => 'Reservations';

  @override
  String get profileSaveButton => 'Save changes';

  @override
  String get providerSubjectTypeLabel => 'Entity type';

  @override
  String get providerSubjectTypeIndividual => 'Individual';

  @override
  String get providerSubjectTypeLegal => 'Legal entity';

  @override
  String get providerLegalEntityComingSoon =>
      'Fields for legal entities will be available soon.';

  @override
  String get providerOfferInfoHeading => 'Offer information';

  @override
  String get providerOfferNameLabel => 'Offer / experience name';

  @override
  String get providerOfferNamePlaceholder => 'Guest room with breakfast';

  @override
  String get providerCategoryHeading => 'Offer category';

  @override
  String get providerCategoryAccommodation => 'Accommodation';

  @override
  String get providerCategoryGastronomy => 'Gastronomy';

  @override
  String get providerCategoryFarmParticipation => 'Hands-on farm activities';

  @override
  String get providerCategoryDirectSales => 'Direct sales';

  @override
  String get providerCategoryFarmEducation => 'Farm education';

  @override
  String get providerCategoryFarmRecreation =>
      'Recreation and relaxation on the farm';

  @override
  String get providerCategoryOffFarmTours =>
      'Tours and activities off the farm';

  @override
  String get providerLocationLabel => 'Location';

  @override
  String get providerLocationPlaceholder => 'Krushevo';

  @override
  String get providerActiveOffersLabel => 'Active offers';

  @override
  String get providerAverageRatingLabel => 'Average rating';

  @override
  String get providerNotVerifiedBadge => 'NOT VERIFIED';

  @override
  String get providerVerifiedBadge => 'VERIFIED';

  @override
  String get providerExampleName => 'Ana Trajkovska';

  @override
  String get providerSetupTitle => 'Profile setup';

  @override
  String get providerSetupSubtitle =>
      'Enter the basic details for your profile';

  @override
  String get providerAddLogoLabel => 'Add logo';

  @override
  String get providerLegalCompanyNameLabel => 'Company / business owner name';

  @override
  String get providerLegalResponsiblePersonLabel => 'Responsible person';

  @override
  String get providerLegalResponsiblePersonPlaceholder =>
      'Vladimir Zdravkovski';

  @override
  String get providerLegalEmailPlaceholder => 'For example: contact@company.mk';

  @override
  String get providerLegalBusinessDetailsHeading => 'Business details';

  @override
  String get providerLegalTaxIdLabel => 'Tax ID (EDB)';

  @override
  String get providerLegalCategoryHeading => 'Business category';

  @override
  String get providerLegalAddressLabel => 'Business address';

  @override
  String get providerLegalAddressPlaceholder => 'Brajchino, Prespa';

  @override
  String get providerAdditionalContactsHeading => 'Additional contacts';

  @override
  String get providerAdditionalContactLabel => 'Contact (phone or email)';

  @override
  String get providerAdditionalContactPlaceholder =>
      'Enter a phone number or email';

  @override
  String get providerAddContactButton => '+ Add contact';

  @override
  String get providerSaveAndContinueButton => 'Save and continue';

  @override
  String get imageSourceGallery => 'Gallery';

  @override
  String get imageSourceCamera => 'Camera';

  @override
  String get navTouristHome => 'Home';

  @override
  String get navTouristSearch => 'Search';

  @override
  String get navTouristBookings => 'Bookings';

  @override
  String get navProviderDashboard => 'Dashboard';

  @override
  String get navProviderOffers => 'Offers';

  @override
  String get navProviderCalendar => 'Calendar';

  @override
  String get navMessages => 'Messages';

  @override
  String get chatLoadFailed => 'Couldn\'t load your messages.';

  @override
  String get chatEmpty => 'You don\'t have any conversations yet.';

  @override
  String get chatMessagesLoadFailed => 'Couldn\'t load the messages.';

  @override
  String get chatNoMessages => 'No messages yet.';

  @override
  String get chatMessageDeleted => 'This message was deleted';

  @override
  String get chatMessageFailed => 'Not sent.';

  @override
  String get chatMessageNotSent => 'Not sent. Tap to try again.';

  @override
  String get chatConversationClosed => 'This conversation is closed.';

  @override
  String get chatConversationBlocked => 'This conversation is blocked.';

  @override
  String get headerTicketsTooltip => 'My tickets';

  @override
  String get headerNotificationsTooltip => 'Notifications';

  @override
  String get headerSettingsTooltip => 'Settings';

  @override
  String get detailsMessageHostTooltip => 'Message the host';

  @override
  String get detailsMessageHostFailed =>
      'We couldn\'t open the conversation. Please try again.';

  @override
  String get navProfile => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageHeading => 'App language';

  @override
  String get settingsLanguageRowLabel => 'Choose a language';

  @override
  String get settingsNotificationsSaveFailed =>
      'Your notification settings weren\'t saved. Please try again.';

  @override
  String get settingsNotificationsLabel => 'Notifications';

  @override
  String get settingsPrivacyHeading => 'Privacy and data';

  @override
  String get settingsPrivacyDescription =>
      'In line with the GDPR, you can download or delete your personal data.';

  @override
  String get settingsDownloadDataButton => 'Download my data';

  @override
  String get settingsDeleteAccountButton => 'Request account deletion';

  @override
  String get settingsLogoutButton => 'Log out';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsUnreadSuffix => 'unread notifications';

  @override
  String get notificationsLoadFailed => 'Couldn\'t load your notifications.';

  @override
  String get notificationsEmpty => 'You don\'t have any notifications.';

  @override
  String get notificationsDismissLabel => 'Remove notification';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get timeJustNow => 'now';

  @override
  String get timeMinutesSuffix => 'min';

  @override
  String get timeHoursSuffix => 'h';

  @override
  String get timeDaysSuffix => 'd';

  @override
  String get chatToday => 'Today';

  @override
  String get chatInputPlaceholder => 'Write a message...';

  @override
  String get myTicketsTitle => 'My tickets';

  @override
  String get createTicketButton => 'Create a new ticket';

  @override
  String get ticketStatusOpen => 'OPEN';

  @override
  String get ticketStatusInProgress => 'IN PROGRESS';

  @override
  String get ticketStatusResolved => 'RESOLVED';

  @override
  String get ticketStatusClosed => 'CLOSED';

  @override
  String get ticketsLoadFailed => 'Couldn\'t load your tickets.';

  @override
  String get ticketsEmpty => 'You don\'t have any tickets yet.';

  @override
  String get ticketLastChangedLabel => 'Last updated';

  @override
  String get ticketDetailsTitle => 'Ticket details';

  @override
  String get ticketDetailsLoadFailed => 'Couldn\'t load the ticket.';

  @override
  String get ticketCreatedLabel => 'Created';

  @override
  String get ticketAttachmentLabel => 'Attachment';

  @override
  String get newTicketTitle => 'New support ticket';

  @override
  String get newTicketSubtitle =>
      'Describe the problem and we\'ll get back to you soon';

  @override
  String get newTicketCategoryLabel => 'Category';

  @override
  String get newTicketTitleLabel => 'Title';

  @override
  String get newTicketTitlePlaceholder => 'E.g. Payment problem';

  @override
  String get newTicketDescriptionLabel => 'Problem description';

  @override
  String get newTicketDescriptionPlaceholder =>
      'Describe in detail what happened, when, and which listing or reservation it concerns...';

  @override
  String get newTicketAttachmentLabel => 'Attach an image or document';

  @override
  String get newTicketAttachmentOptional => '(optional)';

  @override
  String get newTicketSubmitButton => 'Send request';

  @override
  String get newTicketCategoryReservations => 'Reservations';

  @override
  String get newTicketCategoryListings => 'Listings';

  @override
  String get newTicketCategoryPayments => 'Payment';

  @override
  String get newTicketCategoryProfile => 'Profile';

  @override
  String get newTicketCategoryOther => 'Other';

  @override
  String get attachmentSourceDocument => 'Document';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardGreetingPrefix => 'Welcome, ';

  @override
  String get dashboardAddListingButton => '+ Add a new offer';

  @override
  String get dashboardListingsSummaryHeading => 'Offers overview';

  @override
  String get dashboardActiveListingsLabel => 'Active offers';

  @override
  String get dashboardPendingReviewListingsLabel => 'In review';

  @override
  String get dashboardMonthlyReservationsLabel => 'Reservations this month';

  @override
  String get dashboardNoPendingReservations =>
      'You have no requests waiting for confirmation.';

  @override
  String get dashboardConfirmedReservationsHeading => 'Confirmed reservations';

  @override
  String get rejectReservationDialogTitle =>
      'Why are you rejecting this request?';

  @override
  String get rejectReservationReasonHint => 'Reason (the guest will see it)';

  @override
  String get bookingRejectReasonRequired => 'Enter a reason for rejecting.';

  @override
  String get dashboardMarkCompletedButton => 'Completed';

  @override
  String get dashboardMarkNoShowButton => 'No-show';

  @override
  String get outcomeCompletedDialogTitle => 'Did the guest come?';

  @override
  String get outcomeNoShowDialogTitle => 'The guest didn’t show up?';

  @override
  String get outcomeDialogMessage =>
      'The outcome is final and can’t be changed.';

  @override
  String get outcomeDialogConfirm => 'Save';

  @override
  String get dashboardGuestRated => 'Guest rated';

  @override
  String get dashboardPendingReservationsHeading => 'Pending reservations';

  @override
  String get dashboardCompletedReservationsHeading => 'Completed reservations';

  @override
  String get reservationStatusPending => 'PENDING';

  @override
  String get reservationStatusAccepted => 'ACCEPTED';

  @override
  String get reservationStatusAcceptedTourist => 'CONFIRMED';

  @override
  String get reservationStatusRejected => 'REJECTED';

  @override
  String get reservationStatusCompleted => 'COMPLETED';

  @override
  String get reservationStatusCancelled => 'CANCELLED';

  @override
  String get reservationDetailsStatusLabel => 'Booking status';

  @override
  String get reservationGuestSingular => 'guest';

  @override
  String get reservationGuestsPlural => 'guests';

  @override
  String get acceptReservationButton => 'Accept';

  @override
  String get rejectReservationButton => 'Reject';

  @override
  String get rateGuestButton => 'Rate guest';

  @override
  String get offersTitle => 'My offers';

  @override
  String get offersSubtitle => 'Manage your offers and their status';

  @override
  String get offersFilterAll => 'All';

  @override
  String get offersFilterActive => 'Active';

  @override
  String get offersFilterPendingReview => 'In review';

  @override
  String get offersFilterRejected => 'Rejected';

  @override
  String get listingStatusActive => 'ACTIVE';

  @override
  String get listingStatusPendingReview => 'IN REVIEW';

  @override
  String get listingStatusRejected => 'REJECTED';

  @override
  String get listingStatusArchived => 'ARCHIVED';

  @override
  String get listingReservationsThisMonthLabel => 'reservations this month';

  @override
  String get listingSubmittedForReviewLabel => 'Submitted for review';

  @override
  String get listingRejectedReasonPrefix => 'Rejected: ';

  @override
  String get listingArchivedOnLabel => 'Archived';

  @override
  String get editListingButton => 'Edit';

  @override
  String get editAndResubmitListingButton => 'Edit and resubmit';

  @override
  String get reactivateListingButton => 'Reactivate';

  @override
  String get calendarTitle => 'Availability calendar';

  @override
  String get availabilityStatusAvailable => 'Available';

  @override
  String get availabilityStatusOccupied => 'Booked';

  @override
  String get availabilityStatusBlocked => 'Blocked';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get blockSelectedDatesButton => 'Block selected dates';

  @override
  String get unblockSelectedDatesButton => 'Unblock selected dates';

  @override
  String get wizardHeaderTitle => 'New offer';

  @override
  String get wizardStepLabel => 'Step';

  @override
  String get wizardStepOfLabel => 'of';

  @override
  String get wizardBackButton => 'Back';

  @override
  String get wizardNextButton => 'Next';

  @override
  String get wizardPublishButton => 'Publish';

  @override
  String get wizardCategoryFarmRecreation => 'Recreation and relaxation';

  @override
  String get wizardCategoryOffFarmTours => 'Off-farm tours';

  @override
  String get wizardStep1Heading => 'Tell us about your offer';

  @override
  String get wizardStep1Subtitle =>
      'Choose a category and give your offer a title.';

  @override
  String get wizardCategoryLabel => 'Category';

  @override
  String get wizardTitleLabel => 'Offer title';

  @override
  String get wizardTitlePlaceholder => 'E.g. Guest room with breakfast';

  @override
  String get wizardStep2Heading => 'Where is your offer located?';

  @override
  String get wizardStep2Subtitle =>
      'Your address will only be shared with guests after they book.';

  @override
  String get wizardLocationLabel => 'Address / settlement';

  @override
  String get wizardLocationPlaceholder => 'Brajchino, Prespa';

  @override
  String get wizardStep3Heading => 'How many guests can you host?';

  @override
  String get wizardStep3Subtitle => 'You can change this later.';

  @override
  String get wizardGuestsLabel => 'Guests';

  @override
  String get wizardRoomsLabel => 'Rooms';

  @override
  String get wizardBedsLabel => 'Beds';

  @override
  String get wizardStep4Heading => 'Tell guests what you offer';

  @override
  String get wizardStep4Subtitle => 'Select everything you offer.';

  @override
  String get wizardStep5Heading => 'Add photos';

  @override
  String get wizardStep5Subtitle =>
      'At least 5 photos are needed to publish the offer.';

  @override
  String get wizardStep6Heading => 'Describe your offer';

  @override
  String get wizardStep6Subtitle =>
      'Briefly describe what you offer and set a price.';

  @override
  String get wizardDescriptionLabel => 'Description';

  @override
  String get wizardDescriptionPlaceholder =>
      'A spacious traditional house in the heart of Prespa...';

  @override
  String get wizardPriceLabel => 'Price (per night, if it\'s accommodation)';

  @override
  String get wizardPricePlaceholder => '2,770 MKD';

  @override
  String get wizardPriceSuffix => 'MKD';

  @override
  String get wizardPricePerNightSuffix => 'MKD / night';

  @override
  String get wizardReviewHeading => 'Review';

  @override
  String get wizardReviewSubtitle =>
      'Check the details before publishing the offer.';

  @override
  String get wizardReviewTitleRow => 'Title';

  @override
  String get wizardReviewCategoryRow => 'Category';

  @override
  String get wizardReviewLocationRow => 'Location';

  @override
  String get wizardReviewCapacityRow => 'Capacity';

  @override
  String get wizardReviewAmenitiesRow => 'Amenities';

  @override
  String get wizardReviewPhotosRow => 'Photos';

  @override
  String get wizardReviewPriceRow => 'Price';

  @override
  String get wizardRoomSingular => 'room';

  @override
  String get wizardRoomsPlural => 'rooms';

  @override
  String get wizardBedSingular => 'bed';

  @override
  String get wizardBedsPlural => 'beds';

  @override
  String get wizardAmenitySingular => 'amenity';

  @override
  String get wizardAmenitiesPlural => 'amenities';

  @override
  String get wizardPhotoSingular => 'photo';

  @override
  String get wizardPhotosPlural => 'photos';

  @override
  String get wizardDiscardDialogTitle => 'Leave this offer?';

  @override
  String get wizardDiscardDialogMessage =>
      'The information you entered won\'t be saved.';

  @override
  String get wizardDiscardDialogCancel => 'Cancel';

  @override
  String get wizardDiscardDialogConfirm => 'Leave';

  @override
  String get amenityParking => 'Free parking';

  @override
  String get amenityKitchen => 'Equipped kitchen';

  @override
  String get amenityAirConditioning => 'Air conditioning';

  @override
  String get amenityTv => 'TV';

  @override
  String get amenityFireplace => 'Fireplace';

  @override
  String get amenityFarmAccess => 'Farm access';

  @override
  String get amenityHotWater => 'Hot water';

  @override
  String get amenityPetsAllowed => 'Pets allowed';

  @override
  String get offerPublishedTitle => 'Offer sent';

  @override
  String get offerPublishedHeading => 'Your offer was sent for review!';

  @override
  String get offerPublishedSubtitle =>
      'It becomes visible to guests once an administrator approves it.';

  @override
  String get offerPublishedViewOffersButton => 'View my offers';

  @override
  String get offerPublishedGoToDashboardButton => 'Go to dashboard';

  @override
  String get rateGuestTitle => 'Rate guest';

  @override
  String get rateGuestQuestion => 'How was the guest\'s stay?';

  @override
  String get rateGuestNoteLabel => 'Note (optional)';

  @override
  String get rateGuestNotePlaceholder =>
      'E.g. Great guest, left the house tidy.';

  @override
  String get rateGuestHelperText =>
      'Under the platform rules, a guest can only be rated after a completed service with an existing reservation.';

  @override
  String get submitRatingButton => 'Submit rating';

  @override
  String get ratingSavedTitle => 'Rating';

  @override
  String get ratingSavedHeading => 'Your rating is saved!';

  @override
  String get homeGreetingPrefix => 'Hi, ';

  @override
  String get homeSubtitle => 'Find your next rural experience';

  @override
  String get homeSearchPlaceholder => 'Search destinations, offers...';

  @override
  String get homeCategoriesHeading => 'Categories';

  @override
  String get homeCategoriesLoadFailed => 'Couldn\'t load categories.';

  @override
  String get retryButton => 'Try again';

  @override
  String get homeRecommendedHeading => 'Recommended for you';

  @override
  String get homePricePrefix => 'from ';

  @override
  String get filtersSheetTitle => 'Filters';

  @override
  String get filtersKeywordLabel => 'Keyword';

  @override
  String get filtersKeywordPlaceholder => 'E.g. house with a pool';

  @override
  String get filtersLocationLabel => 'Location';

  @override
  String get filtersAllLocationsOption => 'All locations';

  @override
  String get filtersPriceRangeLabel => 'Price range';

  @override
  String get filtersPriceRangeUnit => 'MKD';

  @override
  String get filtersDateLabel => 'Dates of stay';

  @override
  String get filtersDatePlaceholder => 'Choose dates';

  @override
  String get filtersRatingLabel => 'Rating';

  @override
  String get filtersRatingAllOption => 'All';

  @override
  String get filtersGuestCountLabel => 'Guests';

  @override
  String get filtersGuestsTotalLabel => 'Total guests';

  @override
  String get filtersGuestsChildrenLabel => 'Of them children';

  @override
  String filtersGuestsAdults(int count) {
    return 'Adults: $count';
  }

  @override
  String get filtersStepperDecrease => 'Decrease';

  @override
  String get filtersStepperIncrease => 'Increase';

  @override
  String get filtersAmenityHeading => 'Amenities';

  @override
  String get filtersAmenitiesLoadFailed => 'Couldn\'t load amenities.';

  @override
  String get filtersClearButton => 'Clear filters';

  @override
  String get filtersShowResultsButton => 'Show results';

  @override
  String get resultsTitle => 'Results';

  @override
  String get resultsFiltersChipLabel => 'Filters';

  @override
  String get resultsRatingChipLabel => 'Rating 4+';

  @override
  String get resultsPriceChipLabel => 'Price';

  @override
  String get resultsCountSuffix => 'offers';

  @override
  String get resultsCountLocationPrefix => 'in';

  @override
  String get resultsSortLabel => 'Sorted by relevance';

  @override
  String get resultsMapButtonLabel => 'Map';

  @override
  String get mapViewTitle => 'Map';

  @override
  String get resultsShowDetailsButton => 'Show details';

  @override
  String get resultsReservationsSuffix => 'reservations';

  @override
  String get resultsPricePerNightSuffix => 'MKD/night';

  @override
  String get detailsTitle => 'Details';

  @override
  String get detailsReviewAnonymousAuthor => 'Guest';

  @override
  String get detailsHostPrefix => 'Host: ';

  @override
  String get detailsHostSincePrefix => 'Here since ';

  @override
  String get detailsAboutHeading => 'About this offer';

  @override
  String get detailsAmenitiesHeading => 'What\'s included?';

  @override
  String get detailsLocationHeading => 'Where is it?';

  @override
  String get detailsReserveButton => 'Book';

  @override
  String get listingsLoadFailed => 'Couldn\'t load offers.';

  @override
  String get listingDetailsLoadFailed => 'Couldn\'t load this offer.';

  @override
  String get listingPricesPerItem => 'Prices per selected item';

  @override
  String get listingNoRatingsYet => 'No ratings yet';

  @override
  String get listingReviewsSuffix => 'reviews';

  @override
  String get listingPerPersonSuffix => 'per person';

  @override
  String get detailsItemsHeading => 'Options and prices';

  @override
  String get resultsEmpty => 'No offers match these filters.';

  @override
  String get resultsLoadMore => 'Show more';

  @override
  String get reservationFlowTitle => 'Reservation';

  @override
  String get bookingDatesUnavailableError =>
      'The selected dates aren\'t available for this offer.';

  @override
  String get bookingNoOpenNights => 'This offer has no open nights right now.';

  @override
  String get bookingPriceHint => 'Pick dates to see the price.';

  @override
  String get bookingQuoteChanged =>
      'The price or terms changed. Check the new price and book again.';

  @override
  String get bookingCancellationHeading => 'Cancellation';

  @override
  String bookingRefundBeforeStart(int percent, int hours) {
    return '$percent% refund if you cancel at least $hours h before the start';
  }

  @override
  String bookingRefundUntilStart(int percent) {
    return '$percent% refund if you cancel before the start';
  }

  @override
  String get bookingNoRefund => 'No refund if you cancel';

  @override
  String get bookingRequestSentHeading =>
      'Your reservation request has been sent!';

  @override
  String get bookingRequestSentSubtitle =>
      'You\'ll get an email as soon as the provider confirms your reservation.';

  @override
  String get tripDetailsHeading => 'Stay details';

  @override
  String get checkInLabel => 'Check-in';

  @override
  String get checkOutLabel => 'Check-out';

  @override
  String get paymentDetailsHeading => 'Payment details';

  @override
  String get serviceFeeLabel => 'Service fee';

  @override
  String get totalLabel => 'Total';

  @override
  String get bookingDetailsHeading => 'Booking details';

  @override
  String get reservationDateLabel => 'Date';

  @override
  String get reservationTimeLabel => 'Time';

  @override
  String get cancelReservationButton => 'Cancel booking';

  @override
  String cancelReservationDeadline(String deadline) {
    return 'You can cancel until $deadline.';
  }

  @override
  String get cancelReservationDialogTitle => 'Cancel this booking?';

  @override
  String get cancelReservationDialogMessage => 'This can\'t be undone.';

  @override
  String get cancelReservationReasonHint => 'Reason (optional)';

  @override
  String get cancelReservationDialogKeep => 'Keep booking';

  @override
  String get reservationCancelledMessage => 'Your booking was cancelled.';

  @override
  String get reservationNumberLabel => 'Reservation number';

  @override
  String get nightSingular => 'night';

  @override
  String get nightsPlural => 'nights';

  @override
  String get viewMyReservationsButton => 'View my reservations';

  @override
  String get backToHomeButton => 'Back to home';

  @override
  String get myReservationsTitle => 'My reservations';

  @override
  String get upcomingTabLabel => 'Upcoming';

  @override
  String get pastTabLabel => 'Past';

  @override
  String get myReservationsDetailsButton => 'View details';

  @override
  String get leaveReviewButton => 'Leave a review';

  @override
  String get myReservationsEmptyUpcoming => 'No upcoming reservations.';

  @override
  String get myReservationsEmptyPast => 'No past reservations.';

  @override
  String get myReservationsLoadFailed => 'Couldn\'t load your bookings.';

  @override
  String get reservationLoadFailed => 'Couldn\'t load this booking.';

  @override
  String get leaveReviewQuestion => 'How was your stay?';

  @override
  String get leaveReviewTextLabel => 'Your review';

  @override
  String get leaveReviewTextPlaceholder =>
      'Share your experience with future guests...';

  @override
  String get leaveReviewDisclaimer =>
      'You can only leave a review after a valid completed reservation, through the mobile or web app.';

  @override
  String get submitReviewButton => 'Submit review';

  @override
  String get reviewSubmittedTitle => 'Review';

  @override
  String get reviewSubmittedHeading => 'Thank you for your review!';

  @override
  String get backToReservationsButton => 'Back to reservations';

  @override
  String get welcomeToApp => 'Welcome to AgroEkoTurizam';

  @override
  String get whoAreYou => 'Who are you?';

  @override
  String get chooseProfile => 'Choose your profile type';

  @override
  String get tourist => 'Tourist';

  @override
  String get touristDescription => 'Search and book unique experiences';

  @override
  String get owner => 'Property/service owner';

  @override
  String get ownerDescription => 'List and manage your offers';

  @override
  String get continueText => 'CONTINUE';

  @override
  String get alreadyAccount => 'Already have an account? Log in';

  @override
  String get routeNotFoundTitle => 'Page not found';

  @override
  String get routeNotFoundMessage =>
      'This page doesn\'t exist or is no longer available.';

  @override
  String get routeNotFoundButton => 'GO TO START';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get bookingMessageHostButton => 'Message the host';

  @override
  String get bookingMessageGuestButton => 'Message the guest';

  @override
  String get chatConfirmedBookingRequired =>
      'You can message the host once you have a confirmed booking with them.';

  @override
  String get reviewAwaitingModeration =>
      'Your review will be published once a moderator has checked it.';

  @override
  String get listingStatusDraft => 'DRAFT';

  @override
  String get listingDraftInfo => 'Not sent for review yet.';

  @override
  String get offersEmpty => 'You don’t have any offers yet.';

  @override
  String get settingsExportDialogTitle => 'Download your data?';

  @override
  String get settingsExportDialogMessage =>
      'We\'ll prepare a ZIP file with your personal data. You can then save it or share it.';

  @override
  String get settingsExportDialogConfirm => 'Download';

  @override
  String get settingsExportPreparing => 'Preparing your data…';

  @override
  String get settingsExportFailed =>
      'Your data couldn\'t be downloaded. Please try again.';

  @override
  String get settingsDeleteDialogTitle => 'Delete account';

  @override
  String get settingsDeleteDialogWarning =>
      'Your personal data is anonymised and the account is closed for good. First cancel or finish any bookings that are pending or confirmed. This can\'t be undone.';

  @override
  String get settingsDeleteDialogEmailLabel => 'Enter your email to confirm';

  @override
  String get settingsDeleteDialogPasswordLabel => 'Current password';

  @override
  String get settingsDeleteDialogConfirm => 'Delete for good';

  @override
  String get settingsDeleteFailed => 'The account wasn\'t deleted.';

  @override
  String get settingsAccountDeleted => 'Your account has been deleted.';

  @override
  String get accountDeleteActiveBookings =>
      'Before deleting, cancel or finish all bookings and product orders that are pending or confirmed.';

  @override
  String get accountDeleteConfirmationInvalid =>
      'Enter the account\'s email exactly.';

  @override
  String get accountDeletePasswordInvalid => 'The password isn\'t correct.';

  @override
  String get accountDeleteFailed =>
      'The account couldn\'t be deleted safely. Nothing was changed. Try again or contact support.';

  @override
  String get accountDeletionNotConfigured =>
      'Account deletion is switched off for now. Please contact support.';

  @override
  String get accountSelfDeleteForbidden =>
      'Admin accounts are deleted by an administrator.';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileSaveFailed =>
      'The profile wasn\'t saved. Please try again.';

  @override
  String get newTicketCategoryReviews => 'Reviews';

  @override
  String get newTicketCategoryTechnical => 'Technical problem';

  @override
  String get newTicketLengthHint =>
      'The title needs at least 4 characters and the description at least 10.';

  @override
  String get newTicketSending => 'Sending…';

  @override
  String get newTicketSent => 'Your ticket was sent.';

  @override
  String get newTicketFailed => 'The ticket wasn\'t sent. Please try again.';

  @override
  String get newTicketAttachmentFailed =>
      'The attachment couldn\'t be uploaded. Try again or remove it.';

  @override
  String get providerInReviewBadge => 'IN REVIEW';

  @override
  String get providerRejectedBadge => 'REJECTED';

  @override
  String get providerProfileCompanyNameRequired =>
      'The company name is required.';

  @override
  String get providerProfileResponsiblePersonRequired =>
      'The name (responsible person) is required.';

  @override
  String get providerProfilePhoneInvalid =>
      'Enter the phone in international format, e.g. +38970111222.';

  @override
  String get providerProfileEmailInvalid => 'Enter a valid contact email.';

  @override
  String get providerProfileNotLoaded =>
      'The profile hasn\'t loaded yet. Please try again.';

  @override
  String get providerProfileLogoFailed =>
      'The profile was saved, but the logo couldn\'t be uploaded.';

  @override
  String get providerProfileChangeRequested =>
      'Change request sent. The changes apply once an admin approves them.';

  @override
  String get providerProfileSubmitted => 'The profile was sent for review.';

  @override
  String get providerProfileSubmitFailed =>
      'The profile wasn\'t sent. Please try again.';

  @override
  String get providerProfileApprovedNote =>
      'Your profile is approved. Changes are sent to an admin as a change request.';

  @override
  String get providerProfileSubmittedNote =>
      'Your profile is waiting for an admin\'s review and can\'t be changed until then.';

  @override
  String get providerProfileRejectedNote =>
      'Your profile was rejected. Fix it and send it again.';

  @override
  String get providerProfileLockedNote =>
      'Your profile is suspended or blocked and can\'t be changed.';

  @override
  String get providerProfileRequestChange => 'Request a change';

  @override
  String get providerProfileSubmitButton => 'Send for review';

  @override
  String get providerProfileSubmitTitle => 'Send your profile for review?';

  @override
  String get providerProfileSubmitMessage =>
      'An admin will review your profile. It can\'t be changed while the review is in progress.';

  @override
  String get providerProfileSubmitNote => 'Message to the admin (optional)';

  @override
  String get providerProfileSubmitNoteRequired =>
      'What was fixed since the rejection?';

  @override
  String get providerProfileNotEditable =>
      'The profile can\'t be changed right now.';

  @override
  String get providerProfileMkTranslationRequired =>
      'The profile needs a Macedonian description.';

  @override
  String get providerProfileNotFound => 'The provider profile wasn\'t found.';

  @override
  String get providerProfileChangePending =>
      'You already have a change request waiting for approval.';

  @override
  String get providerProfileChangeNotAllowed =>
      'A change request can only be sent for an approved profile.';

  @override
  String get calendarSaved => 'The calendar was saved.';

  @override
  String get calendarSaveFailed =>
      'The calendar wasn\'t saved. Please try again.';

  @override
  String get calendarLoadFailed => 'The calendar couldn\'t be loaded.';

  @override
  String get calendarNoListings =>
      'You have no offers yet. Add an offer to manage its availability.';

  @override
  String get calendarNoItems =>
      'This offer has no items with their own calendar.';

  @override
  String get calendarExperienceNote =>
      'Experience time slots are managed on the website.';

  @override
  String get calendarSuspendedNote => 'A suspended offer is read-only.';

  @override
  String get calendarItemFallback => 'Item';

  @override
  String get wizardPublishFailed =>
      'The offer wasn\'t published. Please try again.';

  @override
  String get wizardPublishSavedAsDraft =>
      'It\'s saved as a draft; \"Try again\" carries on where it stopped.';

  @override
  String get wizardPublishRetry => 'Try again';

  @override
  String get wizardPublishingSaving => 'Saving…';

  @override
  String get wizardPublishingPhotos => 'Uploading photos…';

  @override
  String get wizardPublishingSubmit => 'Sending…';

  @override
  String get wizardTitleTooLong => 'The title can have at most 160 characters.';

  @override
  String get wizardDescriptionTooLong =>
      'The description can have at most 4000 characters.';

  @override
  String get wizardRegionLabel => 'Region';

  @override
  String get wizardMunicipalityLabel => 'Municipality';

  @override
  String get wizardSettlementLabel => 'Settlement';

  @override
  String get wizardChooseHint => 'Choose';

  @override
  String get wizardLoadingHint => 'Loading…';

  @override
  String get wizardSettlementHint => 'Optional';

  @override
  String get wizardAddressLabel => 'Address';

  @override
  String get wizardAddressPlaceholder => 'Street and number';

  @override
  String get wizardMapNote =>
      'On the map the offer is shown at the centre of the settlement (or municipality). You can move the exact point on the website.';

  @override
  String get wizardPropertyTypeLabel => 'Property type';

  @override
  String get wizardPhotosLimitNote =>
      'At most 11 photos; the first is the cover.';

  @override
  String get wizardTermsHeading => 'Cancellation terms';

  @override
  String get wizardTermsSubtitle =>
      'Until when a guest can cancel and how much you refund.';

  @override
  String get wizardRefundDaysLabel => 'Refund until (days before arrival)';

  @override
  String get wizardRefundDaysPlaceholder => 'e.g. 7';

  @override
  String get wizardRefundDaysInvalid =>
      'Enter a whole number of days from 0 to 365.';

  @override
  String get wizardRefundPercentLabel => 'Refund (%)';

  @override
  String get wizardRefundPercentPlaceholder => 'e.g. 100';

  @override
  String get wizardRefundPercentInvalid =>
      'Enter a percentage from 0 to 100 with at most two decimals.';

  @override
  String get wizardTermsSentence =>
      'The guest gets a %percent% % refund when cancelling at least %days% days before arrival. After that there\'s no refund.';

  @override
  String get wizardReviewTermsRow => 'Cancellation';

  @override
  String get wizardReviewSubmitSubtitle =>
      'Check the details. \"Publish\" sends the offer for review; it becomes visible once it\'s approved.';

  @override
  String get wizardLookupFailed =>
      'Couldn\'t be loaded. Close and open this step again.';

  @override
  String get apiErrorListingVersionConflict =>
      'The offer was changed elsewhere. Open it again and try once more.';

  @override
  String get wizardKindLabel => 'What do you offer?';

  @override
  String get wizardKindAccommodation => 'Accommodation';

  @override
  String get wizardKindExperience => 'Experience';

  @override
  String get wizardExperienceHeading => 'About the experience';

  @override
  String get wizardExperienceSubtitle =>
      'How many guests it takes, how long it lasts and how far ahead guests must book.';

  @override
  String get wizardExperienceCapacityLabel => 'Most guests per slot';

  @override
  String get wizardMinimumGuestsLabel => 'Fewest guests';

  @override
  String get wizardMinimumGuestsTooHigh =>
      'The fewest guests can\'t be more than the most guests.';

  @override
  String get wizardDurationLabel => 'Duration';

  @override
  String get wizardNoticeLabel => 'Notice needed';

  @override
  String get wizardHoursShort => 'h';

  @override
  String get wizardMinutesShort => 'min';

  @override
  String get wizardSlotsHeading => 'Time slots';

  @override
  String get wizardSlotsSubtitle =>
      'When the experience takes place. Each slot lasts %duration%. Add at least one.';

  @override
  String get wizardAddSlot => '+ Add a slot';

  @override
  String get wizardRemoveSlot => 'Remove slot';

  @override
  String get wizardSlotInPast => 'The slot must be in the future.';

  @override
  String get wizardPricingLabel => 'How it\'s priced';

  @override
  String get wizardPricingPerPerson => 'Per person';

  @override
  String get wizardPricingPerSlot => 'Per slot';

  @override
  String get wizardExperiencePriceLabel => 'Price (MKD, 0 means free)';

  @override
  String get wizardPricePerPersonSuffix => '/ person';

  @override
  String get wizardPricePerSlotSuffix => '/ slot';

  @override
  String get wizardReviewSlotsRow => 'Time slots';

  @override
  String get wizardPublishingSlots => 'Saving the time slots…';

  @override
  String get providerCancelRefundNote =>
      'The guest has already paid, so they will get a refund.';

  @override
  String get providerBookingCancelledMessage =>
      'The booking has been cancelled.';

  @override
  String get reviewFromGuestHeading => 'Guest\'s review';

  @override
  String get reviewReplyYourAnswer => 'Your reply';

  @override
  String get reviewReplyButton => 'Reply';

  @override
  String get reviewReplyEditButton => 'Edit reply';

  @override
  String get reviewReplyDialogTitle => 'Reply to the review';

  @override
  String get reviewReplyHint => 'Your reply will be public once approved';

  @override
  String get reviewReplySend => 'Send';

  @override
  String get reviewReplySentMessage => 'Your reply was sent for approval.';

  @override
  String get reviewReplyStatusPending => 'awaiting approval';

  @override
  String get reviewReplyStatusApproved => 'published';

  @override
  String get reviewReplyStatusRejected => 'rejected';

  @override
  String get chatOlderMessagesButton => 'Show older messages';

  @override
  String get chatOlderMessagesFailed => 'Older messages couldn\'t be loaded.';
}
