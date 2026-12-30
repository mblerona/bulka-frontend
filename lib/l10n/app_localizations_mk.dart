// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Macedonian (`mk`).
class AppLocalizationsMk extends AppLocalizations {
  AppLocalizationsMk([String locale = 'mk']) : super(locale);

  @override
  String get splashTitle => 'Агро Еко Туризам';

  @override
  String get splashSubtitle =>
      'Откријте ја убавината на руралниот туризам во Македонија';

  @override
  String get chooseLanguage => 'Изберете јазик';

  @override
  String get continueButton => 'Продолжи';

  @override
  String get emailLabel => 'Е-пошта';

  @override
  String get emailPlaceholder => 'tvojotmejl@example.com';

  @override
  String get passwordLabel => 'Лозинка';

  @override
  String get backToLoginAction => 'Најавете се';

  @override
  String get loginTitle => 'Најава';

  @override
  String get loginWelcomeBack => 'Добредојдовте назад!';

  @override
  String get loginWelcomeBackSubtitle => 'Најавете се на вашата сметка';

  @override
  String get loginForgotPassword => 'Заборавена лозинка?';

  @override
  String get loginSubmitButton => 'НАЈАВИ СЕ';

  @override
  String get loginGoogleButton => 'ПРОДОЛЖИ СО GOOGLE';

  @override
  String get loginFooterPrompt => 'Немате сметка? ';

  @override
  String get loginFooterAction => 'Регистрирајте се';

  @override
  String get loginErrorEmptyFields => 'Внесете е-пошта и лозинка.';

  @override
  String get loginErrorInvalidCredentials => 'Погрешна е-пошта или лозинка.';

  @override
  String get loginErrorTwoFactorUnsupported =>
      'Оваа сметка има вклучена двофакторска автентикација, која сè уште не е поддржана во апликацијата.';

  @override
  String get loginErrorUnsupportedAccount =>
      'Апликацијата е само за туристи и понудувачи. Оваа сметка не може да се користи тука.';

  @override
  String get registerErrorFullName => 'Внесете име и презиме.';

  @override
  String get registerErrorEmail => 'Внесете валидна е-пошта.';

  @override
  String get registerErrorPhone =>
      'Внесете телефонски број во меѓународен формат, на пр. +389 70 123 456.';

  @override
  String get registerErrorPasswordRules =>
      'Лозинката мора да има најмалку 8 знаци, голема буква, бројка и специјален знак.';

  @override
  String get registerErrorPasswordMismatch => 'Лозинките не се совпаѓаат.';

  @override
  String get emailVerificationResent => 'Испративме нова порака за потврда.';

  @override
  String get apiErrorEmailRequired => 'Е-поштата е задолжителна.';

  @override
  String get apiErrorFirstNameRequired => 'Името е задолжително.';

  @override
  String get apiErrorLastNameRequired => 'Презимето е задолжително.';

  @override
  String get apiErrorPhoneRequired => 'Телефонскиот број е задолжителен.';

  @override
  String get apiErrorPasswordRequired => 'Лозинката е задолжителна.';

  @override
  String get apiErrorCodeRequired => 'Кодот за потврда е задолжителен.';

  @override
  String get apiErrorTermsRequired =>
      'Мора да ги прифатите условите за користење.';

  @override
  String get apiErrorPrivacyRequired =>
      'Мора да ја прифатите политиката за приватност.';

  @override
  String get apiErrorPasswordTooShort =>
      'Лозинката мора да има најмалку 8 знаци.';

  @override
  String get apiErrorPasswordNeedsUppercase =>
      'Лозинката мора да содржи голема буква.';

  @override
  String get apiErrorPasswordNeedsLowercase =>
      'Лозинката мора да содржи мала буква.';

  @override
  String get apiErrorPasswordNeedsDigit => 'Лозинката мора да содржи бројка.';

  @override
  String get apiErrorPasswordNeedsSpecial =>
      'Лозинката мора да содржи специјален знак.';

  @override
  String get apiErrorVerificationCodeInvalid =>
      'Кодот за потврда не е точен. Проверете ја е-поштата и обидете се повторно.';

  @override
  String get apiErrorInvalidInput =>
      'Некои од внесените податоци не се точни. Проверете ги и обидете се повторно.';

  @override
  String get apiErrorNetwork =>
      'Нема интернет конекција. Проверете ја врската и обидете се повторно.';

  @override
  String get apiErrorTimeout => 'Серверот не одговара. Обидете се повторно.';

  @override
  String get apiErrorUnauthorized => 'Сесијата истече. Најавете се повторно.';

  @override
  String get apiErrorServer =>
      'Настана грешка на серверот. Обидете се подоцна.';

  @override
  String get apiErrorUnknown =>
      'Настана неочекувана грешка. Обидете се повторно.';

  @override
  String get forgotPasswordTitle => 'Заборавена лозинка';

  @override
  String get forgotPasswordHeading => 'Ресетирајте ја лозинката';

  @override
  String get forgotPasswordSubheading =>
      'Внесете ја вашата е-пошта и ќе ви испратиме код за ресетирање на лозинката.';

  @override
  String get forgotPasswordSubmitButton => 'ИСПРАТИ КОД';

  @override
  String get forgotPasswordSpamNote =>
      'Доколку не Ви стигна мејл, проверете го спам фолдерот на Вашиот мејл.';

  @override
  String get forgotPasswordFooterPrompt => 'Се сетивте на лозинката? ';

  @override
  String get resetPasswordTitle => 'Нова лозинка';

  @override
  String get resetPasswordHeading => 'Внесете нова лозинка';

  @override
  String get resetPasswordSubheading =>
      'Внесете го кодот што ви го испративме по е-пошта и изберете нова лозинка.';

  @override
  String get resetPasswordCodeLabel => 'Код за ресетирање';

  @override
  String get resetPasswordCodePlaceholder => 'Внесете го кодот од е-поштата';

  @override
  String get resetPasswordNewPasswordLabel => 'Нова лозинка';

  @override
  String get resetPasswordSubmitButton => 'РЕСЕТИРАЈ ЛОЗИНКА';

  @override
  String get resetPasswordSuccess =>
      'Лозинката е успешно променета. Најавете се.';

  @override
  String get registerBusinessNameLabel => 'Име на бизнисот';

  @override
  String get registerBusinessNamePlaceholder => 'Агро Еко Фарма ДООЕЛ';

  @override
  String get registerErrorBusinessName => 'Внесете го името на бизнисот.';

  @override
  String get apiErrorBusinessNameRequired =>
      'Името на бизнисот е задолжително.';

  @override
  String get apiErrorEmailNotVerified =>
      'Е-поштата сè уште не е потврдена. Внесете го кодот што ви го испративме.';

