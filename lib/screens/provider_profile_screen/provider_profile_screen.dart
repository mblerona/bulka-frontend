import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/provider_profile/provider_profile_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/models/provider_profile.dart';
import 'package:agroekoturizam/models/registration_profile.dart';
import 'package:agroekoturizam/widgets/labeled_text_field.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';
import 'package:agroekoturizam/widgets/status_badge.dart';
import 'package:agroekoturizam/widgets/subject_type_toggle.dart';
import 'package:agroekoturizam/widgets/xfile_image.dart';

class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({super.key, this.profile});

  /// Null shows the signed-in user (or the sample provider when nobody is
  /// signed in, e.g. in tests).
  final RegistrationProfile? profile;

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  RegistrationProfile get _profile {
    if (widget.profile case final profile?) return profile;
    final user = context.read<AuthBloc>().state.user;
    if (user != null) return RegistrationProfile.fromAuthUser(user);
    return RegistrationProfile(
      fullName: AppStrings.providerExampleName,
      email: AppStrings.providerExampleEmail,
      phone: AppStrings.providerExamplePhone,
    );
  }

  bool get _signedIn => context.read<AuthBloc>().state.user != null;

  /// The backend's profile once loaded (null when signed out, or before).
  ProviderProfile? get _backendProfile =>
      _signedIn ? context.read<ProviderProfileBloc>().state.profile : null;

  // Read here; `build` watches the same blocs so the screen rebuilds.
  ListingsState get _listings => context.read<ListingsBloc>().state;
  ListingReviewsState get _reviews => context.read<ListingReviewsBloc>().state;

  /// The signed-in host's listings from the backend; the sample listings
  /// when nobody is signed in (tests, the screen catalog).
  List<ProviderListing> get _myListings {
    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId == null) return _listings.listings;
    return context.read<ProviderListingsBloc>().state.forProvider(userId);
  }

  int get _activeOffersCount =>
      _myListings.where((l) => l.status == ListingStatus.active).length;

  // Average of active listings' own *effective* ratings (the real review
  // average where reviews exist, same as everywhere else in the app) — 0
  // if none are rated yet.
  double get _averageRating {
    final ratings = _myListings
        .where((l) => l.status == ListingStatus.active)
        .map((l) => _reviews.effectiveRating(l))
        .whereType<double>()
        .toList();
    if (ratings.isEmpty) return 0;
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }

  // ── Физичко лице (individual) fields ──
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _offerNameController;
  late final TextEditingController _locationController;

  late String _savedName;
  late String _savedPhone;
  late String _savedOfferName;
  late String _savedLocation;

  // ── Правно лице (legal entity) fields ──
  late final TextEditingController _companyNameController;
  late final TextEditingController _responsiblePersonController;
  late final TextEditingController _legalPhoneController;
  late final TextEditingController _legalEmailController;
  late final TextEditingController _taxIdController;
  late final TextEditingController _businessAddressController;

  late String _savedCompanyName;
  late String _savedResponsiblePerson;
  late String _savedLegalPhone;
  late String _savedLegalEmail;
  late String _savedTaxId;
  late String _savedBusinessAddress;

  final List<TextEditingController> _contactControllers = [];
  List<String> _savedContacts = [];

  File? _logoFile;
  String? _savedLogoPath;

  int _subjectTypeIndex = 0;
  int _savedSubjectTypeIndex = 0;

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _savedName = _profile.fullName;
    _savedPhone = _profile.phone;
    _savedOfferName = '';
    _savedLocation = '';
    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId != null) {
      context.read<ProviderListingsBloc>().add(
        ProviderListingsRequested(userId),
      );
      context.read<ProviderProfileBloc>().add(const ProviderProfileRequested());
    }

    _nameController = TextEditingController(text: _savedName)
      ..addListener(_handleFieldChanged);
    _phoneController = TextEditingController(text: _savedPhone)
      ..addListener(_handleFieldChanged);
    _offerNameController = TextEditingController(text: _savedOfferName)
      ..addListener(_handleFieldChanged);
    _locationController = TextEditingController(text: _savedLocation)
      ..addListener(_handleFieldChanged);

    _savedCompanyName = '';
    // Responsible person / phone / email can be taken straight from what
    // was entered at registration, same as the Физичко лице fields above.
    _savedResponsiblePerson = _profile.fullName;
    _savedLegalPhone = _profile.phone;
    _savedLegalEmail = _profile.email;
    _savedTaxId = '';
    _savedBusinessAddress = '';

    _companyNameController = TextEditingController(text: _savedCompanyName)
      ..addListener(_handleFieldChanged);
    _responsiblePersonController = TextEditingController(
      text: _savedResponsiblePerson,
    )..addListener(_handleFieldChanged);
    _legalPhoneController = TextEditingController(text: _savedLegalPhone)
      ..addListener(_handleFieldChanged);
    _legalEmailController = TextEditingController(text: _savedLegalEmail)
      ..addListener(_handleFieldChanged);
    _taxIdController = TextEditingController(text: _savedTaxId)
      ..addListener(_handleFieldChanged);
    _businessAddressController = TextEditingController(
      text: _savedBusinessAddress,
    )..addListener(_handleFieldChanged);

    _contactControllers.add(
      TextEditingController()..addListener(_handleFieldChanged),
    );
    _savedContacts = _contactValues;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _offerNameController.dispose();
    _locationController.dispose();
    _companyNameController.dispose();
    _responsiblePersonController.dispose();
    _legalPhoneController.dispose();
    _legalEmailController.dispose();
    _taxIdController.dispose();
    _businessAddressController.dispose();
    for (final controller in _contactControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> get _contactValues =>
      _contactControllers.map((c) => c.text).toList();

  void _handleFieldChanged() {
    _recomputeHasChanges();
  }

  void _recomputeHasChanges() {
    final subjectChanged = _subjectTypeIndex != _savedSubjectTypeIndex;
    final changed =
        subjectChanged ||
        (_subjectTypeIndex == 1 ? _hasLegalChanges : _hasIndividualChanges);
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  bool get _hasIndividualChanges =>
      _nameController.text != _savedName ||
      _phoneController.text != _savedPhone ||
      _offerNameController.text != _savedOfferName ||
      _locationController.text != _savedLocation;

  bool get _hasLegalChanges =>
      _companyNameController.text != _savedCompanyName ||
      _responsiblePersonController.text != _savedResponsiblePerson ||
      _legalPhoneController.text != _savedLegalPhone ||
      _legalEmailController.text != _savedLegalEmail ||
      _taxIdController.text != _savedTaxId ||
      _businessAddressController.text != _savedBusinessAddress ||
      !listEquals(_contactValues, _savedContacts) ||
      _logoFile?.path != _savedLogoPath;

  void _addContact() {
    setState(() {
      _contactControllers.add(
        TextEditingController()..addListener(_handleFieldChanged),
      );
    });
    _recomputeHasChanges();
  }

  void _removeContact(int index) {
    final removed = _contactControllers.removeAt(index);
    removed.dispose();
    setState(() {});
    _recomputeHasChanges();
  }

  Future<ImageSource?> _showImageSourceSheet() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.dsRadiusLg),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.agroForest950,
              ),
              title: Text(AppStrings.imageSourceGallery),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: AppColors.agroForest950,
              ),
              title: Text(AppStrings.imageSourceCamera),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLogo() async {
    final source = await _showImageSourceSheet();
    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _logoFile = File(picked.path));
    _recomputeHasChanges();
  }

  /// Fills the form from the backend's profile (after it loads or is
  /// saved). Fields the profile leaves empty keep what came from the
  /// account (name, phone, email).
  void _applyProfile(ProviderProfile profile) {
    String pick(String? value, String fallback) =>
        (value?.trim().isNotEmpty ?? false) ? value!.trim() : fallback;

    _nameController.text = pick(profile.responsiblePerson, _savedName);
    _phoneController.text = pick(profile.contactPhone, _savedPhone);
    _offerNameController.text = pick(profile.businessName, _savedOfferName);
    _locationController.text = pick(profile.companyAddress, _savedLocation);
    _companyNameController.text = pick(profile.companyName, _savedCompanyName);
    _responsiblePersonController.text = pick(
      profile.responsiblePerson,
      _savedResponsiblePerson,
    );
    _legalPhoneController.text = pick(profile.contactPhone, _savedLegalPhone);
    _legalEmailController.text = pick(profile.contactEmail, _savedLegalEmail);
    _taxIdController.text = pick(profile.companyTaxNumber, _savedTaxId);
    _businessAddressController.text = pick(
      profile.companyAddress,
      _savedBusinessAddress,
    );
    // The old fields are still on screen until the next frame.
    final old = List.of(_contactControllers);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in old) {
        controller.dispose();
      }
    });
    _contactControllers
      ..clear()
      ..addAll([
        for (final contact
            in profile.additionalContacts.isEmpty
                ? const ['']
                : profile.additionalContacts)
          TextEditingController(text: contact)
            ..addListener(_handleFieldChanged),
      ]);
    _subjectTypeIndex = profile.isCompany ? 1 : 0;
    _logoFile = null;
    _markSaved();
  }

  /// The form as the backend's profile, or a message saying what to fix.
  (ProviderProfile?, String?) _profileFromForm(ProviderProfile base) {
    final isCompany = _subjectTypeIndex == 1;
    final person = (isCompany ? _responsiblePersonController : _nameController)
        .text
        .trim();
    final phone = (isCompany ? _legalPhoneController : _phoneController).text
        .trim();
    final email = isCompany
        ? _legalEmailController.text.trim()
        : (base.contactEmail.isNotEmpty ? base.contactEmail : _profile.email);
    final companyName = _companyNameController.text.trim();

    if (isCompany && companyName.isEmpty) {
      return (null, AppStrings.providerProfileCompanyNameRequired);
    }
    if (person.isEmpty) {
      return (null, AppStrings.providerProfileResponsiblePersonRequired);
    }
    if (!ProviderProfile.isValidPhone(phone)) {
      return (null, AppStrings.providerProfilePhoneInvalid);
    }
    if (!ProviderProfile.isValidEmail(email)) {
      return (null, AppStrings.providerProfileEmailInvalid);
    }
    final offerName = _offerNameController.text.trim();
    final businessName = isCompany
        ? (base.businessName.isNotEmpty ? base.businessName : companyName)
        : (offerName.isNotEmpty ? offerName : person);
    return (
      base.copyWith(
        businessName: businessName,
        isCompany: isCompany,
        companyName: isCompany ? companyName : '',
        companyTaxNumber: isCompany ? _taxIdController.text.trim() : '',
        companyAddress: isCompany
            ? _businessAddressController.text.trim()
            : _locationController.text.trim(),
        responsiblePerson: person,
        contactEmail: email,
        contactPhone: phone,
        additionalContacts: isCompany
            ? _contactValues
            : base.additionalContacts,
      ),
      null,
    );
  }

  void _handleSave() {
    if (_signedIn) {
      final base = _backendProfile;
      if (base == null) {
        _showMessage(AppStrings.providerProfileNotLoaded);
        return;
      }
      final (profile, problem) = _profileFromForm(base);
      if (profile == null) {
        _showMessage(problem!);
        return;
      }
      context.read<ProviderProfileBloc>().add(
        ProviderProfileSaved(profile, logoPath: _logoFile?.path),
      );
      return;
    }
    // Signed out (sample data): kept on the screen only.
    _markSaved();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmSubmit(ProviderProfileStatus status) async {
    final noteRequired = status == ProviderProfileStatus.rejected;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _SubmitDialog(noteRequired: noteRequired),
    );
    if (note == null || !mounted) return;
    context.read<ProviderProfileBloc>().add(
      ProviderProfileSubmitted(note: note),
    );
  }

  void _onProfileChanged(BuildContext context, ProviderProfileState state) {
    final profile = state.profile;
    if (state.loadStatus == ProviderProfileLoadStatus.loaded &&
        profile != null &&
        state.save.status != ProviderProfileActionStatus.sending) {
      _applyProfile(profile);
    }
  }

  void _onSaveChanged(BuildContext context, ProviderProfileState state) {
    final save = state.save;
    if (save.status == ProviderProfileActionStatus.done) {
      final profile = state.profile;
      if (profile != null && !save.changeRequested) {
        _applyProfile(profile);
      } else {
        _markSaved();
      }
      _showMessage(
        save.logoFailed
            ? AppStrings.providerProfileLogoFailed
            : save.changeRequested
            ? AppStrings.providerProfileChangeRequested
            : AppStrings.profileSaved,
      );
    } else if (save.status == ProviderProfileActionStatus.failed) {
      _showMessage(save.error?.message ?? AppStrings.profileSaveFailed);
    }
  }

  void _onSubmitChanged(BuildContext context, ProviderProfileState state) {
    final submit = state.submit;
    if (submit.status == ProviderProfileActionStatus.done) {
      _showMessage(AppStrings.providerProfileSubmitted);
    } else if (submit.status == ProviderProfileActionStatus.failed) {
      _showMessage(
        submit.error?.message ?? AppStrings.providerProfileSubmitFailed,
      );
    }
  }

  void _markSaved() {
    setState(() {
      _savedName = _nameController.text;
      _savedPhone = _phoneController.text;
      _savedOfferName = _offerNameController.text;
      _savedLocation = _locationController.text;

      _savedCompanyName = _companyNameController.text;
      _savedResponsiblePerson = _responsiblePersonController.text;
      _savedLegalPhone = _legalPhoneController.text;
      _savedLegalEmail = _legalEmailController.text;
      _savedTaxId = _taxIdController.text;
      _savedBusinessAddress = _businessAddressController.text;
      _savedContacts = _contactValues;
      _savedLogoPath = _logoFile?.path;

      _savedSubjectTypeIndex = _subjectTypeIndex;
      _hasChanges = false;
    });
  }

  String get _initials {
    final parts = _nameController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final second = parts.length > 1 ? parts[1].characters.first : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProviderProfileBloc, ProviderProfileState>(
          listenWhen: (before, now) =>
              before.loadStatus != now.loadStatus &&
              now.loadStatus == ProviderProfileLoadStatus.loaded,
          listener: _onProfileChanged,
        ),
        BlocListener<ProviderProfileBloc, ProviderProfileState>(
          listenWhen: (before, now) =>
              before.save.status != now.save.status &&
              now.save.status != ProviderProfileActionStatus.sending,
          listener: _onSaveChanged,
        ),
        BlocListener<ProviderProfileBloc, ProviderProfileState>(
          listenWhen: (before, now) =>
              before.submit.status != now.submit.status &&
              now.submit.status != ProviderProfileActionStatus.sending,
          listener: _onSubmitChanged,
        ),
      ],
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    context.watch<ListingsBloc>();
    context.watch<ProviderListingsBloc>();
    context.watch<ListingReviewsBloc>();
    context.watch<ProviderProfileBloc>();
    final isLegalEntity = _subjectTypeIndex == 1;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          isLegalEntity
              ? ScreenHeader(
                  showActions: true,
                  title: AppStrings.providerSetupTitle,
                  subtitle: AppStrings.providerSetupSubtitle,
                  titleFontSize: AppDimensions.dsHeaderSubtitleTitleFontSize,
                  bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
                  contentGap: AppDimensions.dsHeaderSubtitleGap,
                  subtitleFontSize: AppDimensions.dsSubheadingFontSize,
                )
              : ScreenHeader(
                  showActions: true,
                  title: AppStrings.profileTitle,
                  titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
                  bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
                  contentGap: AppDimensions.dsCompactHeaderGap,
                ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppDimensions.dsBodyHorizontalPadding,
                  right: AppDimensions.dsBodyHorizontalPadding,
                  top: AppDimensions.dsBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: isLegalEntity
                    ? _buildLegalEntityBody()
                    : _buildIndividualBody(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AvatarRow(
          initials: _initials,
          nameController: _nameController,
          email: _profile.email,
          status: _backendProfile?.status,
        ),
        const SizedBox(height: AppDimensions.profileBodyGap),
        _sectionHeading(AppStrings.providerSubjectTypeLabel),
        const SizedBox(height: AppDimensions.providerSubjectTypeGap),
        SubjectTypeToggle(
          options: [
            AppStrings.providerSubjectTypeIndividual,
            AppStrings.providerSubjectTypeLegal,
          ],
          selectedIndex: _subjectTypeIndex,
          onChanged: (index) {
            setState(() => _subjectTypeIndex = index);
            _recomputeHasChanges();
          },
        ),
        const SizedBox(height: AppDimensions.profileBodyGap),
        _sectionHeading(AppStrings.profilePersonalDataHeading),
        const SizedBox(height: AppDimensions.profileBodyGap),
        LabeledTextField(
          label: AppStrings.registerNameLabel,
          hintText: AppStrings.registerNamePlaceholder,
          controller: _nameController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.profilePhoneLabel,
          hintText: AppStrings.registerPhonePlaceholder,
          keyboardType: TextInputType.phone,
          controller: _phoneController,
        ),
        const SizedBox(height: AppDimensions.profileBodyGap),
        _sectionHeading(AppStrings.providerOfferInfoHeading),
        const SizedBox(height: AppDimensions.profileBodyGap),
        LabeledTextField(
          label: AppStrings.providerOfferNameLabel,
          hintText: AppStrings.providerOfferNamePlaceholder,
          controller: _offerNameController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.providerLocationLabel,
          hintText: AppStrings.providerLocationPlaceholder,
          controller: _locationController,
        ),
        const SizedBox(height: AppDimensions.profileBodyGap),
        Row(
          children: [
            _StatCard(
              value: '$_activeOffersCount',
              label: AppStrings.providerActiveOffersLabel,
            ),
            const SizedBox(width: AppDimensions.profileStatsRowGap),
            _StatCard(
              value: '${_averageRating.toStringAsFixed(1)} ★',
              label: AppStrings.providerAverageRatingLabel,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.profileBodyGap),
        ..._saveSection(AppStrings.profileSaveButton),
      ],
    );
  }

  Widget _buildLegalEntityBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: _LogoUploadAvatar(
            imageFile: _logoFile,
            imageUrl: context.read<ProviderProfileBloc>().state.logo?.imageUrl,
            onTap: _pickLogo,
          ),
        ),
        const SizedBox(height: AppDimensions.providerSetupSectionGap),
        _sectionHeading(AppStrings.providerSubjectTypeLabel),
        const SizedBox(height: AppDimensions.providerSubjectTypeGap),
        SubjectTypeToggle(
          options: [
            AppStrings.providerSubjectTypeIndividual,
            AppStrings.providerSubjectTypeLegal,
          ],
          selectedIndex: _subjectTypeIndex,
          onChanged: (index) {
            setState(() => _subjectTypeIndex = index);
            _recomputeHasChanges();
          },
        ),
        const SizedBox(height: AppDimensions.providerSetupSectionGap),
        LabeledTextField(
          label: AppStrings.providerLegalCompanyNameLabel,
          hintText: AppStrings.providerLegalCompanyNamePlaceholder,
          controller: _companyNameController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.providerLegalResponsiblePersonLabel,
          hintText: AppStrings.providerLegalResponsiblePersonPlaceholder,
          controller: _responsiblePersonController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.profilePhoneLabel,
          hintText: AppStrings.registerPhonePlaceholder,
          keyboardType: TextInputType.phone,
          controller: _legalPhoneController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.emailLabel,
          hintText: AppStrings.providerLegalEmailPlaceholder,
          keyboardType: TextInputType.emailAddress,
          controller: _legalEmailController,
        ),
        const SizedBox(height: AppDimensions.providerSetupSectionGap),
        _sectionHeading(AppStrings.providerLegalBusinessDetailsHeading),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.providerLegalTaxIdLabel,
          hintText: AppStrings.providerLegalTaxIdPlaceholder,
          keyboardType: TextInputType.number,
          controller: _taxIdController,
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
        LabeledTextField(
          label: AppStrings.providerLegalAddressLabel,
          hintText: AppStrings.providerLegalAddressPlaceholder,
          controller: _businessAddressController,
        ),
        const SizedBox(height: AppDimensions.providerSetupSectionGap),
        _sectionHeading(AppStrings.providerAdditionalContactsHeading),
        const SizedBox(height: AppDimensions.providerContactsSectionGap),
        for (var i = 0; i < _contactControllers.length; i++) ...[
          _ContactRow(
            controller: _contactControllers[i],
            onRemove: i == 0 ? null : () => _removeContact(i),
          ),
          if (i != _contactControllers.length - 1)
            const SizedBox(height: AppDimensions.profileFieldsGap),
        ],
        const SizedBox(height: AppDimensions.providerContactsSectionGap),
        SecondaryButton(
          label: AppStrings.providerAddContactButton,
          onPressed: _addContact,
        ),
        const SizedBox(height: AppDimensions.providerSetupSectionGap),
        ..._saveSection(AppStrings.providerSaveAndContinueButton),
      ],
    );
  }

  /// The save button, plus (signed in) where the profile is in review and
  /// "Испрати на преглед" for a saved draft or rejected profile.
  List<Widget> _saveSection(String saveLabel) {
    final state = context.read<ProviderProfileBloc>().state;
    final profile = _backendProfile;
    final saving = state.save.status == ProviderProfileActionStatus.sending;
    final submitting =
        state.submit.status == ProviderProfileActionStatus.sending;
    final status = profile?.status;
    final note = switch (status) {
      ProviderProfileStatus.approved => AppStrings.providerProfileApprovedNote,
      ProviderProfileStatus.submitted =>
        AppStrings.providerProfileSubmittedNote,
      ProviderProfileStatus.rejected => [
        AppStrings.providerProfileRejectedNote,
        ?profile?.rejectionReason,
      ].join(' '),
      ProviderProfileStatus.suspended ||
      ProviderProfileStatus.blocked => AppStrings.providerProfileLockedNote,
      _ => null,
    };
    final locked =
        status == ProviderProfileStatus.suspended ||
        status == ProviderProfileStatus.blocked ||
        status == ProviderProfileStatus.submitted;
    return [
      if (note != null) ...[
        Text(
          note,
          style: const TextStyle(
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroInk500,
          ),
        ),
        const SizedBox(height: AppDimensions.profileFieldsGap),
      ],
      PrimaryButton(
        label: saving
            ? AppStrings.newTicketSending
            : status == ProviderProfileStatus.approved
            ? AppStrings.providerProfileRequestChange
            : saveLabel,
        backgroundColor: AppColors.actionPrimary,
        disabledForegroundColor: AppColors.white,
        onPressed: _hasChanges && !saving && !locked ? _handleSave : null,
      ),
      if (status != null && status.canSubmit) ...[
        const SizedBox(height: AppDimensions.profileFieldsGap),
        SecondaryButton(
          label: AppStrings.providerProfileSubmitButton,
          // Unsaved changes are saved first.
          onPressed: _hasChanges || saving || submitting
              ? null
              : () => _confirmSubmit(status),
        ),
      ],
    ];
  }

  Widget _sectionHeading(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: AppDimensions.profileSectionHeadingFontSize,
        color: AppColors.agroForest950,
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow({
    required this.initials,
    required this.nameController,
    required this.email,
    this.status,
  });

  final String initials;
  final TextEditingController nameController;
  final String email;

  /// The backend's review status; null (signed out) shows "not verified".
  final ProviderProfileStatus? status;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: AppDimensions.profileAvatarSize,
          height: AppDimensions.profileAvatarSize,
          decoration: const BoxDecoration(
            color: AppColors.profileSoftMint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: AppDimensions.profileAvatarInitialsFontSize,
              color: AppColors.agroInk500,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.profileAvatarRowGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: nameController,
                builder: (context, value, _) => Text(
                  value.text,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppDimensions.profileNameFontSize,
                    color: AppColors.agroForest950,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.profileNameColGap),
              // Email is display-only on this screen — it isn't part of the
              // editable "Лични податоци" fields.
              Text(
                email,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: AppDimensions.profileEmailFontSize,
                  color: AppColors.profileSecondaryText,
                ),
              ),
              const SizedBox(height: AppDimensions.profileNameColGap),
              StatusBadge(
                label: switch (status) {
                  ProviderProfileStatus.approved =>
                    AppStrings.providerVerifiedBadge,
                  ProviderProfileStatus.submitted =>
                    AppStrings.providerInReviewBadge,
                  ProviderProfileStatus.rejected =>
                    AppStrings.providerRejectedBadge,
                  _ => AppStrings.providerNotVerifiedBadge,
                },
                backgroundColor: status == ProviderProfileStatus.approved
                    ? AppColors.profileSoftMint
                    : AppColors.agroGold100,
                textColor: status == ProviderProfileStatus.approved
                    ? AppColors.agroInk500
                    : AppColors.agroForest950,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        width: AppDimensions.profileStatCardWidth,
        padding: const EdgeInsets.all(AppDimensions.profileStatCardPadding),
        decoration: BoxDecoration(
          color: AppColors.profileStatCardBackground,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppDimensions.profileStatNumberFontSize,
                color: AppColors.agroInk500,
              ),
            ),
            const SizedBox(height: AppDimensions.profileStatCardGap),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.profileStatLabelFontSize,
                color: AppColors.profileSecondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular, tappable company-logo picker with a camera edit badge — the
/// "Avatar Upload" component from the Правно лице Figma frame. Unlike the
/// individual variant's read-only initials avatar, this one is a real image
/// picker since a legal entity's profile is expected to carry an actual
/// logo image.
class _LogoUploadAvatar extends StatelessWidget {
  const _LogoUploadAvatar({
    required this.imageFile,
    required this.onTap,
    this.imageUrl,
  });

  /// A newly picked logo, not saved yet.
  final File? imageFile;

  /// The saved logo from the backend.
  final String? imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: AppDimensions.providerLogoAvatarSize,
            height: AppDimensions.providerLogoAvatarSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: AppDimensions.providerLogoAvatarSize,
                  height: AppDimensions.providerLogoAvatarSize,
                  decoration: BoxDecoration(
                    color: AppColors.profileSoftMint,
                    shape: BoxShape.circle,
                    image: imageFile != null
                        ? DecorationImage(
                            image: xfileImageProvider(imageFile!.path),
                            fit: BoxFit.cover,
                          )
                        : imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: AppDimensions.providerLogoEditBadgeSize,
                    height: AppDimensions.providerLogoEditBadgeSize,
                    decoration: BoxDecoration(
                      color: AppColors.agroForest950,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: AppDimensions.providerLogoEditBadgeBorderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.camera_alt,
                      size: AppDimensions.providerLogoEditBadgeIconSize,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.providerLogoCaptionGap),
        Text(
          AppStrings.providerAddLogoLabel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.providerLogoCaptionFontSize,
            color: AppColors.agroInk500,
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.controller, this.onRemove});

  final TextEditingController controller;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final field = LabeledTextField(
      label: AppStrings.providerAdditionalContactLabel,
      hintText: AppStrings.providerAdditionalContactPlaceholder,
      controller: controller,
    );
    if (onRemove == null) return field;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: field),
        IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18, color: AppColors.agroInk500),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
      ],
    );
  }
}

/// "Испрати на преглед": an optional note for the admin, required after a
/// rejection (what was fixed). Pops the note, or null when cancelled.
class _SubmitDialog extends StatefulWidget {
  const _SubmitDialog({required this.noteRequired});

  final bool noteRequired;

  @override
  State<_SubmitDialog> createState() => _SubmitDialogState();
}

class _SubmitDialogState extends State<_SubmitDialog> {
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = !widget.noteRequired || _note.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(AppStrings.providerProfileSubmitTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.providerProfileSubmitMessage),
          const SizedBox(height: AppDimensions.profileFieldsGap),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: widget.noteRequired
                  ? AppStrings.providerProfileSubmitNoteRequired
                  : AppStrings.providerProfileSubmitNote,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.cancelReservationDialogKeep),
        ),
        TextButton(
          onPressed: canSend
              ? () => Navigator.of(context).pop(_note.text.trim())
              : null,
          child: Text(AppStrings.providerProfileSubmitButton),
        ),
      ],
    );
  }
}
