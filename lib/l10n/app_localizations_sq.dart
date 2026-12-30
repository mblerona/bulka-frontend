// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Albanian (`sq`).
class AppLocalizationsSq extends AppLocalizations {
  AppLocalizationsSq([String locale = 'sq']) : super(locale);

  @override
  String get splashTitle => 'Agro Eko Turizëm';

  @override
  String get splashSubtitle => 'Zbuloni bukurinë e turizmit rural në Maqedoni';

  @override
  String get chooseLanguage => 'Zgjidhni gjuhën';

  @override
  String get continueButton => 'Vazhdo';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailPlaceholder => 'emailijuaj@example.com';

  @override
  String get passwordLabel => 'Fjalëkalimi';

  @override
  String get backToLoginAction => 'Kyçuni';

  @override
  String get loginTitle => 'Kyçja';

  @override
  String get loginWelcomeBack => 'Mirë se u kthyet!';

  @override
  String get loginWelcomeBackSubtitle => 'Kyçuni në llogarinë tuaj';

  @override
  String get loginForgotPassword => 'Keni harruar fjalëkalimin?';

  @override
  String get loginSubmitButton => 'KYÇU';

  @override
  String get loginGoogleButton => 'VAZHDO ME GOOGLE';

  @override
  String get loginFooterPrompt => 'Nuk keni llogari? ';

  @override
  String get loginFooterAction => 'Regjistrohuni';

  @override
  String get loginErrorEmptyFields => 'Shkruani email-in dhe fjalëkalimin.';

  @override
  String get loginErrorInvalidCredentials =>
      'Email-i ose fjalëkalimi është i pasaktë.';

  @override
  String get loginErrorTwoFactorUnsupported =>
      'Kjo llogari ka të aktivizuar vërtetimin me dy faktorë, i cili ende nuk mbështetet nga aplikacioni.';

  @override
  String get loginErrorUnsupportedAccount =>
      'Aplikacioni është vetëm për turistë dhe ofrues. Kjo llogari nuk mund të përdoret këtu.';

  @override
  String get registerErrorFullName => 'Shkruani emrin dhe mbiemrin.';

  @override
  String get registerErrorEmail => 'Shkruani një email të vlefshëm.';

  @override
  String get registerErrorPhone =>
      'Shkruani numrin e telefonit në formatin ndërkombëtar, p.sh. +389 70 123 456.';

  @override
  String get registerErrorPasswordRules =>
      'Fjalëkalimi duhet të ketë të paktën 8 karaktere, një shkronjë të madhe, një numër dhe një karakter special.';

  @override
  String get registerErrorPasswordMismatch => 'Fjalëkalimet nuk përputhen.';

  @override
  String get emailVerificationResent =>
      'Ju dërguam një email të ri për verifikim.';

  @override
  String get apiErrorEmailRequired => 'Email-i është i detyrueshëm.';

  @override
  String get apiErrorFirstNameRequired => 'Emri është i detyrueshëm.';

  @override
  String get apiErrorLastNameRequired => 'Mbiemri është i detyrueshëm.';

  @override
  String get apiErrorPhoneRequired => 'Numri i telefonit është i detyrueshëm.';

  @override
  String get apiErrorPasswordRequired => 'Fjalëkalimi është i detyrueshëm.';

  @override
  String get apiErrorCodeRequired => 'Kodi i verifikimit është i detyrueshëm.';

  @override
  String get apiErrorTermsRequired => 'Duhet të pranoni Kushtet e përdorimit.';

  @override
  String get apiErrorPrivacyRequired =>
      'Duhet të pranoni Politikën e privatësisë.';

  @override
  String get apiErrorPasswordTooShort =>
      'Fjalëkalimi duhet të ketë të paktën 8 karaktere.';

  @override
  String get apiErrorPasswordNeedsUppercase =>
      'Fjalëkalimi duhet të përmbajë një shkronjë të madhe.';

  @override
  String get apiErrorPasswordNeedsLowercase =>
      'Fjalëkalimi duhet të përmbajë një shkronjë të vogël.';

  @override
  String get apiErrorPasswordNeedsDigit =>
      'Fjalëkalimi duhet të përmbajë një numër.';

  @override
  String get apiErrorPasswordNeedsSpecial =>
      'Fjalëkalimi duhet të përmbajë një karakter special.';

  @override
  String get apiErrorVerificationCodeInvalid =>
      'Kodi i verifikimit nuk është i saktë. Kontrolloni email-in dhe provoni përsëri.';

  @override
  String get apiErrorInvalidInput =>
      'Disa nga të dhënat që keni futur nuk janë të sakta. Kontrollojini dhe provoni përsëri.';

  @override
  String get apiErrorNetwork =>
      'Nuk ka lidhje me internetin. Kontrolloni lidhjen dhe provoni përsëri.';

  @override
  String get apiErrorTimeout => 'Serveri nuk përgjigjet. Provoni përsëri.';

  @override
  String get apiErrorUnauthorized => 'Seanca ka skaduar. Kyçuni përsëri.';

  @override
  String get apiErrorServer => 'Ndodhi një gabim në server. Provoni më vonë.';

  @override
  String get apiErrorUnknown => 'Ndodhi një gabim i papritur. Provoni përsëri.';

  @override
  String get forgotPasswordTitle => 'Fjalëkalim i harruar';

  @override
  String get forgotPasswordHeading => 'Rivendosni fjalëkalimin';

  @override
  String get forgotPasswordSubheading =>
      'Shkruani email-in tuaj dhe do t\'ju dërgojmë një kod për rivendosjen e fjalëkalimit.';

  @override
  String get forgotPasswordSubmitButton => 'DËRGO KODIN';

  @override
  String get forgotPasswordSpamNote =>
      'Nëse nuk ju ka ardhur email-i, kontrolloni dosjen e spam-it.';

  @override
  String get forgotPasswordFooterPrompt => 'E kujtuat fjalëkalimin? ';

  @override
  String get resetPasswordTitle => 'Fjalëkalim i ri';

  @override
  String get resetPasswordHeading => 'Shkruani një fjalëkalim të ri';

  @override
  String get resetPasswordSubheading =>
      'Shkruani kodin që ju dërguam me email dhe zgjidhni një fjalëkalim të ri.';

  @override
  String get resetPasswordCodeLabel => 'Kodi i rivendosjes';

  @override
  String get resetPasswordCodePlaceholder => 'Shkruani kodin nga email-i';

  @override
  String get resetPasswordNewPasswordLabel => 'Fjalëkalimi i ri';

  @override
  String get resetPasswordSubmitButton => 'RIVENDOS FJALËKALIMIN';

  @override
  String get resetPasswordSuccess =>
      'Fjalëkalimi u ndryshua. Ju lutemi kyçuni.';

  @override
  String get registerBusinessNameLabel => 'Emri i biznesit';

  @override
  String get registerBusinessNamePlaceholder => 'Agro Eko Ferma SHPK';

  @override
  String get registerErrorBusinessName => 'Shkruani emrin e biznesit.';

  @override
  String get apiErrorBusinessNameRequired =>
      'Emri i biznesit është i detyrueshëm.';