  @override
  String get registerTitle => 'Регистрација';

  @override
  String get registerRoleLabel => 'Изберете тип на профил';

  @override
  String get registerRoleGuest => 'Гостин';

  @override
  String get registerRoleProvider => 'Понудувач';

  @override
  String get registerNameLabel => 'Име и презиме';

  @override
  String get registerNamePlaceholder => 'Јован Јовановски';

  @override
  String get registerPhoneLabel => 'Телефон';

  @override
  String get registerConfirmPasswordLabel => 'Потврди лозинка';

  @override
  String get registerTermsPrefix => 'Се согласувам со ';

  @override
  String get registerTermsOfService => 'Условите за користење';

  @override
  String get registerPrivacyPolicy => 'Политиката за приватност';

  @override
  String get registerTermsSuffix => ' и Одговорностите на корисникот.';

  @override
  String get registerSubmitButton => 'РЕГИСТРИРАЈ СЕ';

  @override
  String get registerFooterPrompt => 'Веќе имате сметка? ';

  @override
  String get termsPrivacyTitle => 'Услови и правила';

  @override
  String get termsPrivacySubtitle => 'Ве молиме прочитајте пред да продолжите';

  @override
  String get termsPrivacyTermsHeading => '1. Услови за користење';

  @override
  String get termsPrivacyTermsBody =>
      'Со користење на платформата се согласувате дека понудите се објавуваат од страна на понудувачите и дека платформата делува како посредник меѓу понудувачот и гостинот. Резервациите подлежат на политиките за откажување дефинирани за секоја понуда. Платформата задржува право да модерира, одобрува или отстранува содржина што не е во согласност со правилата на заедницата.\n\nКорисниците се обврзуваат да внесуваат точни и ажурирани податоци при регистрација и користење на услугите.';

  @override
  String get termsPrivacyPolicyHeading => '2. Политика на приватност';

  @override
  String get termsPrivacyPolicyBody =>
      'Личните податоци се обработуваат согласно важечките прописи за заштита на лични податоци и се користат исклучиво за целите на резервација, комуникација и подобрување на услугата.';

  @override
  String get termsPrivacyConsentTerms =>
      'Ги прочитав и се согласувам со Условите за користење.';

  @override
  String get termsPrivacyConsentPrivacy =>
      'Ја прочитав и се согласувам со Политиката за приватност.';

  @override
  String get termsPrivacyConsentResponsibilities =>
      'Ги прифаќам одговорностите на корисникот при резервација и плаќање.';

  @override
  String get termsPrivacySubmitButton => 'ПРИФАТИ И ПРОДОЛЖИ';

  @override
  String get emailVerificationTitle => 'Потврдете ја вашата е-пошта';

  @override
  String get emailVerificationSentTo => 'Испративме код за потврда до';

  @override
  String get emailVerificationInstructions =>
      'Внесете го кодот од е-поштата за да го активирате вашиот профил и да продолжите со користење на апликацијата.';

  @override
  String get emailVerificationCodeLabel => 'Код за потврда';

  @override
  String get emailVerificationCodePlaceholder => 'Внесете го кодот';

  @override
  String get emailVerificationSubmitButton => 'ПОТВРДИ';

  @override
  String get emailVerificationErrorEmptyCode =>
      'Внесете го кодот од е-поштата.';

  @override
  String get emailVerificationSuccess =>
      'Е-поштата е потврдена. Најавете се за да продолжите.';

  @override
  String get emailVerificationBadge => 'НЕ Е ПОТВРДЕНО';

  @override
  String get emailVerificationResendButton => 'ИСПРАТИ ПОВТОРНО';

  @override
  String get emailVerificationChangeEmail => 'Промени е-пошта';

  @override
  String get profileTitle => 'Мојот профил';

  @override
  String get profilePersonalDataHeading => 'Лични податоци';

  @override
  String get profilePhoneLabel => 'Телефонски број';

  @override
  String get profileCityLabel => 'Град / Локација';

  @override
  String get profileCityPlaceholder => 'Охрид, Северна Македонија';

  @override
  String get profileReservationsLabel => 'Резервации';

  @override
  String get profileSaveButton => 'Зачувај промени';

  @override
  String get providerSubjectTypeLabel => 'Тип на субјект';

  @override
  String get providerSubjectTypeIndividual => 'Физичко лице';

  @override
  String get providerSubjectTypeLegal => 'Правно лице';

  @override
  String get providerLegalEntityComingSoon =>
      'Полињата за правни лица ќе бидат достапни наскоро.';

  @override
  String get providerOfferInfoHeading => 'Информации за понудата';

  @override
  String get providerOfferNameLabel => 'Име на понуда / искуство';

  @override
  String get providerOfferNamePlaceholder => 'Гостинска соба со појадок';

  @override
  String get providerCategoryHeading => 'Категорија на понуда';

  @override
  String get providerCategoryAccommodation => 'Сместување';

  @override
  String get providerCategoryGastronomy => 'Гастрономија';

  @override
  String get providerCategoryFarmParticipation => 'Активно учество на фарма';

  @override
  String get providerCategoryDirectSales => 'Директна продажба';

  @override
  String get providerCategoryFarmEducation => 'Едукација на фарма';

  @override
  String get providerCategoryFarmRecreation =>
      'Рекреација и релаксација на фарма';

  @override
  String get providerCategoryOffFarmTours =>
      'Тури и активности надвор од фарма';

  @override
  String get providerLocationLabel => 'Локација';

  @override
  String get providerLocationPlaceholder => 'Крушево';

  @override
  String get providerActiveOffersLabel => 'Активни понуди';

  @override
  String get providerAverageRatingLabel => 'Просечна оценка';

  @override
  String get providerNotVerifiedBadge => 'НЕ Е ВЕРИФИКУВАН';

  @override
  String get providerVerifiedBadge => 'ВЕРИФИКУВАН';

  @override
  String get providerExampleName => 'Ана Трајковска';

  @override
  String get providerSetupTitle => 'Поставување профил';

  @override
  String get providerSetupSubtitle =>
      'Внесете ги основните податоци за вашиот профил';

  @override
  String get providerAddLogoLabel => 'Додади лого';

  @override
  String get providerLegalCompanyNameLabel =>
      'Име на компанија / носител на дејност';

  @override
  String get providerLegalResponsiblePersonLabel => 'Одговорно лице';

  @override
  String get providerLegalResponsiblePersonPlaceholder =>
      'Владимир Здравковски';

  @override
  String get providerLegalEmailPlaceholder => 'На пример: контакт@company.mk';

  @override
  String get providerLegalBusinessDetailsHeading => 'Деловни податоци';