  @override
  String get apiErrorEmailNotVerified =>
      'Email-i juaj ende nuk është konfirmuar. Shkruani kodin që ju dërguam.';

  @override
  String get registerTitle => 'Regjistrimi';

  @override
  String get registerRoleLabel => 'Zgjidhni llojin e profilit';

  @override
  String get registerRoleGuest => 'Mysafir';

  @override
  String get registerRoleProvider => 'Ofrues';

  @override
  String get registerNameLabel => 'Emri dhe mbiemri';

  @override
  String get registerNamePlaceholder => 'Jovan Jovanovski';

  @override
  String get registerPhoneLabel => 'Telefoni';

  @override
  String get registerConfirmPasswordLabel => 'Konfirmo fjalëkalimin';

  @override
  String get registerTermsPrefix => 'Pajtohem me ';

  @override
  String get registerTermsOfService => 'Kushtet e përdorimit';

  @override
  String get registerPrivacyPolicy => 'Politikën e privatësisë';

  @override
  String get registerTermsSuffix => ' dhe Përgjegjësitë e përdoruesit.';

  @override
  String get registerSubmitButton => 'REGJISTROHU';

  @override
  String get registerFooterPrompt => 'Keni tashmë llogari? ';

  @override
  String get termsPrivacyTitle => 'Kushtet dhe rregullat';

  @override
  String get termsPrivacySubtitle => 'Ju lutemi lexoni para se të vazhdoni';

  @override
  String get termsPrivacyTermsHeading => '1. Kushtet e përdorimit';

  @override
  String get termsPrivacyTermsBody =>
      'Duke përdorur platformën, pajtoheni që ofertat publikohen nga ofruesit dhe që platforma vepron si ndërmjetëse midis ofruesit dhe mysafirit. Rezervimet u nënshtrohen politikave të anulimit të përcaktuara për secilën ofertë. Platforma rezervon të drejtën të moderojë, miratojë ose heqë përmbajtje që nuk është në përputhje me rregullat e komunitetit.\n\nPërdoruesit detyrohen të japin të dhëna të sakta dhe të përditësuara gjatë regjistrimit dhe përdorimit të shërbimeve.';

  @override
  String get termsPrivacyPolicyHeading => '2. Politika e privatësisë';

  @override
  String get termsPrivacyPolicyBody =>
      'Të dhënat personale përpunohen në përputhje me rregulloret në fuqi për mbrojtjen e të dhënave personale dhe përdoren vetëm për rezervime, komunikim dhe përmirësimin e shërbimit.';

  @override
  String get termsPrivacyConsentTerms =>
      'I kam lexuar dhe pajtohem me Kushtet e përdorimit.';

  @override
  String get termsPrivacyConsentPrivacy =>
      'E kam lexuar dhe pajtohem me Politikën e privatësisë.';

  @override
  String get termsPrivacyConsentResponsibilities =>
      'I pranoj përgjegjësitë e përdoruesit gjatë rezervimit dhe pagesës.';

  @override
  String get termsPrivacySubmitButton => 'PRANO DHE VAZHDO';

  @override
  String get emailVerificationTitle => 'Verifikoni email-in tuaj';

  @override
  String get emailVerificationSentTo => 'Dërguam një kod verifikimi te';

  @override
  String get emailVerificationInstructions =>
      'Shkruani kodin nga email-i për të aktivizuar profilin dhe për të vazhduar përdorimin e aplikacionit.';

  @override
  String get emailVerificationCodeLabel => 'Kodi i verifikimit';

  @override
  String get emailVerificationCodePlaceholder => 'Shkruani kodin';

  @override
  String get emailVerificationSubmitButton => 'VERIFIKO';

  @override
  String get emailVerificationErrorEmptyCode => 'Shkruani kodin nga email-i.';

  @override
  String get emailVerificationSuccess =>
      'Email-i u verifikua. Kyçuni për të vazhduar.';

  @override
  String get emailVerificationBadge => 'I PAVERIFIKUAR';

  @override
  String get emailVerificationResendButton => 'DËRGO PËRSËRI';

  @override
  String get emailVerificationChangeEmail => 'Ndrysho email-in';

  @override
  String get profileTitle => 'Profili im';

  @override
  String get profilePersonalDataHeading => 'Të dhënat personale';

  @override
  String get profilePhoneLabel => 'Numri i telefonit';

  @override
  String get profileCityLabel => 'Qyteti / Vendndodhja';

  @override
  String get profileCityPlaceholder => 'Ohër, Maqedonia e Veriut';

  @override
  String get profileReservationsLabel => 'Rezervime';

  @override
  String get profileSaveButton => 'Ruaj ndryshimet';

  @override
  String get providerSubjectTypeLabel => 'Lloji i subjektit';

  @override
  String get providerSubjectTypeIndividual => 'Person fizik';

  @override
  String get providerSubjectTypeLegal => 'Person juridik';

  @override
  String get providerLegalEntityComingSoon =>
      'Fushat për personat juridikë do të jenë të disponueshme së shpejti.';

  @override
  String get providerOfferInfoHeading => 'Informacione për ofertën';

  @override
  String get providerOfferNameLabel => 'Emri i ofertës / përvojës';

  @override
  String get providerOfferNamePlaceholder => 'Dhomë mysafirësh me mëngjes';

  @override
  String get providerCategoryHeading => 'Kategoria e ofertës';

  @override
  String get providerCategoryAccommodation => 'Akomodim';

  @override
  String get providerCategoryGastronomy => 'Gastronomi';

  @override
  String get providerCategoryFarmParticipation => 'Pjesëmarrje aktive në fermë';

  @override
  String get providerCategoryDirectSales => 'Shitje direkte';

  @override
  String get providerCategoryFarmEducation => 'Edukim në fermë';

  @override
  String get providerCategoryFarmRecreation =>
      'Rekreacion dhe relaksim në fermë';

  @override
  String get providerCategoryOffFarmTours =>
      'Ture dhe aktivitete jashtë fermës';

  @override
  String get providerLocationLabel => 'Vendndodhja';

  @override
  String get providerLocationPlaceholder => 'Krushevë';

  @override
  String get providerActiveOffersLabel => 'Oferta aktive';

  @override
  String get providerAverageRatingLabel => 'Vlerësimi mesatar';

  @override
  String get providerNotVerifiedBadge => 'I PAVERIFIKUAR';

  @override
  String get providerVerifiedBadge => 'I VERIFIKUAR';

  @override
  String get providerExampleName => 'Ana Trajkovska';

  @override
  String get providerSetupTitle => 'Konfigurimi i profilit';

  @override
  String get providerSetupSubtitle =>
      'Shkruani të dhënat bazë për profilin tuaj';

  @override
  String get providerAddLogoLabel => 'Shto logo';

  @override
  String get providerLegalCompanyNameLabel =>
      'Emri i kompanisë / bartësit të veprimtarisë';

  @override
  String get providerLegalResponsiblePersonLabel => 'Personi përgjegjës';

  @override
  String get providerLegalResponsiblePersonPlaceholder =>
      'Vladimir Zdravkovski';

  @override
  String get providerLegalEmailPlaceholder =>
      'Për shembull: kontakt@company.mk';

  @override
  String get providerLegalBusinessDetailsHeading => 'Të dhënat e biznesit';