  @override
  String get providerLegalTaxIdLabel => 'ЕДБ / Даночен број';

  @override
  String get providerLegalCategoryHeading => 'Категорија на дејност';

  @override
  String get providerLegalAddressLabel => 'Адреса на бизнисот';

  @override
  String get providerLegalAddressPlaceholder => 'Брајчино, Преспа';

  @override
  String get providerAdditionalContactsHeading => 'Дополнителни контакти';

  @override
  String get providerAdditionalContactLabel => 'Контакт (телефон или е-пошта)';

  @override
  String get providerAdditionalContactPlaceholder =>
      'Внесете телефон или е-пошта';

  @override
  String get providerAddContactButton => '+ Додади контакт';

  @override
  String get providerSaveAndContinueButton => 'Зачувај и продолжи';

  @override
  String get imageSourceGallery => 'Галерија';

  @override
  String get imageSourceCamera => 'Камера';

  @override
  String get navTouristHome => 'Дома';

  @override
  String get navTouristSearch => 'Пребарај';

  @override
  String get navTouristBookings => 'Резервации';

  @override
  String get navProviderDashboard => 'Табла';

  @override
  String get navProviderOffers => 'Понуди';

  @override
  String get navProviderCalendar => 'Календар';

  @override
  String get navMessages => 'Пораки';

  @override
  String get chatLoadFailed => 'Пораките не можеа да се вчитаат.';

  @override
  String get chatEmpty => 'Сè уште немате разговори.';

  @override
  String get chatMessagesLoadFailed => 'Пораките не можеа да се вчитаат.';

  @override
  String get chatNoMessages => 'Сè уште нема пораки.';

  @override
  String get chatMessageDeleted => 'Пораката е избришана';

  @override
  String get chatMessageFailed => 'Не е испратена.';

  @override
  String get chatMessageNotSent => 'Не е испратена. Допрете за нов обид.';

  @override
  String get chatConversationClosed => 'Овој разговор е затворен.';

  @override
  String get chatConversationBlocked => 'Овој разговор е блокиран.';

  @override
  String get headerTicketsTooltip => 'Мои тикети';

  @override
  String get headerNotificationsTooltip => 'Известувања';

  @override
  String get headerSettingsTooltip => 'Поставки';

  @override
  String get detailsMessageHostTooltip => 'Пиши му на домаќинот';

  @override
  String get detailsMessageHostFailed =>
      'Не успеавме да го отвориме разговорот. Обидете се повторно.';

  @override
  String get navProfile => 'Профил';

  @override
  String get settingsTitle => 'Поставки';

  @override
  String get settingsLanguageHeading => 'Јазик на апликацијата';

  @override
  String get settingsLanguageRowLabel => 'Изберете јазик';

  @override
  String get settingsNotificationsSaveFailed =>
      'Поставките за известувања не се зачувани. Обидете се повторно.';

  @override
  String get settingsNotificationsLabel => 'Известувања';

  @override
  String get settingsPrivacyHeading => 'Приватност и податоци';

  @override
  String get settingsPrivacyDescription =>
      'Во согласност со GDPR можете да ги преземете или избришете вашите лични податоци.';

  @override
  String get settingsDownloadDataButton => 'Преземи ги моите податоци';

  @override
  String get settingsDeleteAccountButton => 'Побарај бришење на сметката';

  @override
  String get settingsLogoutButton => 'Одјава';

  @override
  String get notificationsTitle => 'Известувања';

  @override
  String get notificationsUnreadSuffix => 'непрочитани известувања';

  @override
  String get notificationsLoadFailed => 'Известувањата не можеа да се вчитаат.';

  @override
  String get notificationsEmpty => 'Немате известувања.';

  @override
  String get notificationsDismissLabel => 'Отстрани го известувањето';

  @override
  String get notificationsMarkAllRead => 'Означи ги сите како прочитани';

  @override
  String get timeJustNow => 'сега';

  @override
  String get timeMinutesSuffix => 'мин';

  @override
  String get timeHoursSuffix => 'ч';

  @override
  String get timeDaysSuffix => 'ден';

  @override
  String get chatToday => 'Денес';

  @override
  String get chatInputPlaceholder => 'Напишете порака...';

  @override
  String get myTicketsTitle => 'Мои тикети';

  @override
  String get createTicketButton => 'Креирај нов тикет';

  @override
  String get ticketStatusOpen => 'ОТВОРЕН';

  @override
  String get ticketStatusInProgress => 'ВО ТЕК';

  @override
  String get ticketStatusResolved => 'РЕШЕН';

  @override
  String get ticketStatusClosed => 'ЗАТВОРЕН';

  @override
  String get ticketsLoadFailed => 'Тикетите не можат да се вчитаат.';

  @override
  String get ticketsEmpty => 'Сè уште немате тикети.';

  @override
  String get ticketLastChangedLabel => 'Последна промена';

  @override
  String get ticketDetailsTitle => 'Детали за тикетот';

  @override
  String get ticketDetailsLoadFailed => 'Тикетот не можеше да се вчита.';

  @override
  String get ticketCreatedLabel => 'Креиран';

  @override
  String get ticketAttachmentLabel => 'Прилог';

  @override
  String get newTicketTitle => 'Нов тикет за поддршка';

  @override
  String get newTicketSubtitle =>
      'Опишете го проблемот и ќе ви одговориме наскоро';

  @override
  String get newTicketCategoryLabel => 'Категорија';

  @override
  String get newTicketTitleLabel => 'Наслов';

  @override
  String get newTicketTitlePlaceholder => 'На пр. Проблем со плаќање';

  @override
  String get newTicketDescriptionLabel => 'Опис на проблемот';

  @override
  String get newTicketDescriptionPlaceholder =>
      'Опишете детално што се случи, кога и на кој оглас или резервација се однесува...';

  @override
  String get newTicketAttachmentLabel => 'Прикачи слика или документ';

  @override
  String get newTicketAttachmentOptional => '(опционално)';

  @override
  String get newTicketSubmitButton => 'Испрати барање';

  @override
  String get newTicketCategoryReservations => 'Резервации';

  @override
  String get newTicketCategoryListings => 'Огласи';

  @override
  String get newTicketCategoryPayments => 'Плаќање';

  @override
  String get newTicketCategoryProfile => 'Профил';

  @override
  String get newTicketCategoryOther => 'Друго';

  @override
  String get attachmentSourceDocument => 'Документ';

  @override
  String get dashboardTitle => 'Контролна табла';

  @override
  String get dashboardGreetingPrefix => 'Добредојдовте, ';

  @override
  String get dashboardAddListingButton => '+ Додади нова понуда';

  @override
  String get dashboardListingsSummaryHeading => 'Преглед на понуди';

  @override
  String get dashboardActiveListingsLabel => 'Активни понуди';

  @override
  String get dashboardPendingReviewListingsLabel => 'На преглед';

  @override
  String get dashboardMonthlyReservationsLabel => 'Резервации овој месец';

  @override
  String get dashboardNoPendingReservations =>
      'Немате барања што чекаат потврда.';

  @override
  String get dashboardConfirmedReservationsHeading => 'Потврдени резервации';

  @override
  String get rejectReservationDialogTitle => 'Зошто го одбивате барањето?';

  @override
  String get rejectReservationReasonHint => 'Причина (гостинот ќе ја види)';

  @override
  String get bookingRejectReasonRequired => 'Внесете причина за одбивање.';

  @override
  String get dashboardMarkCompletedButton => 'Заврши';

  @override
  String get dashboardMarkNoShowButton => 'Не се појави';

  @override
  String get outcomeCompletedDialogTitle => 'Гостинот дојде?';

  @override
  String get outcomeNoShowDialogTitle => 'Гостинот не се појави?';

  @override
  String get outcomeDialogMessage =>
      'Исходот е конечен и не може да се промени.';

  @override
  String get outcomeDialogConfirm => 'Запиши';

  @override
  String get dashboardGuestRated => 'Гостинот е оценет';

  @override
  String get dashboardPendingReservationsHeading => 'Резервации кои чекаат';

  @override
  String get dashboardCompletedReservationsHeading => 'Завршени резервации';

  @override
  String get reservationStatusPending => 'НА ЧЕКАЊЕ';

  @override
  String get reservationStatusAccepted => 'ПРИФАТЕНА';

  @override
  String get reservationStatusAcceptedTourist => 'ПОТВРДЕНА';

  @override
  String get reservationStatusRejected => 'ОДБИЕНА';

  @override
  String get reservationStatusCompleted => 'ЗАВРШЕНА';

  @override
  String get reservationStatusCancelled => 'ОТКАЖАНА';

  @override
  String get reservationDetailsStatusLabel => 'Статус на резервацијата';

  @override
  String get reservationGuestSingular => 'гостин';

  @override
  String get reservationGuestsPlural => 'гости';

  @override
  String get acceptReservationButton => 'Прифати';

  @override
  String get rejectReservationButton => 'Одбиј';

  @override
  String get rateGuestButton => 'Оцени гостин';

  @override
  String get offersTitle => 'Моите понуди';

  @override
  String get offersSubtitle => 'Управувајте со вашите понуди и нивниот статус';

  @override
  String get offersFilterAll => 'Сите';

  @override
  String get offersFilterActive => 'Активни';

  @override
  String get offersFilterPendingReview => 'На преглед';

  @override
  String get offersFilterRejected => 'Одбиени';

  @override
  String get listingStatusActive => 'АКТИВНА';

  @override
  String get listingStatusPendingReview => 'НА ПРЕГЛЕД';

  @override
  String get listingStatusRejected => 'ОДБИЕНО';

  @override
  String get listingStatusArchived => 'АРХИВИРАНО';

  @override
  String get listingReservationsThisMonthLabel => 'резервации овој месец';

  @override
  String get listingSubmittedForReviewLabel => 'Испратено на преглед';

  @override
  String get listingRejectedReasonPrefix => 'Одбиено: ';

  @override
  String get listingArchivedOnLabel => 'Архивирано на';

  @override
  String get editListingButton => 'Уреди';

  @override
  String get editAndResubmitListingButton => 'Уреди и поднеси повторно';

  @override
  String get reactivateListingButton => 'Активирај повторно';

  @override
  String get calendarTitle => 'Календар на достапност';

  @override
  String get availabilityStatusAvailable => 'Слободно';

  @override
  String get availabilityStatusOccupied => 'Зафатено';

  @override
  String get availabilityStatusBlocked => 'Блокирано';

  @override
  String get weekdayMon => 'Пон';

  @override
  String get weekdayTue => 'Вт';

  @override
  String get weekdayWed => 'Ср';

  @override
  String get weekdayThu => 'Чет';

  @override
  String get weekdayFri => 'Пет';

  @override
  String get weekdaySat => 'Саб';

  @override
  String get weekdaySun => 'Нед';

  @override
  String get blockSelectedDatesButton => 'Блокирај избрани датуми';

  @override
  String get unblockSelectedDatesButton => 'Отклучи избрани датуми';

  @override
  String get wizardHeaderTitle => 'Нова понуда';

  @override
  String get wizardStepLabel => 'Чекор';

  @override
  String get wizardStepOfLabel => 'од';

  @override
  String get wizardBackButton => 'Назад';

  @override
  String get wizardNextButton => 'Понатаму';

  @override
  String get wizardPublishButton => 'Објави';

  @override
  String get wizardCategoryFarmRecreation => 'Рекреација и релаксација';

  @override
  String get wizardCategoryOffFarmTours => 'Тури надвор од фарма';

  @override
  String get wizardStep1Heading => 'Кажете ни за вашата понуда';

  @override
  String get wizardStep1Subtitle =>
      'Изберете категорија и дадете наслов на вашата понуда.';

  @override
  String get wizardCategoryLabel => 'Категорија';

  @override
  String get wizardTitleLabel => 'Наслов на понудата';

  @override
  String get wizardTitlePlaceholder => 'На пр. Гостинска соба со појадок';

  @override
  String get wizardStep2Heading => 'Каде се наоѓа вашата понуда?';

  @override
  String get wizardStep2Subtitle =>
      'Вашата адреса ќе биде споделена со гостите дури откако ќе резервираат.';

  @override
  String get wizardLocationLabel => 'Адреса / населено место';

  @override
  String get wizardLocationPlaceholder => 'Брајчино, Преспа';

  @override
  String get wizardStep3Heading => 'Колку гости може да прифатите?';

  @override
  String get wizardStep3Subtitle => 'Ова подоцна може да го промените.';

  @override
  String get wizardGuestsLabel => 'Гости';

  @override
  String get wizardRoomsLabel => 'Соби';

  @override
  String get wizardBedsLabel => 'Кревети';

  @override
  String get wizardStep4Heading => 'Кажете им на гостите што нудите';

  @override
  String get wizardStep4Subtitle => 'Изберете ги сите нешта кои ги нудите.';

  @override
  String get wizardStep5Heading => 'Додадете фотографии';

  @override
  String get wizardStep5Subtitle =>
      'Најмалку 5 фотографии се потребни за да ја објавите понудата.';

  @override
  String get wizardStep6Heading => 'Опишете ја вашата понуда';

  @override
  String get wizardStep6Subtitle =>
      'Кратко опишете што нудите и одредете цена.';