  @override
  String get providerLegalTaxIdLabel => 'NUT / Numri tatimor';

  @override
  String get providerLegalCategoryHeading => 'Kategoria e veprimtarisë';

  @override
  String get providerLegalAddressLabel => 'Adresa e biznesit';

  @override
  String get providerLegalAddressPlaceholder => 'Brajçinë, Prespë';

  @override
  String get providerAdditionalContactsHeading => 'Kontakte shtesë';

  @override
  String get providerAdditionalContactLabel => 'Kontakti (telefon ose email)';

  @override
  String get providerAdditionalContactPlaceholder =>
      'Shkruani telefon ose email';

  @override
  String get providerAddContactButton => '+ Shto kontakt';

  @override
  String get providerSaveAndContinueButton => 'Ruaj dhe vazhdo';

  @override
  String get imageSourceGallery => 'Galeria';

  @override
  String get imageSourceCamera => 'Kamera';

  @override
  String get navTouristHome => 'Ballina';

  @override
  String get navTouristSearch => 'Kërko';

  @override
  String get navTouristBookings => 'Rezervimet';

  @override
  String get navProviderDashboard => 'Paneli';

  @override
  String get navProviderOffers => 'Ofertat';

  @override
  String get navProviderCalendar => 'Kalendari';

  @override
  String get navMessages => 'Mesazhet';

  @override
  String get chatLoadFailed => 'Mesazhet nuk mund të ngarkoheshin.';

  @override
  String get chatEmpty => 'Ende nuk keni biseda.';

  @override
  String get chatMessagesLoadFailed => 'Mesazhet nuk mund të ngarkoheshin.';

  @override
  String get chatNoMessages => 'Ende nuk ka mesazhe.';

  @override
  String get chatMessageDeleted => 'Ky mesazh është fshirë';

  @override
  String get chatMessageFailed => 'Nuk u dërgua.';

  @override
  String get chatMessageNotSent =>
      'Nuk u dërgua. Prekni për ta provuar sërish.';

  @override
  String get chatConversationClosed => 'Kjo bisedë është e mbyllur.';

  @override
  String get chatConversationBlocked => 'Kjo bisedë është e bllokuar.';

  @override
  String get headerTicketsTooltip => 'Tiketat e mia';

  @override
  String get headerNotificationsTooltip => 'Njoftimet';

  @override
  String get headerSettingsTooltip => 'Cilësimet';

  @override
  String get detailsMessageHostTooltip => 'Shkruaji mikpritësit';

  @override
  String get detailsMessageHostFailed =>
      'Nuk arritëm ta hapim bisedën. Ju lutemi provoni përsëri.';

  @override
  String get navProfile => 'Profili';

  @override
  String get settingsTitle => 'Cilësimet';

  @override
  String get settingsLanguageHeading => 'Gjuha e aplikacionit';

  @override
  String get settingsLanguageRowLabel => 'Zgjidhni gjuhën';

  @override
  String get settingsNotificationsSaveFailed =>
      'Cilësimet e njoftimeve nuk u ruajtën. Provoni përsëri.';

  @override
  String get settingsNotificationsLabel => 'Njoftimet';

  @override
  String get settingsPrivacyHeading => 'Privatësia dhe të dhënat';

  @override
  String get settingsPrivacyDescription =>
      'Në përputhje me GDPR-në, mund t\'i shkarkoni ose fshini të dhënat tuaja personale.';

  @override
  String get settingsDownloadDataButton => 'Shkarko të dhënat e mia';

  @override
  String get settingsDeleteAccountButton => 'Kërko fshirjen e llogarisë';

  @override
  String get settingsLogoutButton => 'Çkyçu';

  @override
  String get notificationsTitle => 'Njoftimet';

  @override
  String get notificationsUnreadSuffix => 'njoftime të palexuara';

  @override
  String get notificationsLoadFailed => 'Njoftimet nuk mund të ngarkoheshin.';

  @override
  String get notificationsEmpty => 'Nuk keni njoftime.';

  @override
  String get notificationsDismissLabel => 'Hiq njoftimin';

  @override
  String get notificationsMarkAllRead => 'Shëno të gjitha si të lexuara';

  @override
  String get timeJustNow => 'tani';

  @override
  String get timeMinutesSuffix => 'min';

  @override
  String get timeHoursSuffix => 'orë';

  @override
  String get timeDaysSuffix => 'ditë';

  @override
  String get chatToday => 'Sot';

  @override
  String get chatInputPlaceholder => 'Shkruani një mesazh...';

  @override
  String get myTicketsTitle => 'Tiketat e mia';

  @override
  String get createTicketButton => 'Krijo tiketë të re';

  @override
  String get ticketStatusOpen => 'E HAPUR';

  @override
  String get ticketStatusInProgress => 'NË PROCES';

  @override
  String get ticketStatusResolved => 'E ZGJIDHUR';

  @override
  String get ticketStatusClosed => 'E MBYLLUR';

  @override
  String get ticketsLoadFailed => 'Tiketat nuk mund të ngarkohen.';

  @override
  String get ticketsEmpty => 'Ende nuk keni tiketa.';

  @override
  String get ticketLastChangedLabel => 'Ndryshimi i fundit';

  @override
  String get ticketDetailsTitle => 'Detajet e tiketës';

  @override
  String get ticketDetailsLoadFailed => 'Tiketa nuk mund të ngarkohej.';

  @override
  String get ticketCreatedLabel => 'Krijuar';

  @override
  String get ticketAttachmentLabel => 'Shtojca';

  @override
  String get newTicketTitle => 'Tiketë e re për mbështetje';

  @override
  String get newTicketSubtitle =>
      'Përshkruani problemin dhe do t\'ju përgjigjemi së shpejti';

  @override
  String get newTicketCategoryLabel => 'Kategoria';

  @override
  String get newTicketTitleLabel => 'Titulli';

  @override
  String get newTicketTitlePlaceholder => 'P.sh. Problem me pagesën';

  @override
  String get newTicketDescriptionLabel => 'Përshkrimi i problemit';

  @override
  String get newTicketDescriptionPlaceholder =>
      'Përshkruani në detaje çfarë ndodhi, kur dhe me cilin njoftim ose rezervim lidhet...';

  @override
  String get newTicketAttachmentLabel => 'Bashkëngjit një foto ose dokument';

  @override
  String get newTicketAttachmentOptional => '(opsionale)';

  @override
  String get newTicketSubmitButton => 'Dërgo kërkesën';

  @override
  String get newTicketCategoryReservations => 'Rezervime';

  @override
  String get newTicketCategoryListings => 'Njoftime';

  @override
  String get newTicketCategoryPayments => 'Pagesa';

  @override
  String get newTicketCategoryProfile => 'Profili';

  @override
  String get newTicketCategoryOther => 'Tjetër';

  @override
  String get attachmentSourceDocument => 'Dokument';

  @override
  String get dashboardTitle => 'Paneli i kontrollit';

  @override
  String get dashboardGreetingPrefix => 'Mirë se vini, ';

  @override
  String get dashboardAddListingButton => '+ Shto ofertë të re';

  @override
  String get dashboardListingsSummaryHeading => 'Përmbledhje e ofertave';