  @override
  String get wizardDescriptionLabel => 'Опис';

  @override
  String get wizardDescriptionPlaceholder =>
      'Пространа традиционална куќа во срцето на Преспа...';

  @override
  String get wizardPriceLabel =>
      'Цена (по ноќ, доколку се работи за сместување)';

  @override
  String get wizardPricePlaceholder => '2.770 ден.';

  @override
  String get wizardPriceSuffix => 'ден.';

  @override
  String get wizardPricePerNightSuffix => 'ден. / ноќ';

  @override
  String get wizardReviewHeading => 'Преглед';

  @override
  String get wizardReviewSubtitle =>
      'Проверете ги деталите пред да ја објавите понудата.';

  @override
  String get wizardReviewTitleRow => 'Наслов';

  @override
  String get wizardReviewCategoryRow => 'Категорија';

  @override
  String get wizardReviewLocationRow => 'Локација';

  @override
  String get wizardReviewCapacityRow => 'Капацитет';

  @override
  String get wizardReviewAmenitiesRow => 'Опрема';

  @override
  String get wizardReviewPhotosRow => 'Фотографии';

  @override
  String get wizardReviewPriceRow => 'Цена';

  @override
  String get wizardRoomSingular => 'соба';

  @override
  String get wizardRoomsPlural => 'соби';

  @override
  String get wizardBedSingular => 'кревет';

  @override
  String get wizardBedsPlural => 'кревети';

  @override
  String get wizardAmenitySingular => 'нешто';

  @override
  String get wizardAmenitiesPlural => 'нешта';

  @override
  String get wizardPhotoSingular => 'фотографија';

  @override
  String get wizardPhotosPlural => 'фотографии';

  @override
  String get wizardDiscardDialogTitle => 'Да ја напуштите понудата?';

  @override
  String get wizardDiscardDialogMessage =>
      'Внесените информации нема да бидат зачувани.';

  @override
  String get wizardDiscardDialogCancel => 'Откажи';

  @override
  String get wizardDiscardDialogConfirm => 'Напушти';

  @override
  String get amenityParking => 'Бесплатен паркинг';

  @override
  String get amenityKitchen => 'Опремена кујна';

  @override
  String get amenityAirConditioning => 'Клима уред';

  @override
  String get amenityTv => 'ТВ';

  @override
  String get amenityFireplace => 'Огниште';

  @override
  String get amenityFarmAccess => 'Пристап до фарма';

  @override
  String get amenityHotWater => 'Топла вода';

  @override
  String get amenityPetsAllowed => 'Домашни миленици дозволени';

  @override
  String get offerPublishedTitle => 'Понуда испратена';

  @override
  String get offerPublishedHeading => 'Понудата е испратена на преглед!';

  @override
  String get offerPublishedSubtitle =>
      'Ќе стане видлива за гостите откако администраторот ќе ја одобри.';

  @override
  String get offerPublishedViewOffersButton => 'Прегледај ги моите понуди';

  @override
  String get offerPublishedGoToDashboardButton => 'Оди на контролна табла';

  @override
  String get rateGuestTitle => 'Оцени гостин';

  @override
  String get rateGuestQuestion => 'Како беше престојот на гостинот?';

  @override
  String get rateGuestNoteLabel => 'Белешка (опционално)';

  @override
  String get rateGuestNotePlaceholder =>
      'На пр. Одличен гостин, ја остави куќата уредна.';

  @override
  String get rateGuestHelperText =>
      'Согласно правилата на платформата, гостинот може да биде оценет само по завршена услуга каде постоела резервација.';

  @override
  String get submitRatingButton => 'Испрати оцена';

  @override
  String get ratingSavedTitle => 'Оценка';

  @override
  String get ratingSavedHeading => 'Оценката е зачувана!';

  @override
  String get homeGreetingPrefix => 'Здраво, ';

  @override
  String get homeSubtitle => 'Пронајдете го вашето следно рурално доживување';

  @override
  String get homeSearchPlaceholder => 'Пребарај дестинации, понуди...';

  @override
  String get homeCategoriesHeading => 'Категории';

  @override
  String get homeCategoriesLoadFailed => 'Категориите не можат да се вчитаат.';

  @override
  String get retryButton => 'Обиди се повторно';

  @override
  String get homeRecommendedHeading => 'Препорачано за вас';

  @override
  String get homePricePrefix => 'од ';

  @override
  String get filtersSheetTitle => 'Филтри';

  @override
  String get filtersKeywordLabel => 'Клучен збор';

  @override
  String get filtersKeywordPlaceholder => 'На пр. куќа со базен';

  @override
  String get filtersLocationLabel => 'Локација';

  @override
  String get filtersAllLocationsOption => 'Сите локации';

  @override
  String get filtersPriceRangeLabel => 'Ценовен опсег';

  @override
  String get filtersPriceRangeUnit => 'ден.';

  @override
  String get filtersDateLabel => 'Датум на престој';

  @override
  String get filtersDatePlaceholder => 'Изберете датуми';

  @override
  String get filtersRatingLabel => 'Оценка';

  @override
  String get filtersRatingAllOption => 'Сите';

  @override
  String get filtersGuestCountLabel => 'Гости';

  @override
  String get filtersGuestsTotalLabel => 'Вкупно гости';

  @override
  String get filtersGuestsChildrenLabel => 'Од нив деца';

  @override
  String filtersGuestsAdults(int count) {
    return 'Возрасни: $count';
  }

  @override
  String get filtersStepperDecrease => 'Намали';

  @override
  String get filtersStepperIncrease => 'Зголеми';

  @override
  String get filtersAmenityHeading => 'Опрема';

  @override
  String get filtersAmenitiesLoadFailed => 'Опремата не може да се вчита.';

  @override
  String get filtersClearButton => 'Избриши филтри';

  @override
  String get filtersShowResultsButton => 'Прикажи резултати';

  @override
  String get resultsTitle => 'Резултати';

  @override
  String get resultsFiltersChipLabel => 'Филтри';

  @override
  String get resultsRatingChipLabel => 'Оценка 4+';

  @override
  String get resultsPriceChipLabel => 'Цена';

  @override
  String get resultsCountSuffix => 'понуди';

  @override
  String get resultsCountLocationPrefix => 'во';

  @override
  String get resultsSortLabel => 'Прикажани по релевантност';

  @override
  String get resultsMapButtonLabel => 'Карта';

  @override
  String get mapViewTitle => 'Карта';

  @override
  String get resultsShowDetailsButton => 'Прикажи детали';

  @override
  String get resultsReservationsSuffix => 'резервации';

  @override
  String get resultsPricePerNightSuffix => 'ден./ноќ';