  @override
  String get dashboardActiveListingsLabel => 'Oferta aktive';

  @override
  String get dashboardPendingReviewListingsLabel => 'Në shqyrtim';

  @override
  String get dashboardMonthlyReservationsLabel => 'Rezervime këtë muaj';

  @override
  String get dashboardNoPendingReservations =>
      'Nuk keni kërkesa që presin konfirmim.';

  @override
  String get dashboardConfirmedReservationsHeading =>
      'Rezervime të konfirmuara';

  @override
  String get rejectReservationDialogTitle => 'Pse po e refuzoni kërkesën?';

  @override
  String get rejectReservationReasonHint => 'Arsyeja (mysafiri do ta shohë)';

  @override
  String get bookingRejectReasonRequired => 'Shkruani arsyen e refuzimit.';

  @override
  String get dashboardMarkCompletedButton => 'Përfundoi';

  @override
  String get dashboardMarkNoShowButton => 'Nuk erdhi';

  @override
  String get outcomeCompletedDialogTitle => 'A erdhi mysafiri?';

  @override
  String get outcomeNoShowDialogTitle => 'Mysafiri nuk erdhi?';

  @override
  String get outcomeDialogMessage =>
      'Rezultati është përfundimtar dhe nuk mund të ndryshohet.';

  @override
  String get outcomeDialogConfirm => 'Ruaj';

  @override
  String get dashboardGuestRated => 'Mysafiri u vlerësua';

  @override
  String get dashboardPendingReservationsHeading => 'Rezervime në pritje';

  @override
  String get dashboardCompletedReservationsHeading =>
      'Rezervime të përfunduara';

  @override
  String get reservationStatusPending => 'NË PRITJE';

  @override
  String get reservationStatusAccepted => 'E PRANUAR';

  @override
  String get reservationStatusAcceptedTourist => 'E KONFIRMUAR';

  @override
  String get reservationStatusRejected => 'E REFUZUAR';

  @override
  String get reservationStatusCompleted => 'E PËRFUNDUAR';

  @override
  String get reservationStatusCancelled => 'E ANULUAR';

  @override
  String get reservationDetailsStatusLabel => 'Statusi i rezervimit';

  @override
  String get reservationGuestSingular => 'mysafir';

  @override
  String get reservationGuestsPlural => 'mysafirë';

  @override
  String get acceptReservationButton => 'Prano';

  @override
  String get rejectReservationButton => 'Refuzo';

  @override
  String get rateGuestButton => 'Vlerëso mysafirin';

  @override
  String get offersTitle => 'Ofertat e mia';

  @override
  String get offersSubtitle => 'Menaxhoni ofertat tuaja dhe statusin e tyre';

  @override
  String get offersFilterAll => 'Të gjitha';

  @override
  String get offersFilterActive => 'Aktive';

  @override
  String get offersFilterPendingReview => 'Në shqyrtim';

  @override
  String get offersFilterRejected => 'Të refuzuara';

  @override
  String get listingStatusActive => 'AKTIVE';

  @override
  String get listingStatusPendingReview => 'NË SHQYRTIM';

  @override
  String get listingStatusRejected => 'E REFUZUAR';

  @override
  String get listingStatusArchived => 'E ARKIVUAR';

  @override
  String get listingReservationsThisMonthLabel => 'rezervime këtë muaj';

  @override
  String get listingSubmittedForReviewLabel => 'Dërguar për shqyrtim';

  @override
  String get listingRejectedReasonPrefix => 'Refuzuar: ';

  @override
  String get listingArchivedOnLabel => 'Arkivuar më';

  @override
  String get editListingButton => 'Ndrysho';

  @override
  String get editAndResubmitListingButton => 'Ndrysho dhe dërgo përsëri';

  @override
  String get reactivateListingButton => 'Aktivizo përsëri';

  @override
  String get calendarTitle => 'Kalendari i disponueshmërisë';

  @override
  String get availabilityStatusAvailable => 'E lirë';

  @override
  String get availabilityStatusOccupied => 'E zënë';

  @override
  String get availabilityStatusBlocked => 'E bllokuar';

  @override
  String get weekdayMon => 'Hën';

  @override
  String get weekdayTue => 'Mar';

  @override
  String get weekdayWed => 'Mër';

  @override
  String get weekdayThu => 'Enj';

  @override
  String get weekdayFri => 'Pre';

  @override
  String get weekdaySat => 'Sht';

  @override
  String get weekdaySun => 'Die';

  @override
  String get blockSelectedDatesButton => 'Blloko datat e zgjedhura';

  @override
  String get unblockSelectedDatesButton => 'Zhblloko datat e zgjedhura';

  @override
  String get wizardHeaderTitle => 'Ofertë e re';

  @override
  String get wizardStepLabel => 'Hapi';

  @override
  String get wizardStepOfLabel => 'nga';

  @override
  String get wizardBackButton => 'Prapa';

  @override
  String get wizardNextButton => 'Vazhdo';

  @override
  String get wizardPublishButton => 'Publiko';

  @override
  String get wizardCategoryFarmRecreation => 'Rekreacion dhe relaksim';

  @override
  String get wizardCategoryOffFarmTours => 'Ture jashtë fermës';

  @override
  String get wizardStep1Heading => 'Na tregoni për ofertën tuaj';

  @override
  String get wizardStep1Subtitle =>
      'Zgjidhni një kategori dhe jepini ofertës një titull.';

  @override
  String get wizardCategoryLabel => 'Kategoria';

  @override
  String get wizardTitleLabel => 'Titulli i ofertës';

  @override
  String get wizardTitlePlaceholder => 'P.sh. Dhomë mysafirësh me mëngjes';

  @override
  String get wizardStep2Heading => 'Ku ndodhet oferta juaj?';

  @override
  String get wizardStep2Subtitle =>
      'Adresa juaj do t\'u tregohet mysafirëve vetëm pasi të rezervojnë.';

  @override
  String get wizardLocationLabel => 'Adresa / vendbanimi';

  @override
  String get wizardLocationPlaceholder => 'Brajçinë, Prespë';

  @override
  String get wizardStep3Heading => 'Sa mysafirë mund të prisni?';

  @override
  String get wizardStep3Subtitle => 'Këtë mund ta ndryshoni më vonë.';

  @override
  String get wizardGuestsLabel => 'Mysafirë';

  @override
  String get wizardRoomsLabel => 'Dhoma';

  @override
  String get wizardBedsLabel => 'Shtretër';

  @override
  String get wizardStep4Heading => 'Tregojuni mysafirëve çfarë ofroni';

  @override
  String get wizardStep4Subtitle => 'Zgjidhni gjithçka që ofroni.';

  @override
  String get wizardStep5Heading => 'Shtoni fotografi';

  @override
  String get wizardStep5Subtitle =>
      'Nevojiten të paktën 5 fotografi për ta publikuar ofertën.';

  @override
  String get wizardStep6Heading => 'Përshkruani ofertën tuaj';

  @override
  String get wizardStep6Subtitle =>
      'Përshkruani shkurt çfarë ofroni dhe caktoni një çmim.';

  @override
  String get wizardDescriptionLabel => 'Përshkrimi';