  @override
  String get detailsTitle => 'Детали';

  @override
  String get detailsReviewAnonymousAuthor => 'Гостин';

  @override
  String get detailsHostPrefix => 'Домаќин: ';

  @override
  String get detailsHostSincePrefix => 'Тука од ';

  @override
  String get detailsAboutHeading => 'За понудата';

  @override
  String get detailsAmenitiesHeading => 'Што нуди?';

  @override
  String get detailsLocationHeading => 'Каде се наоѓа?';

  @override
  String get detailsReserveButton => 'Резервирај';

  @override
  String get listingsLoadFailed => 'Понудите не можат да се вчитаат.';

  @override
  String get listingDetailsLoadFailed => 'Понудата не може да се вчита.';

  @override
  String get listingPricesPerItem => 'Цени по избрана ставка';

  @override
  String get listingNoRatingsYet => 'Сè уште нема оцени';

  @override
  String get listingReviewsSuffix => 'рецензии';

  @override
  String get listingPerPersonSuffix => 'по лице';

  @override
  String get detailsItemsHeading => 'Ставки и цени';

  @override
  String get resultsEmpty => 'Нема понуди што одговараат на филтрите.';

  @override
  String get resultsLoadMore => 'Прикажи повеќе';

  @override
  String get reservationFlowTitle => 'Резервација';

  @override
  String get bookingDatesUnavailableError =>
      'Избраните датуми не се достапни за оваа понуда.';

  @override
  String get bookingNoOpenNights =>
      'Оваа понуда моментално нема слободни ноќи.';

  @override
  String get bookingPriceHint => 'Изберете датуми за да ја видите цената.';

  @override
  String get bookingQuoteChanged =>
      'Цената или условите се променија. Прегледајте ја новата цена и резервирајте повторно.';

  @override
  String get bookingCancellationHeading => 'Откажување';

  @override
  String bookingRefundBeforeStart(int percent, int hours) {
    return '$percent% поврат ако откажете најмалку $hours ч. пред почетокот';
  }

  @override
  String bookingRefundUntilStart(int percent) {
    return '$percent% поврат ако откажете пред почетокот';
  }

  @override
  String get bookingNoRefund => 'Без поврат при откажување';

  @override
  String get bookingRequestSentHeading =>
      'Барањето за резервација е испратено!';

  @override
  String get bookingRequestSentSubtitle =>
      'Ќе добиете е-пошта штом понудувачот ја потврди вашата резервација.';

  @override
  String get tripDetailsHeading => 'Детали за престојот';

  @override
  String get checkInLabel => 'Пристигнување';

  @override
  String get checkOutLabel => 'Заминување';

  @override
  String get paymentDetailsHeading => 'Детали за плаќањето';

  @override
  String get serviceFeeLabel => 'Такса за услуга';

  @override
  String get totalLabel => 'Вкупно';

  @override
  String get bookingDetailsHeading => 'Детали за резервацијата';

  @override
  String get reservationDateLabel => 'Датум';

  @override
  String get reservationTimeLabel => 'Време';

  @override
  String get cancelReservationButton => 'Откажи резервација';

  @override
  String cancelReservationDeadline(String deadline) {
    return 'Може да откажете до $deadline.';
  }

  @override
  String get cancelReservationDialogTitle => 'Да се откаже резервацијата?';

  @override
  String get cancelReservationDialogMessage =>
      'Откажувањето не може да се врати.';

  @override
  String get cancelReservationReasonHint => 'Причина (не е задолжително)';

  @override
  String get cancelReservationDialogKeep => 'Назад';

  @override
  String get reservationCancelledMessage => 'Резервацијата е откажана.';

  @override
  String get reservationNumberLabel => 'Број на резервација';

  @override
  String get nightSingular => 'ноќ';

  @override
  String get nightsPlural => 'ноќи';

  @override
  String get viewMyReservationsButton => 'Прегледај ги моите резервации';

  @override
  String get backToHomeButton => 'Назад кон почетна';

  @override
  String get myReservationsTitle => 'Мои резервации';

  @override
  String get upcomingTabLabel => 'Претстојни';

  @override
  String get pastTabLabel => 'Минати';

  @override
  String get myReservationsDetailsButton => 'Прегледај детали';

  @override
  String get leaveReviewButton => 'Остави рецензија';

  @override
  String get myReservationsEmptyUpcoming => 'Нема претстојни резервации.';

  @override
  String get myReservationsEmptyPast => 'Нема минати резервации.';

  @override
  String get myReservationsLoadFailed => 'Резервациите не може да се вчитаат.';

  @override
  String get reservationLoadFailed => 'Резервацијата не може да се вчита.';

  @override
  String get leaveReviewQuestion => 'Каков беше вашиот престој?';

  @override
  String get leaveReviewTextLabel => 'Вашата рецензија';

  @override
  String get leaveReviewTextPlaceholder =>
      'Споделете го вашето искуство со идните гости...';

  @override
  String get leaveReviewDisclaimer =>
      'Рецензија може да оставите само по валидна завршена резервација, преку мобилна или веб апликација.';

  @override
  String get submitReviewButton => 'Испрати рецензија';

  @override
  String get reviewSubmittedTitle => 'Рецензија';

  @override
  String get reviewSubmittedHeading => 'Ви благодариме за рецензијата!';

  @override
  String get backToReservationsButton => 'Назад кон резервации';

  @override
  String get welcomeToApp => 'Добредојде во АгроЕкоТуризам';

  @override
  String get whoAreYou => 'Вие сте?';

  @override
  String get chooseProfile => 'Изберете го вашиот тип на профил';

  @override
  String get tourist => 'Турист';

  @override
  String get touristDescription => 'Пребарувај и резервирај уникатни искуства';

  @override
  String get owner => 'Сопственик на имот/услуги';

  @override
  String get ownerDescription => 'Огласи и управувај со своите понуди';

  @override
  String get continueText => 'ПРОДОЛЖИ';

  @override
  String get alreadyAccount => 'Веќе имате сметка? Најавете се';

  @override
  String get routeNotFoundTitle => 'Страницата не е пронајдена';

  @override
  String get routeNotFoundMessage =>
      'Оваа страница не постои или повеќе не е достапна.';

  @override
  String get routeNotFoundButton => 'ОДИ НА ПОЧЕТОК';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пред $count минути',
      one: 'пред 1 минута',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пред $count часа',
      one: 'пред 1 час',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пред $count дена',
      one: 'пред 1 ден',
    );
    return '$_temp0';
  }

  @override
  String get bookingMessageHostButton => 'Пиши му на домаќинот';

  @override
  String get bookingMessageGuestButton => 'Пиши му на гостинот';

  @override
  String get chatConfirmedBookingRequired =>
      'На домаќинот може да му пишете откако ќе имате потврдена резервација кај него.';

  @override
  String get reviewAwaitingModeration =>
      'Рецензијата ќе биде објавена откако ќе ја прегледа модератор.';

  @override
  String get listingStatusDraft => 'НАЦРТ';

  @override
  String get listingDraftInfo => 'Сè уште не е испратена на преглед.';

  @override
  String get offersEmpty => 'Сè уште немате понуди.';

  @override
  String get settingsExportDialogTitle => 'Да се преземат вашите податоци?';

  @override
  String get settingsExportDialogMessage =>
      'Ќе подготвиме ZIP-датотека со вашите лични податоци. Потоа можете да ја зачувате или да ја споделите.';

  @override
  String get settingsExportDialogConfirm => 'Преземи';

  @override
  String get settingsExportPreparing => 'Се подготвуваат податоците…';

  @override
  String get settingsExportFailed =>
      'Податоците не се преземени. Обидете се повторно.';

  @override
  String get settingsDeleteDialogTitle => 'Избриши ја сметката';

  @override
  String get settingsDeleteDialogWarning =>
      'Личните податоци се анонимизираат и сметката трајно се затвора. Претходно откажете ги или завршете ги резервациите што чекаат или се потврдени. Ова не може да се врати.';

  @override
  String get settingsDeleteDialogEmailLabel =>
      'Внесете ја вашата е-пошта за потврда';

  @override
  String get settingsDeleteDialogPasswordLabel => 'Тековна лозинка';

  @override
  String get settingsDeleteDialogConfirm => 'Избриши трајно';

  @override
  String get settingsDeleteFailed => 'Сметката не е избришана.';

  @override
  String get settingsAccountDeleted => 'Сметката е избришана.';

  @override
  String get accountDeleteActiveBookings =>
      'Пред бришење, откажете ги или завршете ги сите резервации и нарачки на производи што чекаат или се потврдени.';

  @override
  String get accountDeleteConfirmationInvalid =>
      'Внесете ја точно е-поштата на сметката.';

  @override
  String get accountDeletePasswordInvalid => 'Лозинката не е точна.';

  @override
  String get accountDeleteFailed =>
      'Сметката не може безбедно да се избрише. Ништо не е променето. Обидете се повторно или контактирајте со поддршката.';

  @override
  String get accountDeletionNotConfigured =>
      'Бришењето на сметки е привремено исклучено. Контактирајте со поддршката.';

  @override
  String get accountSelfDeleteForbidden =>
      'Администраторските сметки ги брише администратор.';

  @override
  String get profileSaved => 'Профилот е зачуван.';

  @override
  String get profileSaveFailed => 'Профилот не е зачуван. Обидете се повторно.';

  @override
  String get newTicketCategoryReviews => 'Рецензии';

  @override
  String get newTicketCategoryTechnical => 'Технички проблем';

  @override
  String get newTicketLengthHint =>
      'Насловот треба да има најмалку 4 знаци, а описот најмалку 10.';

  @override
  String get newTicketSending => 'Се испраќа…';

  @override
  String get newTicketSent => 'Тикетот е испратен.';

  @override
  String get newTicketFailed => 'Тикетот не е испратен. Обидете се повторно.';

  @override
  String get newTicketAttachmentFailed =>
      'Прилогот не може да се прикачи. Обидете се повторно или отстранете го.';

  @override
  String get providerInReviewBadge => 'ЧЕКА ПРЕГЛЕД';

  @override
  String get providerRejectedBadge => 'ОДБИЕН';

  @override
  String get providerProfileCompanyNameRequired =>
      'Името на фирмата е задолжително.';

  @override
  String get providerProfileResponsiblePersonRequired =>
      'Името (одговорното лице) е задолжително.';

  @override
  String get providerProfilePhoneInvalid =>
      'Внесете телефон во меѓународен формат, на пример +38970111222.';

  @override
  String get providerProfileEmailInvalid => 'Внесете важечка контакт е-пошта.';

  @override
  String get providerProfileNotLoaded =>
      'Профилот уште не е вчитан. Обидете се повторно.';

  @override
  String get providerProfileLogoFailed =>
      'Профилот е зачуван, но логото не можеше да се прикачи.';

  @override
  String get providerProfileChangeRequested =>
      'Барањето за промена е испратено. Промените ќе важат откако ќе ги одобри администратор.';

  @override
  String get providerProfileSubmitted => 'Профилот е испратен и чека преглед.';

  @override
  String get providerProfileSubmitFailed =>
      'Профилот не е испратен. Обидете се повторно.';

  @override
  String get providerProfileApprovedNote =>
      'Профилот е одобрен. Промените се испраќаат како барање за промена до администратор.';

  @override
  String get providerProfileSubmittedNote =>
      'Профилот чека преглед од администратор и не може да се менува додека трае прегледот.';

  @override
  String get providerProfileRejectedNote =>
      'Профилот е одбиен. Поправете го и испратете го повторно.';

  @override
  String get providerProfileLockedNote =>
      'Профилот е суспендиран или блокиран и не може да се менува.';

  @override
  String get providerProfileRequestChange => 'Побарај промена';

  @override
  String get providerProfileSubmitButton => 'Испрати на преглед';

  @override
  String get providerProfileSubmitTitle => 'Испрати го профилот на преглед?';

  @override
  String get providerProfileSubmitMessage =>
      'Администратор ќе го прегледа профилот. Додека трае прегледот, профилот не може да се менува.';

  @override
  String get providerProfileSubmitNote =>
      'Порака до администраторот (по избор)';

  @override
  String get providerProfileSubmitNoteRequired =>
      'Што е поправено по одбивањето?';

  @override
  String get providerProfileNotEditable =>
      'Профилот во моментов не може да се менува.';

  @override
  String get providerProfileMkTranslationRequired =>
      'Профилот мора да има опис на македонски.';

  @override
  String get providerProfileNotFound => 'Профилот на давател не е пронајден.';

  @override
  String get providerProfileChangePending =>
      'Веќе имате барање за промена што чека одобрување.';

  @override
  String get providerProfileChangeNotAllowed =>
      'Барање за промена може да се испрати само за одобрен профил.';

  @override
  String get calendarSaved => 'Календарот е зачуван.';

  @override
  String get calendarSaveFailed =>
      'Календарот не е зачуван. Обидете се повторно.';

  @override
  String get calendarLoadFailed => 'Календарот не можеше да се вчита.';

  @override
  String get calendarNoListings =>
      'Сè уште немате понуди. Додадете понуда за да ја уредувате достапноста.';

  @override
  String get calendarNoItems => 'Оваа понуда нема ставки со свој календар.';

  @override
  String get calendarExperienceNote =>
      'Термините за доживувања се уредуваат на веб-страницата.';

  @override
  String get calendarSuspendedNote => 'Суспендираната понуда е само за читање.';

  @override
  String get calendarItemFallback => 'Ставка';

  @override
  String get wizardPublishFailed =>
      'Понудата не е објавена. Обидете се повторно.';

  @override
  String get wizardPublishSavedAsDraft =>
      'Зачувана е како нацрт; „Обиди се повторно“ продолжува од каде што застана.';

  @override
  String get wizardPublishRetry => 'Обиди се повторно';

  @override
  String get wizardPublishingSaving => 'Се зачувува…';

  @override
  String get wizardPublishingPhotos => 'Се прикачуваат фотографии…';

  @override
  String get wizardPublishingSubmit => 'Се испраќа…';

  @override
  String get wizardTitleTooLong => 'Насловот може да има најмногу 160 знаци.';

  @override
  String get wizardDescriptionTooLong =>
      'Описот може да има најмногу 4000 знаци.';

  @override
  String get wizardRegionLabel => 'Регион';

  @override
  String get wizardMunicipalityLabel => 'Општина';

  @override
  String get wizardSettlementLabel => 'Населено место';

  @override
  String get wizardChooseHint => 'Изберете';

  @override
  String get wizardLoadingHint => 'Се вчитува…';

  @override
  String get wizardSettlementHint => 'Незадолжително';

  @override
  String get wizardAddressLabel => 'Адреса';

  @override
  String get wizardAddressPlaceholder => 'Улица и број';

  @override
  String get wizardMapNote =>
      'На мапата понудата се прикажува во центарот на населеното место (или општината). Точната точка може да ја поместите на веб-страницата.';

  @override
  String get wizardPropertyTypeLabel => 'Тип на објект';

  @override
  String get wizardPhotosLimitNote =>
      'Најмногу 11 фотографии; првата е насловна.';

  @override
  String get wizardTermsHeading => 'Услови за откажување';

  @override
  String get wizardTermsSubtitle =>
      'До кога гостинот може да откаже и колку му враќате.';

  @override
  String get wizardRefundDaysLabel => 'Поврат до (денови пред доаѓањето)';

  @override
  String get wizardRefundDaysPlaceholder => 'пр. 7';

  @override
  String get wizardRefundDaysInvalid => 'Внесете цел број денови од 0 до 365.';

  @override
  String get wizardRefundPercentLabel => 'Поврат (%)';

  @override
  String get wizardRefundPercentPlaceholder => 'пр. 100';

  @override
  String get wizardRefundPercentInvalid =>
      'Внесете процент од 0 до 100 со најмногу две децимали.';

  @override
  String get wizardTermsSentence =>
      'Гостинот добива %percent% % поврат ако откаже најмалку %days% дена пред доаѓањето. Потоа нема поврат.';

  @override
  String get wizardReviewTermsRow => 'Откажување';

  @override
  String get wizardReviewSubmitSubtitle =>
      'Проверете ги деталите. „Објави“ ја испраќа понудата на преглед; станува видлива откако ќе биде одобрена.';

  @override
  String get wizardLookupFailed =>
      'Не можеше да се вчита. Затворете и отворете го чекорот повторно.';

  @override
  String get apiErrorListingVersionConflict =>
      'Понудата е изменета на друго место. Отворете ја повторно и обидете се пак.';

  @override
  String get wizardKindLabel => 'Што нудите?';

  @override
  String get wizardKindAccommodation => 'Сместување';

  @override
  String get wizardKindExperience => 'Доживување';

  @override
  String get wizardExperienceHeading => 'За доживувањето';

  @override
  String get wizardExperienceSubtitle =>
      'Колку гости собира, колку трае и колку однапред треба да се најават.';

  @override
  String get wizardExperienceCapacityLabel => 'Најмногу гости по термин';

  @override
  String get wizardMinimumGuestsLabel => 'Најмалку гости';

  @override
  String get wizardMinimumGuestsTooHigh =>
      'Најмалку гости не може да е повеќе од најмногу гости.';

  @override
  String get wizardDurationLabel => 'Траење';

  @override
  String get wizardNoticeLabel => 'Најава однапред';

  @override
  String get wizardHoursShort => 'ч';

  @override
  String get wizardMinutesShort => 'мин';

  @override
  String get wizardSlotsHeading => 'Термини';

  @override
  String get wizardSlotsSubtitle =>
      'Кога се одржува доживувањето. Секој термин трае %duration%. Додадете најмалку еден.';

  @override
  String get wizardAddSlot => '+ Додај термин';

  @override
  String get wizardRemoveSlot => 'Отстрани термин';

  @override
  String get wizardSlotInPast => 'Терминот мора да биде во иднина.';

  @override
  String get wizardPricingLabel => 'Начин на наплата';

  @override
  String get wizardPricingPerPerson => 'По лице';

  @override
  String get wizardPricingPerSlot => 'По термин';

  @override
  String get wizardExperiencePriceLabel => 'Цена (МКД, 0 значи бесплатно)';

  @override
  String get wizardPricePerPersonSuffix => '/ лице';

  @override
  String get wizardPricePerSlotSuffix => '/ термин';

  @override
  String get wizardReviewSlotsRow => 'Термини';

  @override
  String get wizardPublishingSlots => 'Се зачувуваат термините…';

  @override
  String get providerCancelRefundNote =>
      'Гостинот веќе платил, па ќе му се вратат парите.';

  @override
  String get providerBookingCancelledMessage => 'Резервацијата е откажана.';

  @override
  String get reviewFromGuestHeading => 'Рецензија од гостинот';

  @override
  String get reviewReplyYourAnswer => 'Ваш одговор';

  @override
  String get reviewReplyButton => 'Одговори';

  @override
  String get reviewReplyEditButton => 'Уреди го одговорот';

  @override
  String get reviewReplyDialogTitle => 'Одговор на рецензијата';

  @override
  String get reviewReplyHint => 'Вашиот одговор ќе биде јавен по одобрување';

  @override
  String get reviewReplySend => 'Испрати';

  @override
  String get reviewReplySentMessage => 'Одговорот е испратен на одобрување.';

  @override
  String get reviewReplyStatusPending => 'чека одобрување';

  @override
  String get reviewReplyStatusApproved => 'објавен';

  @override
  String get reviewReplyStatusRejected => 'одбиен';

  @override
  String get chatOlderMessagesButton => 'Прикажи постари пораки';

  @override
  String get chatOlderMessagesFailed => 'Постарите пораки не се вчитаа.';
}