  @override
  String get wizardDescriptionPlaceholder =>
      'Shtëpi e gjerë tradicionale në zemër të Prespës...';

  @override
  String get wizardPriceLabel =>
      'Çmimi (për natë, nëse bëhet fjalë për akomodim)';

  @override
  String get wizardPricePlaceholder => '2.770 den.';

  @override
  String get wizardPriceSuffix => 'den.';

  @override
  String get wizardPricePerNightSuffix => 'den. / natë';

  @override
  String get wizardReviewHeading => 'Përmbledhje';

  @override
  String get wizardReviewSubtitle =>
      'Kontrolloni detajet para se ta publikoni ofertën.';

  @override
  String get wizardReviewTitleRow => 'Titulli';

  @override
  String get wizardReviewCategoryRow => 'Kategoria';

  @override
  String get wizardReviewLocationRow => 'Vendndodhja';

  @override
  String get wizardReviewCapacityRow => 'Kapaciteti';

  @override
  String get wizardReviewAmenitiesRow => 'Pajisjet';

  @override
  String get wizardReviewPhotosRow => 'Fotografitë';

  @override
  String get wizardReviewPriceRow => 'Çmimi';

  @override
  String get wizardRoomSingular => 'dhomë';

  @override
  String get wizardRoomsPlural => 'dhoma';

  @override
  String get wizardBedSingular => 'shtrat';

  @override
  String get wizardBedsPlural => 'shtretër';

  @override
  String get wizardAmenitySingular => 'pajisje';

  @override
  String get wizardAmenitiesPlural => 'pajisje';

  @override
  String get wizardPhotoSingular => 'fotografi';

  @override
  String get wizardPhotosPlural => 'fotografi';

  @override
  String get wizardDiscardDialogTitle => 'Ta braktisni ofertën?';

  @override
  String get wizardDiscardDialogMessage =>
      'Informacionet që keni futur nuk do të ruhen.';

  @override
  String get wizardDiscardDialogCancel => 'Anulo';

  @override
  String get wizardDiscardDialogConfirm => 'Largohu';

  @override
  String get amenityParking => 'Parking falas';

  @override
  String get amenityKitchen => 'Kuzhinë e pajisur';

  @override
  String get amenityAirConditioning => 'Kondicioner';

  @override
  String get amenityTv => 'TV';

  @override
  String get amenityFireplace => 'Oxhak';

  @override
  String get amenityFarmAccess => 'Qasje në fermë';

  @override
  String get amenityHotWater => 'Ujë i ngrohtë';

  @override
  String get amenityPetsAllowed => 'Lejohen kafshët shtëpiake';

  @override
  String get offerPublishedTitle => 'Oferta u dërgua';

  @override
  String get offerPublishedHeading => 'Oferta u dërgua për shqyrtim!';

  @override
  String get offerPublishedSubtitle =>
      'Do të bëhet e dukshme për mysafirët pasi ta miratojë administratori.';

  @override
  String get offerPublishedViewOffersButton => 'Shiko ofertat e mia';

  @override
  String get offerPublishedGoToDashboardButton => 'Shko te paneli i kontrollit';

  @override
  String get rateGuestTitle => 'Vlerëso mysafirin';

  @override
  String get rateGuestQuestion => 'Si ishte qëndrimi i mysafirit?';

  @override
  String get rateGuestNoteLabel => 'Shënim (opsional)';

  @override
  String get rateGuestNotePlaceholder =>
      'P.sh. Mysafir i shkëlqyer, e la shtëpinë të rregullt.';

  @override
  String get rateGuestHelperText =>
      'Sipas rregullave të platformës, mysafiri mund të vlerësohet vetëm pas një shërbimi të përfunduar për të cilin ka pasur rezervim.';

  @override
  String get submitRatingButton => 'Dërgo vlerësimin';

  @override
  String get ratingSavedTitle => 'Vlerësimi';

  @override
  String get ratingSavedHeading => 'Vlerësimi u ruajt!';

  @override
  String get homeGreetingPrefix => 'Përshëndetje, ';

  @override
  String get homeSubtitle => 'Gjeni përvojën tuaj të ardhshme rurale';

  @override
  String get homeSearchPlaceholder => 'Kërkoni destinacione, oferta...';

  @override
  String get homeCategoriesHeading => 'Kategoritë';

  @override
  String get homeCategoriesLoadFailed => 'Kategoritë nuk mund të ngarkohen.';

  @override
  String get retryButton => 'Provo përsëri';

  @override
  String get homeRecommendedHeading => 'Të rekomanduara për ju';

  @override
  String get homePricePrefix => 'nga ';

  @override
  String get filtersSheetTitle => 'Filtrat';

  @override
  String get filtersKeywordLabel => 'Fjalë kyçe';

  @override
  String get filtersKeywordPlaceholder => 'P.sh. shtëpi me pishinë';

  @override
  String get filtersLocationLabel => 'Vendndodhja';

  @override
  String get filtersAllLocationsOption => 'Të gjitha vendndodhjet';

  @override
  String get filtersPriceRangeLabel => 'Diapazoni i çmimit';

  @override
  String get filtersPriceRangeUnit => 'den.';

  @override
  String get filtersDateLabel => 'Datat e qëndrimit';

  @override
  String get filtersDatePlaceholder => 'Zgjidhni datat';

  @override
  String get filtersRatingLabel => 'Vlerësimi';

  @override
  String get filtersRatingAllOption => 'Të gjitha';

  @override
  String get filtersGuestCountLabel => 'Mysafirë';

  @override
  String get filtersGuestsTotalLabel => 'Gjithsej mysafirë';

  @override
  String get filtersGuestsChildrenLabel => 'Prej tyre fëmijë';

  @override
  String filtersGuestsAdults(int count) {
    return 'Të rritur: $count';
  }

  @override
  String get filtersStepperDecrease => 'Zvogëlo';

  @override
  String get filtersStepperIncrease => 'Rrit';

  @override
  String get filtersAmenityHeading => 'Pajisjet';

  @override
  String get filtersAmenitiesLoadFailed => 'Pajisjet nuk mund të ngarkohen.';

  @override
  String get filtersClearButton => 'Pastro filtrat';

  @override
  String get filtersShowResultsButton => 'Shfaq rezultatet';

  @override
  String get resultsTitle => 'Rezultatet';

  @override
  String get resultsFiltersChipLabel => 'Filtrat';

  @override
  String get resultsRatingChipLabel => 'Vlerësimi 4+';

  @override
  String get resultsPriceChipLabel => 'Çmimi';

  @override
  String get resultsCountSuffix => 'oferta';

  @override
  String get resultsCountLocationPrefix => 'në';

  @override
  String get resultsSortLabel => 'Renditur sipas rëndësisë';

  @override
  String get resultsMapButtonLabel => 'Harta';

  @override
  String get mapViewTitle => 'Harta';

  @override
  String get resultsShowDetailsButton => 'Shfaq detajet';

  @override
  String get resultsReservationsSuffix => 'rezervime';

  @override
  String get resultsPricePerNightSuffix => 'den./natë';

  @override
  String get detailsTitle => 'Detajet';

  @override
  String get detailsReviewAnonymousAuthor => 'Mysafir';

  @override
  String get detailsHostPrefix => 'Mikpritësi: ';

  @override
  String get detailsHostSincePrefix => 'Këtu që nga ';

  @override
  String get detailsAboutHeading => 'Për ofertën';

  @override
  String get detailsAmenitiesHeading => 'Çfarë ofron?';

  @override
  String get detailsLocationHeading => 'Ku ndodhet?';

  @override
  String get detailsReserveButton => 'Rezervo';

  @override
  String get listingsLoadFailed => 'Ofertat nuk mund të ngarkohen.';

  @override
  String get listingDetailsLoadFailed => 'Oferta nuk mund të ngarkohet.';

  @override
  String get listingPricesPerItem => 'Çmime sipas artikullit të zgjedhur';

  @override
  String get listingNoRatingsYet => 'Ende pa vlerësime';

  @override
  String get listingReviewsSuffix => 'vlerësime';

  @override
  String get listingPerPersonSuffix => 'për person';

  @override
  String get detailsItemsHeading => 'Opsionet dhe çmimet';

  @override
  String get resultsEmpty => 'Nuk ka oferta që përputhen me filtrat.';

  @override
  String get resultsLoadMore => 'Shfaq më shumë';

  @override
  String get reservationFlowTitle => 'Rezervimi';

  @override
  String get bookingDatesUnavailableError =>
      'Datat e zgjedhura nuk janë të lira për këtë ofertë.';

  @override
  String get bookingNoOpenNights =>
      'Kjo ofertë nuk ka net të lira për momentin.';

  @override
  String get bookingPriceHint => 'Zgjidhni datat për të parë çmimin.';

  @override
  String get bookingQuoteChanged =>
      'Çmimi ose kushtet ndryshuan. Shikoni çmimin e ri dhe rezervoni përsëri.';

  @override
  String get bookingCancellationHeading => 'Anulimi';

  @override
  String bookingRefundBeforeStart(int percent, int hours) {
    return '$percent% rimbursim nëse anuloni të paktën $hours orë para fillimit';
  }

  @override
  String bookingRefundUntilStart(int percent) {
    return '$percent% rimbursim nëse anuloni para fillimit';
  }

  @override
  String get bookingNoRefund => 'Pa rimbursim në rast anulimi';

  @override
  String get bookingRequestSentHeading => 'Kërkesa për rezervim u dërgua!';

  @override
  String get bookingRequestSentSubtitle =>
      'Do të merrni një email sapo ofruesi ta konfirmojë rezervimin tuaj.';

  @override
  String get tripDetailsHeading => 'Detajet e qëndrimit';

  @override
  String get checkInLabel => 'Mbërritja';

  @override
  String get checkOutLabel => 'Largimi';

  @override
  String get paymentDetailsHeading => 'Detajet e pagesës';

  @override
  String get serviceFeeLabel => 'Tarifa e shërbimit';

  @override
  String get totalLabel => 'Gjithsej';

  @override
  String get bookingDetailsHeading => 'Detajet e rezervimit';

  @override
  String get reservationDateLabel => 'Data';

  @override
  String get reservationTimeLabel => 'Ora';

  @override
  String get cancelReservationButton => 'Anulo rezervimin';

  @override
  String cancelReservationDeadline(String deadline) {
    return 'Mund ta anuloni deri më $deadline.';
  }

  @override
  String get cancelReservationDialogTitle => 'Të anulohet rezervimi?';

  @override
  String get cancelReservationDialogMessage => 'Kjo nuk mund të zhbëhet.';

  @override
  String get cancelReservationReasonHint => 'Arsyeja (opsionale)';

  @override
  String get cancelReservationDialogKeep => 'Mbaje rezervimin';

  @override
  String get reservationCancelledMessage => 'Rezervimi u anulua.';

  @override
  String get reservationNumberLabel => 'Numri i rezervimit';

  @override
  String get nightSingular => 'natë';

  @override
  String get nightsPlural => 'net';

  @override
  String get viewMyReservationsButton => 'Shiko rezervimet e mia';

  @override
  String get backToHomeButton => 'Kthehu në ballinë';

  @override
  String get myReservationsTitle => 'Rezervimet e mia';

  @override
  String get upcomingTabLabel => 'Të ardhshme';

  @override
  String get pastTabLabel => 'Të kaluara';

  @override
  String get myReservationsDetailsButton => 'Shiko detajet';

  @override
  String get leaveReviewButton => 'Lini një recension';

  @override
  String get myReservationsEmptyUpcoming => 'Nuk ka rezervime të ardhshme.';

  @override
  String get myReservationsEmptyPast => 'Nuk ka rezervime të kaluara.';

  @override
  String get myReservationsLoadFailed => 'Rezervimet nuk mund të ngarkohen.';

  @override
  String get reservationLoadFailed => 'Rezervimi nuk mund të ngarkohet.';

  @override
  String get leaveReviewQuestion => 'Si ishte qëndrimi juaj?';

  @override
  String get leaveReviewTextLabel => 'Recensioni juaj';

  @override
  String get leaveReviewTextPlaceholder =>
      'Ndani përvojën tuaj me mysafirët e ardhshëm...';

  @override
  String get leaveReviewDisclaimer =>
      'Recension mund të lini vetëm pas një rezervimi të vlefshëm të përfunduar, përmes aplikacionit mobil ose web.';

  @override
  String get submitReviewButton => 'Dërgo recensionin';

  @override
  String get reviewSubmittedTitle => 'Recensioni';

  @override
  String get reviewSubmittedHeading => 'Faleminderit për recensionin!';

  @override
  String get backToReservationsButton => 'Kthehu te rezervimet';

  @override
  String get welcomeToApp => 'Mirë se vini në AgroEkoTurizam';

  @override
  String get whoAreYou => 'Kush jeni ju?';

  @override
  String get chooseProfile => 'Zgjidhni llojin e profilit tuaj';

  @override
  String get tourist => 'Turist';

  @override
  String get touristDescription => 'Kërkoni dhe rezervoni përvoja unike';

  @override
  String get owner => 'Pronar i pronës/shërbimeve';

  @override
  String get ownerDescription => 'Publikoni dhe menaxhoni ofertat tuaja';

  @override
  String get continueText => 'VAZHDO';

  @override
  String get alreadyAccount => 'Keni tashmë llogari? Kyçuni';

  @override
  String get routeNotFoundTitle => 'Faqja nuk u gjet';

  @override
  String get routeNotFoundMessage =>
      'Kjo faqe nuk ekziston ose nuk është më e disponueshme.';

  @override
  String get routeNotFoundButton => 'SHKO NË FILLIM';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'para $count minutash',
      one: 'para 1 minute',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'para $count orësh',
      one: 'para 1 ore',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'para $count ditësh',
      one: 'para 1 dite',
    );
    return '$_temp0';
  }

  @override
  String get bookingMessageHostButton => 'Shkruaji mikpritësit';

  @override
  String get bookingMessageGuestButton => 'Shkruaji mysafirit';

  @override
  String get chatConfirmedBookingRequired =>
      'Mund t’i shkruani mikpritësit pasi të keni një rezervim të konfirmuar tek ai.';

  @override
  String get reviewAwaitingModeration =>
      'Vlerësimi do të publikohet pasi ta kontrollojë një moderator.';

  @override
  String get listingStatusDraft => 'SKICË';

  @override
  String get listingDraftInfo => 'Ende nuk është dërguar për shqyrtim.';

  @override
  String get offersEmpty => 'Ende nuk keni oferta.';

  @override
  String get settingsExportDialogTitle => 'Të shkarkohen të dhënat tuaja?';

  @override
  String get settingsExportDialogMessage =>
      'Do të përgatisim një skedar ZIP me të dhënat tuaja personale. Më pas mund ta ruani ose ta ndani.';

  @override
  String get settingsExportDialogConfirm => 'Shkarko';

  @override
  String get settingsExportPreparing => 'Po përgatiten të dhënat…';

  @override
  String get settingsExportFailed =>
      'Të dhënat nuk u shkarkuan. Provoni përsëri.';

  @override
  String get settingsDeleteDialogTitle => 'Fshij llogarinë';

  @override
  String get settingsDeleteDialogWarning =>
      'Të dhënat personale anonimizohen dhe llogaria mbyllet përgjithmonë. Më parë anuloni ose përfundoni rezervimet që janë në pritje ose të konfirmuara. Kjo nuk mund të kthehet.';

  @override
  String get settingsDeleteDialogEmailLabel =>
      'Shkruani email-in tuaj për konfirmim';

  @override
  String get settingsDeleteDialogPasswordLabel => 'Fjalëkalimi aktual';

  @override
  String get settingsDeleteDialogConfirm => 'Fshij përgjithmonë';

  @override
  String get settingsDeleteFailed => 'Llogaria nuk u fshi.';

  @override
  String get settingsAccountDeleted => 'Llogaria juaj u fshi.';

  @override
  String get accountDeleteActiveBookings =>
      'Para fshirjes, anuloni ose përfundoni të gjitha rezervimet dhe porositë e produkteve që janë në pritje ose të konfirmuara.';

  @override
  String get accountDeleteConfirmationInvalid =>
      'Shkruani saktë email-in e llogarisë.';

  @override
  String get accountDeletePasswordInvalid => 'Fjalëkalimi nuk është i saktë.';

  @override
  String get accountDeleteFailed =>
      'Llogaria nuk mund të fshihej në mënyrë të sigurt. Asgjë nuk ndryshoi. Provoni përsëri ose kontaktoni mbështetjen.';

  @override
  String get accountDeletionNotConfigured =>
      'Fshirja e llogarive është çaktivizuar përkohësisht. Kontaktoni mbështetjen.';

  @override
  String get accountSelfDeleteForbidden =>
      'Llogaritë e administratorëve i fshin një administrator.';

  @override
  String get profileSaved => 'Profili u ruajt.';

  @override
  String get profileSaveFailed => 'Profili nuk u ruajt. Provoni përsëri.';

  @override
  String get newTicketCategoryReviews => 'Vlerësime';

  @override
  String get newTicketCategoryTechnical => 'Problem teknik';

  @override
  String get newTicketLengthHint =>
      'Titulli duhet të ketë të paktën 4 karaktere dhe përshkrimi të paktën 10.';

  @override
  String get newTicketSending => 'Po dërgohet…';

  @override
  String get newTicketSent => 'Bileta u dërgua.';

  @override
  String get newTicketFailed => 'Bileta nuk u dërgua. Provoni përsëri.';

  @override
  String get newTicketAttachmentFailed =>
      'Bashkëngjitja nuk u ngarkua. Provoni përsëri ose hiqeni.';

  @override
  String get providerInReviewBadge => 'NË SHQYRTIM';

  @override
  String get providerRejectedBadge => 'REFUZUAR';

  @override
  String get providerProfileCompanyNameRequired =>
      'Emri i kompanisë është i detyrueshëm.';

  @override
  String get providerProfileResponsiblePersonRequired =>
      'Emri (personi përgjegjës) është i detyrueshëm.';

  @override
  String get providerProfilePhoneInvalid =>
      'Shkruani telefonin në format ndërkombëtar, p.sh. +38970111222.';

  @override
  String get providerProfileEmailInvalid =>
      'Shkruani një email kontakti të vlefshëm.';

  @override
  String get providerProfileNotLoaded =>
      'Profili ende nuk është ngarkuar. Provoni përsëri.';

  @override
  String get providerProfileLogoFailed =>
      'Profili u ruajt, por logoja nuk u ngarkua.';

  @override
  String get providerProfileChangeRequested =>
      'Kërkesa për ndryshim u dërgua. Ndryshimet vlejnë pasi t\'i miratojë administratori.';

  @override
  String get providerProfileSubmitted => 'Profili u dërgua për shqyrtim.';

  @override
  String get providerProfileSubmitFailed =>
      'Profili nuk u dërgua. Provoni përsëri.';

  @override
  String get providerProfileApprovedNote =>
      'Profili është miratuar. Ndryshimet i dërgohen administratorit si kërkesë për ndryshim.';

  @override
  String get providerProfileSubmittedNote =>
      'Profili pret shqyrtimin e administratorit dhe nuk mund të ndryshohet deri atëherë.';

  @override
  String get providerProfileRejectedNote =>
      'Profili u refuzua. Korrigjojeni dhe dërgojeni përsëri.';

  @override
  String get providerProfileLockedNote =>
      'Profili është pezulluar ose bllokuar dhe nuk mund të ndryshohet.';

  @override
  String get providerProfileRequestChange => 'Kërko ndryshim';

  @override
  String get providerProfileSubmitButton => 'Dërgo për shqyrtim';

  @override
  String get providerProfileSubmitTitle => 'Ta dërgoni profilin për shqyrtim?';

  @override
  String get providerProfileSubmitMessage =>
      'Administratori do ta shqyrtojë profilin. Gjatë shqyrtimit, profili nuk mund të ndryshohet.';

  @override
  String get providerProfileSubmitNote =>
      'Mesazh për administratorin (opsionale)';

  @override
  String get providerProfileSubmitNoteRequired =>
      'Çfarë u korrigjua pas refuzimit?';

  @override
  String get providerProfileNotEditable =>
      'Profili nuk mund të ndryshohet tani.';

  @override
  String get providerProfileMkTranslationRequired =>
      'Profili duhet të ketë përshkrim në maqedonisht.';

  @override
  String get providerProfileNotFound => 'Profili i ofruesit nuk u gjet.';

  @override
  String get providerProfileChangePending =>
      'Keni tashmë një kërkesë për ndryshim në pritje.';

  @override
  String get providerProfileChangeNotAllowed =>
      'Kërkesa për ndryshim mund të dërgohet vetëm për profil të miratuar.';

  @override
  String get calendarSaved => 'Kalendari u ruajt.';

  @override
  String get calendarSaveFailed => 'Kalendari nuk u ruajt. Provoni përsëri.';

  @override
  String get calendarLoadFailed => 'Kalendari nuk u ngarkua.';

  @override
  String get calendarNoListings =>
      'Ende nuk keni oferta. Shtoni një ofertë për të menaxhuar disponueshmërinë.';

  @override
  String get calendarNoItems =>
      'Kjo ofertë nuk ka artikuj me kalendar të vetin.';

  @override
  String get calendarExperienceNote =>
      'Oraret e përvojave menaxhohen në faqen e internetit.';

  @override
  String get calendarSuspendedNote =>
      'Oferta e pezulluar është vetëm për lexim.';

  @override
  String get calendarItemFallback => 'Artikull';

  @override
  String get wizardPublishFailed => 'Oferta nuk u publikua. Provoni përsëri.';

  @override
  String get wizardPublishSavedAsDraft =>
      'U ruajt si draft; \"Provo përsëri\" vazhdon nga ku u ndal.';

  @override
  String get wizardPublishRetry => 'Provo përsëri';

  @override
  String get wizardPublishingSaving => 'Po ruhet…';

  @override
  String get wizardPublishingPhotos => 'Po ngarkohen fotot…';

  @override
  String get wizardPublishingSubmit => 'Po dërgohet…';

  @override
  String get wizardTitleTooLong =>
      'Titulli mund të ketë më së shumti 160 karaktere.';

  @override
  String get wizardDescriptionTooLong =>
      'Përshkrimi mund të ketë më së shumti 4000 karaktere.';

  @override
  String get wizardRegionLabel => 'Rajoni';

  @override
  String get wizardMunicipalityLabel => 'Komuna';

  @override
  String get wizardSettlementLabel => 'Vendbanimi';

  @override
  String get wizardChooseHint => 'Zgjidhni';

  @override
  String get wizardLoadingHint => 'Po ngarkohet…';

  @override
  String get wizardSettlementHint => 'Opsionale';

  @override
  String get wizardAddressLabel => 'Adresa';

  @override
  String get wizardAddressPlaceholder => 'Rruga dhe numri';

  @override
  String get wizardMapNote =>
      'Në hartë oferta shfaqet në qendër të vendbanimit (ose komunës). Pikën e saktë mund ta lëvizni në faqen e internetit.';

  @override
  String get wizardPropertyTypeLabel => 'Lloji i objektit';

  @override
  String get wizardPhotosLimitNote =>
      'Më së shumti 11 foto; e para është kopertina.';

  @override
  String get wizardTermsHeading => 'Kushtet e anulimit';

  @override
  String get wizardTermsSubtitle =>
      'Deri kur mund të anulojë mysafiri dhe sa i ktheni.';

  @override
  String get wizardRefundDaysLabel => 'Rimbursim deri (ditë para mbërritjes)';

  @override
  String get wizardRefundDaysPlaceholder => 'p.sh. 7';

  @override
  String get wizardRefundDaysInvalid =>
      'Shkruani një numër të plotë ditësh nga 0 deri në 365.';

  @override
  String get wizardRefundPercentLabel => 'Rimbursimi (%)';

  @override
  String get wizardRefundPercentPlaceholder => 'p.sh. 100';

  @override
  String get wizardRefundPercentInvalid =>
      'Shkruani një përqindje nga 0 deri në 100 me më së shumti dy decimale.';

  @override
  String get wizardTermsSentence =>
      'Mysafiri merr %percent% % rimbursim nëse anulon të paktën %days% ditë para mbërritjes. Pas kësaj nuk ka rimbursim.';

  @override
  String get wizardReviewTermsRow => 'Anulimi';

  @override
  String get wizardReviewSubmitSubtitle =>
      'Kontrolloni detajet. \"Publiko\" e dërgon ofertën për shqyrtim; bëhet e dukshme pasi të miratohet.';

  @override
  String get wizardLookupFailed =>
      'Nuk u ngarkua. Mbylleni dhe hapeni përsëri këtë hap.';

  @override
  String get apiErrorListingVersionConflict =>
      'Oferta u ndryshua diku tjetër. Hapeni përsëri dhe provoni sërish.';

  @override
  String get wizardKindLabel => 'Çfarë ofroni?';

  @override
  String get wizardKindAccommodation => 'Akomodim';

  @override
  String get wizardKindExperience => 'Përvojë';

  @override
  String get wizardExperienceHeading => 'Rreth përvojës';

  @override
  String get wizardExperienceSubtitle =>
      'Sa mysafirë merr, sa zgjat dhe sa përpara duhet të rezervojnë.';

  @override
  String get wizardExperienceCapacityLabel =>
      'Më së shumti mysafirë për termin';

  @override
  String get wizardMinimumGuestsLabel => 'Më së paku mysafirë';

  @override
  String get wizardMinimumGuestsTooHigh =>
      'Numri më i vogël i mysafirëve nuk mund të jetë më i madh se numri më i madh.';

  @override
  String get wizardDurationLabel => 'Kohëzgjatja';

  @override
  String get wizardNoticeLabel => 'Njoftim paraprak';

  @override
  String get wizardHoursShort => 'orë';

  @override
  String get wizardMinutesShort => 'min';

  @override
  String get wizardSlotsHeading => 'Terminet';

  @override
  String get wizardSlotsSubtitle =>
      'Kur zhvillohet përvoja. Çdo termin zgjat %duration%. Shtoni të paktën një.';

  @override
  String get wizardAddSlot => '+ Shto termin';

  @override
  String get wizardRemoveSlot => 'Hiq terminin';

  @override
  String get wizardSlotInPast => 'Termini duhet të jetë në të ardhmen.';

  @override
  String get wizardPricingLabel => 'Mënyra e çmimit';

  @override
  String get wizardPricingPerPerson => 'Për person';

  @override
  String get wizardPricingPerSlot => 'Për termin';

  @override
  String get wizardExperiencePriceLabel => 'Çmimi (MKD, 0 do të thotë falas)';

  @override
  String get wizardPricePerPersonSuffix => '/ person';

  @override
  String get wizardPricePerSlotSuffix => '/ termin';

  @override
  String get wizardReviewSlotsRow => 'Terminet';

  @override
  String get wizardPublishingSlots => 'Po ruhen terminet…';

  @override
  String get providerCancelRefundNote =>
      'Mysafiri ka paguar tashmë, prandaj do t\'i kthehen paratë.';

  @override
  String get providerBookingCancelledMessage => 'Rezervimi u anulua.';

  @override
  String get reviewFromGuestHeading => 'Vlerësimi i mysafirit';

  @override
  String get reviewReplyYourAnswer => 'Përgjigjja juaj';

  @override
  String get reviewReplyButton => 'Përgjigju';

  @override
  String get reviewReplyEditButton => 'Ndrysho përgjigjen';

  @override
  String get reviewReplyDialogTitle => 'Përgjigje vlerësimit';

  @override
  String get reviewReplyHint =>
      'Përgjigjja juaj do të jetë publike pasi të miratohet';

  @override
  String get reviewReplySend => 'Dërgo';

  @override
  String get reviewReplySentMessage => 'Përgjigjja u dërgua për miratim.';

  @override
  String get reviewReplyStatusPending => 'në pritje të miratimit';

  @override
  String get reviewReplyStatusApproved => 'publikuar';

  @override
  String get reviewReplyStatusRejected => 'refuzuar';

  @override
  String get chatOlderMessagesButton => 'Shfaq mesazhet e vjetra';

  @override
  String get chatOlderMessagesFailed => 'Mesazhet e vjetra nuk u ngarkuan.';
}
