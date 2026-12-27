import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/amenities/amenities_bloc.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/categories/categories_bloc.dart';
import 'package:agroekoturizam/blocs/create_offer/create_offer_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/regions/regions_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';
import 'package:agroekoturizam/core/utils/price_format.dart';
import 'package:agroekoturizam/models/listing_category.dart';
import 'package:agroekoturizam/models/create_listing_draft.dart';
import 'package:agroekoturizam/models/create_offer.dart';
import 'package:agroekoturizam/models/home_category.dart';
import 'package:agroekoturizam/models/listing_amenity.dart';
import 'package:agroekoturizam/widgets/app_checkbox.dart';
import 'package:agroekoturizam/widgets/form_error_text.dart';
import 'package:agroekoturizam/widgets/labeled_text_field.dart';
import 'package:agroekoturizam/widgets/photo_grid.dart';
import 'package:agroekoturizam/widgets/date_range_picker_theme.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';
import 'package:agroekoturizam/widgets/xfile_image.dart';

/// The entire Create Offer flow (7 steps, 8 signed in) as one route/widget — every step is
/// just a different `_currentStep` rendering of the same `State`, sharing
/// one mutable [CreateListingDraft] for the whole session. This is what
/// makes "data survives Next/Back/rebuilds" trivially true: nothing is
/// ever disposed between steps, unlike a per-step-pushed-route design
/// would require.
class CreateOfferWizardScreen extends StatefulWidget {
  const CreateOfferWizardScreen({super.key});

  @override
  State<CreateOfferWizardScreen> createState() =>
      _CreateOfferWizardScreenState();
}

enum _Step {
  basics,
  place,
  capacity,
  slots,
  amenities,
  photos,
  description,
  terms,
  review,
}

class _CreateOfferWizardScreenState extends State<CreateOfferWizardScreen> {
  final CreateListingDraft _draft = CreateListingDraft();

  /// Signed in, "Објави" creates the listing on the backend
  /// ([CreateOfferBloc]) and the wizard asks what the backend needs
  /// (category, municipality, address, property type, cancellation terms).
  /// Signed out (tests, the screen catalog) it adds a sample listing.
  late final bool _signedIn = context.read<AuthBloc>().state.user != null;

  /// An experience also gets a time-slot step.
  List<_Step> get _steps => [
    _Step.basics,
    _Step.place,
    _Step.capacity,
    if (_signedIn && _draft.isExperience) _Step.slots,
    _Step.amenities,
    _Step.photos,
    _Step.description,
    if (_signedIn) _Step.terms,
    _Step.review,
  ];

  int _currentStep = 0;

  _Step get _step => _steps[_currentStep];

  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _refundDaysController;
  late final TextEditingController _refundPercentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController()
      ..addListener(() => setState(() => _draft.title = _titleController.text));
    _locationController = TextEditingController()
      ..addListener(
        () => setState(() => _draft.location = _locationController.text),
      );
    _addressController = TextEditingController()
      ..addListener(
        () => setState(() => _draft.addressLine = _addressController.text),
      );
    _descriptionController = TextEditingController()
      ..addListener(
        () => setState(() => _draft.description = _descriptionController.text),
      );
    _priceController = TextEditingController()
      ..addListener(
        () => setState(
          () => _draft.price = double.tryParse(
            _priceController.text.trim().replaceAll(',', '.'),
          ),
        ),
      );
    _refundDaysController = TextEditingController()
      ..addListener(
        () => setState(
          () => _draft.refundDaysBefore = _refundDaysController.text,
        ),
      );
    _refundPercentController = TextEditingController()
      ..addListener(
        () => setState(
          () => _draft.refundPercentage = _refundPercentController.text,
        ),
      );
    if (_signedIn) {
      final language = context.read<LocaleBloc>().state.locale.languageCode;
      context.read<CreateOfferBloc>().add(CreateOfferStarted(language));
      final categories = context.read<CategoriesBloc>();
      if (categories.state.needsLoadFor(language)) {
        categories.add(CategoriesRequested(language));
      }
      final amenities = context.read<AmenitiesBloc>();
      if (amenities.state.needsLoadFor(language)) {
        amenities.add(AmenitiesRequested(language));
      }
      final regions = context.read<RegionsBloc>();
      if (regions.state.needsLoadFor(language)) {
        regions.add(RegionsRequested(language));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _refundDaysController.dispose();
    _refundPercentController.dispose();
    super.dispose();
  }

  bool get _publishing =>
      _signedIn &&
      context.read<CreateOfferBloc>().state.publish.status ==
          PublishStatus.sending;

  bool get _isCurrentStepValid {
    if (!_signedIn) {
      return switch (_step) {
        _Step.basics => _draft.isStep1Valid,
        _Step.place => _draft.isStep2Valid,
        _Step.capacity => _draft.isStep3Valid,
        _Step.amenities => _draft.isStep4Valid,
        _Step.photos => _draft.isStep5Valid,
        _Step.description => _draft.isStep6Valid,
        _Step.slots || _Step.terms || _Step.review => true,
      };
    }
    final title = _draft.title.trim();
    final description = _draft.description.trim();
    return switch (_step) {
      _Step.basics =>
        title.isNotEmpty &&
            title.length <= OfferLimits.titleMax &&
            _draft.offerKind != null &&
            _draft.categoryId != null,
      _Step.place =>
        _draft.regionId != null &&
            _draft.municipalityId != null &&
            _draft.addressLine.trim().isNotEmpty,
      _Step.capacity =>
        _draft.isExperience
            ? _draft.minimumGuests <= _draft.guestCapacity
            : _draft.propertyTypeId != null,
      _Step.slots => _draft.slotStarts.isNotEmpty,
      _Step.amenities => true,
      _Step.photos =>
        _draft.photos.length >= CreateListingDraft.minPhotos &&
            _draft.photos.length <= OfferLimits.photosMax,
      _Step.description =>
        description.isNotEmpty &&
            description.length <= OfferLimits.descriptionMax &&
            (_draft.isExperience
                ? (_draft.price ?? -1) >= 0
                : (_draft.price ?? 0) > 0),
      _Step.terms =>
        OfferLimits.isValidRefundDays(_draft.refundDaysBefore) &&
            OfferLimits.isValidRefundPercentage(_draft.refundPercentage),
      _Step.review => !_publishing,
    };
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (_publishing) return false;
    if (!_draft.hasMeaningfulContent) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.wizardDiscardDialogTitle),
        content: Text(AppStrings.wizardDiscardDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              AppStrings.wizardDiscardDialogCancel,
              style: TextStyle(color: AppColors.agroForest950),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              AppStrings.wizardDiscardDialogConfirm,
              style: TextStyle(
                color: AppColors.settingsDangerColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleExit() async {
    final shouldExit = await _confirmDiscardIfNeeded();
    if (!shouldExit || !mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _handleBack() async {
    if (_publishing) return;
    if (_currentStep == 0) {
      await _handleExit();
      return;
    }
    setState(() => _currentStep -= 1);
  }

  void _handleNext() {
    if (!_isCurrentStepValid) return;
    if (_currentStep == _steps.length - 1) {
      _handlePublish();
      return;
    }
    setState(() => _currentStep += 1);
  }

  void _handlePublish() {
    if (!_signedIn) {
      context.read<ListingsBloc>().add(ListingCreated(_draft));
      context.pushReplacement(AppRoutes.offerPublished);
      return;
    }
    context.read<CreateOfferBloc>().add(CreateOfferPublished(_request()));
  }

  /// The map point: the settlement's centre, else the municipality's.
  CreateOfferRequest _request() {
    final offer = context.read<CreateOfferBloc>().state;
    final place =
        offer.settlements
            .where((s) => s.id == _draft.settlementId && s.hasCentre)
            .firstOrNull ??
        offer.municipalities
            .where((m) => m.id == _draft.municipalityId && m.hasCentre)
            .firstOrNull;
    return CreateOfferRequest(
      kind: _draft.offerKind ?? OfferKind.accommodation,
      minimumGuests: _draft.minimumGuests,
      durationMinutes: _draft.durationMinutes,
      advanceNoticeHours: _draft.advanceNoticeHours,
      pricing: _draft.pricing,
      slotStarts: List.of(_draft.slotStarts),
      title: _draft.title,
      description: _draft.description,
      categoryId: _draft.categoryId!,
      regionId: _draft.regionId!,
      municipalityId: _draft.municipalityId!,
      settlementId: _draft.settlementId,
      addressLine: _draft.addressLine,
      latitude: place?.latitude ?? _defaultLatitude,
      longitude: place?.longitude ?? _defaultLongitude,
      propertyTypeId: _draft.propertyTypeId,
      guestCapacity: _draft.guestCapacity,
      bedroomCount: _draft.roomCount,
      nightlyPrice: _draft.price ?? 0,
      amenityIds: _draft.amenityIds.toList(),
      photos: [
        for (final photo in _draft.photos)
          OfferPhoto(path: photo.path, name: photo.name),
      ],
      refundDaysBefore: int.parse(_draft.refundDaysBefore.trim()),
      refundPercentage: double.parse(
        _draft.refundPercentage.trim().replaceAll(',', '.'),
      ),
    );
  }

  // The website's default point (the middle of North Macedonia).
  static const _defaultLatitude = 41.6;
  static const _defaultLongitude = 21.7;

  void _onPublishChanged(BuildContext context, CreateOfferState state) {
    final publish = state.publish;
    if (publish.status == PublishStatus.done) {
      final userId = context.read<AuthBloc>().state.user?.id;
      if (userId != null) {
        context.read<ProviderListingsBloc>().add(
          ProviderListingsRequested(userId),
        );
      }
      context.pushReplacement(AppRoutes.offerPublished);
    } else if (publish.status == PublishStatus.failed) {
      final message = publish.error?.message ?? AppStrings.wizardPublishFailed;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              publish.savedAsDraft
                  ? '$message ${AppStrings.wizardPublishSavedAsDraft}'
                  : message,
            ),
          ),
        );
    }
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

  Future<void> _pickPhotos() async {
    final source = await _showImageSourceSheet();
    if (source == null) return;
    final List<XFile> picked;
    if (source == ImageSource.gallery) {
      picked = await ImagePicker().pickMultiImage(imageQuality: 85);
    } else {
      final photo = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      picked = [?photo];
    }
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _draft.photos.addAll(picked);
      // The backend takes a cover and ten more.
      if (_signedIn && _draft.photos.length > OfferLimits.photosMax) {
        _draft.photos.removeRange(OfferLimits.photosMax, _draft.photos.length);
      }
    });
  }

  void _removePhoto(int index) => setState(() => _draft.photos.removeAt(index));

  void _selectCategory(ListingCategory category) =>
      setState(() => _draft.category = category);

  void _toggleAmenity(ListingAmenity amenity) {
    setState(() {
      if (!_draft.amenities.remove(amenity)) {
        _draft.amenities.add(amenity);
      }
    });
  }

  void _selectKind(OfferKind kind) {
    if (kind == _draft.offerKind) return;
    setState(() {
      _draft.offerKind = kind;
      _draft.categoryId = null;
      _draft.categoryName = '';
      if (kind == OfferKind.experience && _draft.guestCapacity < 2) {
        _draft.guestCapacity = 10;
      }
    });
  }

  List<Widget> _categoryPicker() {
    final groups = _categoryGroups;
    if (groups.isEmpty) {
      return [
        _lookupPlaceholder(
          context.read<CategoriesBloc>().state.status ==
              CategoriesStatus.failed,
        ),
      ];
    }
    return [
      _sectionLabel(AppStrings.wizardCategoryLabel),
      for (final (name, categories) in groups) ...[
        if (name.isNotEmpty) _subtitle(name),
        Wrap(
          spacing: AppDimensions.wizardChipGap,
          runSpacing: AppDimensions.wizardChipGap,
          children: [
            for (final category in categories)
              _CategoryChip(
                label: category.name,
                isSelected: category.id == _draft.categoryId,
                onTap: () => setState(() {
                  _draft.categoryId = category.id;
                  _draft.categoryName = category.name;
                }),
              ),
          ],
        ),
      ],
    ];
  }

  static String _durationLabel(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return [
      if (hours > 0) '$hours ${AppStrings.wizardHoursShort}',
      if (rest > 0) '$rest ${AppStrings.wizardMinutesShort}',
    ].join(' ');
  }

  /// Signed in, an experience's capacity, length, notice and price model
  /// (instead of property type and rooms).
  Widget _buildExperienceStep() {
    return _stepColumn([
      _heading(AppStrings.wizardExperienceHeading),
      _subtitle(AppStrings.wizardExperienceSubtitle),
      _CapacityStepperRow(
        label: AppStrings.wizardExperienceCapacityLabel,
        value: _draft.guestCapacity,
        onDecrement: () => _adjustGuests(-1),
        onIncrement: () => _adjustGuests(1),
      ),
      const _StepperDivider(),
      _CapacityStepperRow(
        label: AppStrings.wizardMinimumGuestsLabel,
        value: _draft.minimumGuests,
        onDecrement: () => setState(() => _draft.minimumGuests -= 1),
        onIncrement: _draft.minimumGuests < _draft.guestCapacity
            ? () => setState(() => _draft.minimumGuests += 1)
            : null,
      ),
      const _StepperDivider(),
      _CapacityStepperRow(
        label: AppStrings.wizardDurationLabel,
        value: _draft.durationMinutes,
        display: _durationLabel(_draft.durationMinutes),
        min: OfferLimits.durationStep,
        onDecrement: () =>
            setState(() => _draft.durationMinutes -= OfferLimits.durationStep),
        onIncrement: () =>
            setState(() => _draft.durationMinutes += OfferLimits.durationStep),
      ),
      const _StepperDivider(),
      _CapacityStepperRow(
        label: AppStrings.wizardNoticeLabel,
        value: _draft.advanceNoticeHours,
        display: '${_draft.advanceNoticeHours} ${AppStrings.wizardHoursShort}',
        min: 0,
        onDecrement: () => setState(() => _draft.advanceNoticeHours -= 1),
        onIncrement: () => setState(() => _draft.advanceNoticeHours += 1),
      ),
      if (_draft.minimumGuests > _draft.guestCapacity)
        FormErrorText(AppStrings.wizardMinimumGuestsTooHigh),
    ]);
  }

  Future<void> _addSlot() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 730)),
      builder: dateRangePickerTheme,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: dateRangePickerTheme,
    );
    if (time == null || !mounted) return;
    final start = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!start.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.wizardSlotInPast)));
      return;
    }
    if (_draft.slotStarts.contains(start)) return;
    setState(() {
      _draft.slotStarts
        ..add(start)
        ..sort();
    });
  }

  /// Signed in, an experience's time slots: when it takes place.
  Widget _buildSlotsStep() {
    final duration = Duration(minutes: _draft.durationMinutes);
    return _stepColumn([
      _heading(AppStrings.wizardSlotsHeading),
      _subtitle(
        AppStrings.wizardSlotsSubtitle.replaceAll(
          '%duration%',
          _durationLabel(_draft.durationMinutes),
        ),
      ),
      for (final start in _draft.slotStarts)
        Row(
          children: [
            const Icon(Icons.event, color: AppColors.agroForest950),
            const SizedBox(width: AppDimensions.wizardAmenityRowGap),
            Expanded(
              child: Text(
                '${formatDateShort(start)} · '
                '${formatTimeRange(start, start.add(duration))}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimensions.wizardAmenityLabelFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
            ),
            IconButton(
              tooltip: AppStrings.wizardRemoveSlot,
              icon: const Icon(Icons.close, color: AppColors.agroInk500),
              onPressed: () => setState(() => _draft.slotStarts.remove(start)),
            ),
          ],
        ),
      if (_draft.slotStarts.length < OfferLimits.slotsMax)
        SecondaryButton(label: AppStrings.wizardAddSlot, onPressed: _addSlot),
    ]);
  }

  void _toggleAmenityId(String id) {
    setState(() {
      if (!_draft.amenityIds.remove(id)) {
        _draft.amenityIds.add(id);
      }
    });
  }

  void _selectRegion(String id) {
    if (id == _draft.regionId) return;
    setState(() {
      _draft.regionId = id;
      _draft.municipalityId = null;
      _draft.settlementId = null;
    });
    context.read<CreateOfferBloc>().add(CreateOfferRegionSelected(id));
  }

  void _selectMunicipality(String id) {
    if (id == _draft.municipalityId) return;
    setState(() {
      _draft.municipalityId = id;
      _draft.settlementId = null;
    });
    context.read<CreateOfferBloc>().add(CreateOfferMunicipalitySelected(id));
  }

  void _adjustGuests(int delta) => setState(() {
    _draft.guestCapacity = (_draft.guestCapacity + delta).clamp(1, 999);
  });

  void _adjustRooms(int delta) => setState(() {
    _draft.roomCount = (_draft.roomCount + delta).clamp(1, 999);
  });

  void _adjustBeds(int delta) => setState(() {
    _draft.bedCount = (_draft.bedCount + delta).clamp(1, 999);
  });

  Future<void> _handlePopAttempt() async {
    final shouldExit = await _confirmDiscardIfNeeded();
    if (shouldExit && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final offer = context.watch<CreateOfferBloc>().state;
    context.watch<CategoriesBloc>();
    context.watch<AmenitiesBloc>();
    context.watch<RegionsBloc>();
    final sending = _signedIn && offer.publish.status == PublishStatus.sending;
    return BlocListener<CreateOfferBloc, CreateOfferState>(
      listenWhen: (before, now) =>
          _signedIn &&
          before.publish.status != now.publish.status &&
          now.publish.status != PublishStatus.sending,
      listener: _onPublishChanged,
      child: PopScope(
        canPop: !_draft.hasMeaningfulContent && !sending,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _handlePopAttempt();
        },
        child: Scaffold(
          backgroundColor: AppColors.beigeBackground,
          body: Column(
            children: [
              ScreenHeader(
                title: AppStrings.wizardHeaderTitle,
                titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
                bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
                contentGap: AppDimensions.dsCompactHeaderGap,
                onBackPressed: _handleExit,
              ),
              _WizardTopBar(
                currentStep: _currentStep,
                totalSteps: _steps.length,
                onClose: _handleExit,
              ),
              _WizardProgressBar(
                currentStep: _currentStep,
                totalSteps: _steps.length,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      left: AppDimensions.dsBodyHorizontalPadding,
                      right: AppDimensions.dsBodyHorizontalPadding,
                      top: AppDimensions.wizardContentTopPadding,
                      bottom: AppDimensions.wizardContentBottomPadding,
                    ),
                    child: _buildStepContent(offer),
                  ),
                ),
              ),
              _WizardFooter(
                isLastStep: _currentStep == _steps.length - 1,
                nextEnabled: _isCurrentStepValid,
                lastLabel: sending
                    ? _stageLabel(offer.publish.stage)
                    : (_signedIn && offer.publish.savedAsDraft
                          ? AppStrings.wizardPublishRetry
                          : AppStrings.wizardPublishButton),
                onBack: _handleBack,
                onNext: _handleNext,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _stageLabel(PublishStage? stage) => switch (stage) {
    PublishStage.photos => AppStrings.wizardPublishingPhotos,
    PublishStage.slots => AppStrings.wizardPublishingSlots,
    PublishStage.submit => AppStrings.wizardPublishingSubmit,
    _ => AppStrings.wizardPublishingSaving,
  };

  Widget _buildStepContent(CreateOfferState offer) {
    switch (_step) {
      case _Step.basics:
        return _buildStep1();
      case _Step.place:
        return _signedIn ? _buildPlaceStep(offer) : _buildStep2();
      case _Step.capacity:
        return _signedIn && _draft.isExperience
            ? _buildExperienceStep()
            : _buildStep3(offer);
      case _Step.slots:
        return _buildSlotsStep();
      case _Step.amenities:
        return _buildStep4();
      case _Step.photos:
        return _buildStep5();
      case _Step.description:
        return _buildStep6();
      case _Step.terms:
        return _buildTermsStep();
      case _Step.review:
        return _buildReview();
    }
  }

  /// Signed in, the categories to pick from, grouped: an accommodation's
  /// are those under "Сместување"; an experience's are the other top-level
  /// groups with their subcategories (or the group itself when it has
  /// none).
  List<(String, List<HomeCategory>)> get _categoryGroups {
    final all = context.read<CategoriesBloc>().state.categories;
    List<HomeCategory> childrenOf(HomeCategory parent) => [
      for (final c in all)
        if (c.parentCategoryId == parent.id) c,
    ];
    final roots = [
      for (final c in all)
        if (c.isTopLevel) c,
    ];
    final stay = roots.where((c) => c.code == _stayCategoryCode).firstOrNull;
    if (!_draft.isExperience) {
      if (stay == null) return const [];
      final children = childrenOf(stay);
      return [
        ('', children.isEmpty ? [stay] : children),
      ];
    }
    return [
      for (final root in roots)
        if (root.id != stay?.id)
          (root.name, childrenOf(root).isEmpty ? [root] : childrenOf(root)),
    ];
  }

  static const _stayCategoryCode = 'rural-stay';

  Widget _buildStep1() {
    final title = _draft.title.trim();
    return _stepColumn([
      _heading(AppStrings.wizardStep1Heading),
      _subtitle(AppStrings.wizardStep1Subtitle),
      _sectionLabel(
        _signedIn ? AppStrings.wizardKindLabel : AppStrings.wizardCategoryLabel,
      ),
      if (_signedIn) ...[
        Wrap(
          spacing: AppDimensions.wizardChipGap,
          runSpacing: AppDimensions.wizardChipGap,
          children: [
            for (final kind in OfferKind.values)
              _CategoryChip(
                label: kind == OfferKind.accommodation
                    ? AppStrings.wizardKindAccommodation
                    : AppStrings.wizardKindExperience,
                isSelected: _draft.offerKind == kind,
                onTap: () => _selectKind(kind),
              ),
          ],
        ),
        if (_draft.offerKind != null) ..._categoryPicker(),
      ] else
        Wrap(
          spacing: AppDimensions.wizardChipGap,
          runSpacing: AppDimensions.wizardChipGap,
          children: [
            for (final category in createOfferCategories)
              _CategoryChip(
                label: category.shortLabel,
                isSelected: category == _draft.category,
                onTap: () => _selectCategory(category),
              ),
          ],
        ),
      LabeledTextField(
        label: AppStrings.wizardTitleLabel,
        hintText: AppStrings.wizardTitlePlaceholder,
        controller: _titleController,
      ),
      if (_signedIn && title.length > OfferLimits.titleMax)
        FormErrorText(AppStrings.wizardTitleTooLong),
    ]);
  }

  Widget _buildStep2() {
    return _stepColumn([
      _heading(AppStrings.wizardStep2Heading),
      _subtitle(AppStrings.wizardStep2Subtitle),
      LabeledTextField(
        label: AppStrings.wizardLocationLabel,
        hintText: AppStrings.wizardLocationPlaceholder,
        controller: _locationController,
      ),
      Container(
        width: double.infinity,
        height: AppDimensions.wizardMapHeight,
        decoration: BoxDecoration(
          color: AppColors.agroGreen100,
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        alignment: Alignment.center,
        // A static placeholder, as in Figma; signed in, the map point is
        // the settlement's (or municipality's) centre.
        child: const Text(
          AppStrings.wizardMapPinGlyph,
          style: TextStyle(fontSize: AppDimensions.wizardMapPinFontSize),
        ),
      ),
    ]);
  }

  /// Signed in: region → municipality → settlement (optional), and the
  /// street address.
  Widget _buildPlaceStep(CreateOfferState offer) {
    final regions = context.read<RegionsBloc>().state.regions;
    return _stepColumn([
      _heading(AppStrings.wizardStep2Heading),
      _subtitle(AppStrings.wizardStep2Subtitle),
      _PickerField(
        label: AppStrings.wizardRegionLabel,
        hint: AppStrings.wizardChooseHint,
        value: _draft.regionId,
        options: {for (final r in regions) r.id: r.name},
        onChanged: _selectRegion,
      ),
      _PickerField(
        label: AppStrings.wizardMunicipalityLabel,
        hint: offer.municipalitiesStatus == LookupStatus.loading
            ? AppStrings.wizardLoadingHint
            : AppStrings.wizardChooseHint,
        value: _draft.municipalityId,
        options: {for (final m in offer.municipalities) m.id: m.name},
        onChanged: _selectMunicipality,
      ),
      _PickerField(
        label: AppStrings.wizardSettlementLabel,
        hint: offer.settlementsStatus == LookupStatus.loading
            ? AppStrings.wizardLoadingHint
            : AppStrings.wizardSettlementHint,
        value: _draft.settlementId,
        options: {for (final s in offer.settlements) s.id: s.name},
        onChanged: (id) => setState(() => _draft.settlementId = id),
      ),
      LabeledTextField(
        label: AppStrings.wizardAddressLabel,
        hintText: AppStrings.wizardAddressPlaceholder,
        controller: _addressController,
      ),
      _subtitle(AppStrings.wizardMapNote),
    ]);
  }

  Widget _buildStep3(CreateOfferState offer) {
    return _stepColumn([
      _heading(AppStrings.wizardStep3Heading),
      _subtitle(AppStrings.wizardStep3Subtitle),
      if (_signedIn) ...[
        _sectionLabel(AppStrings.wizardPropertyTypeLabel),
        offer.propertyTypes.isEmpty
            ? _lookupPlaceholder(
                offer.propertyTypesStatus == LookupStatus.failed,
              )
            : Wrap(
                spacing: AppDimensions.wizardChipGap,
                runSpacing: AppDimensions.wizardChipGap,
                children: [
                  for (final type in offer.propertyTypes)
                    _CategoryChip(
                      label: type.name,
                      isSelected: type.id == _draft.propertyTypeId,
                      onTap: () =>
                          setState(() => _draft.propertyTypeId = type.id),
                    ),
                ],
              ),
      ],
      _CapacityStepperRow(
        label: AppStrings.wizardGuestsLabel,
        value: _draft.guestCapacity,
        onDecrement: () => _adjustGuests(-1),
        onIncrement: () => _adjustGuests(1),
      ),
      const _StepperDivider(),
      _CapacityStepperRow(
        label: AppStrings.wizardRoomsLabel,
        value: _draft.roomCount,
        onDecrement: () => _adjustRooms(-1),
        onIncrement: () => _adjustRooms(1),
      ),
      // The backend has no bed types to send the beds with yet.
      if (!_signedIn) ...[
        const _StepperDivider(),
        _CapacityStepperRow(
          label: AppStrings.wizardBedsLabel,
          value: _draft.bedCount,
          onDecrement: () => _adjustBeds(-1),
          onIncrement: () => _adjustBeds(1),
        ),
      ],
    ]);
  }

  Widget _buildStep4() {
    if (_signedIn) {
      final amenities = context.read<AmenitiesBloc>().state;
      return _stepColumn([
        _heading(AppStrings.wizardStep4Heading),
        _subtitle(AppStrings.wizardStep4Subtitle),
        if (amenities.amenities.isEmpty)
          _lookupPlaceholder(amenities.status == AmenitiesStatus.failed)
        else
          Column(
            children: [
              for (final amenity in amenities.amenities)
                _AmenityRow(
                  emoji: amenity.emoji,
                  label: amenity.name,
                  isSelected: _draft.amenityIds.contains(amenity.id),
                  onChanged: (_) => _toggleAmenityId(amenity.id),
                ),
            ],
          ),
      ]);
    }
    return _stepColumn([
      _heading(AppStrings.wizardStep4Heading),
      _subtitle(AppStrings.wizardStep4Subtitle),
      Column(
        children: [
          for (final amenity in ListingAmenity.values)
            _AmenityRow(
              emoji: amenity.emoji,
              label: amenity.label,
              isSelected: _draft.amenities.contains(amenity),
              onChanged: (_) => _toggleAmenity(amenity),
            ),
        ],
      ),
    ]);
  }

  Widget _buildStep5() {
    return _stepColumn([
      _heading(AppStrings.wizardStep5Heading),
      _subtitle(AppStrings.wizardStep5Subtitle),
      PhotoGrid(
        photos: _draft.photos,
        onAdd: _pickPhotos,
        onRemove: _removePhoto,
        tileSize: AppDimensions.wizardPhotoTileSize,
        gap: AppDimensions.wizardPhotoGridGap,
      ),
      if (_signedIn) _subtitle(AppStrings.wizardPhotosLimitNote),
    ]);
  }

  Widget _buildStep6() {
    final description = _draft.description.trim();
    return _stepColumn([
      _heading(AppStrings.wizardStep6Heading),
      _subtitle(AppStrings.wizardStep6Subtitle),
      _DescriptionField(controller: _descriptionController),
      if (_signedIn && description.length > OfferLimits.descriptionMax)
        FormErrorText(AppStrings.wizardDescriptionTooLong),
      if (_signedIn && _draft.isExperience) ...[
        _sectionLabel(AppStrings.wizardPricingLabel),
        Wrap(
          spacing: AppDimensions.wizardChipGap,
          runSpacing: AppDimensions.wizardChipGap,
          children: [
            for (final pricing in ExperiencePricing.values)
              _CategoryChip(
                label: _pricingLabel(pricing),
                isSelected: _draft.pricing == pricing,
                onTap: () => setState(() => _draft.pricing = pricing),
              ),
          ],
        ),
      ],
      LabeledTextField(
        label: _signedIn && _draft.isExperience
            ? AppStrings.wizardExperiencePriceLabel
            : AppStrings.wizardPriceLabel,
        hintText: AppStrings.wizardPricePlaceholder,
        controller: _priceController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    ]);
  }

  static String _pricingLabel(ExperiencePricing pricing) => switch (pricing) {
    ExperiencePricing.perPerson => AppStrings.wizardPricingPerPerson,
    ExperiencePricing.perSlot => AppStrings.wizardPricingPerSlot,
  };

  Widget _buildTermsStep() {
    final days = _draft.refundDaysBefore.trim();
    final percent = _draft.refundPercentage.trim();
    final valid =
        OfferLimits.isValidRefundDays(days) &&
        OfferLimits.isValidRefundPercentage(percent);
    return _stepColumn([
      _heading(AppStrings.wizardTermsHeading),
      _subtitle(AppStrings.wizardTermsSubtitle),
      LabeledTextField(
        label: AppStrings.wizardRefundDaysLabel,
        hintText: AppStrings.wizardRefundDaysPlaceholder,
        controller: _refundDaysController,
        keyboardType: TextInputType.number,
      ),
      if (days.isNotEmpty && !OfferLimits.isValidRefundDays(days))
        FormErrorText(AppStrings.wizardRefundDaysInvalid),
      LabeledTextField(
        label: AppStrings.wizardRefundPercentLabel,
        hintText: AppStrings.wizardRefundPercentPlaceholder,
        controller: _refundPercentController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      if (percent.isNotEmpty && !OfferLimits.isValidRefundPercentage(percent))
        FormErrorText(AppStrings.wizardRefundPercentInvalid),
      if (valid) _subtitle(_termsSentence()),
    ]);
  }

  String _termsSentence() => AppStrings.wizardTermsSentence
      .replaceAll('%percent%', _draft.refundPercentage.trim())
      .replaceAll('%days%', _draft.refundDaysBefore.trim());

  Widget _lookupPlaceholder(bool failed) => failed
      ? _subtitle(AppStrings.wizardLookupFailed)
      : const Padding(
          padding: EdgeInsets.all(AppDimensions.wizardContentGap),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.agroGreen700),
          ),
        );

  String _placeSummary() {
    if (!_signedIn) return _draft.location;
    final offer = context.read<CreateOfferBloc>().state;
    final settlement = offer.settlements
        .where((s) => s.id == _draft.settlementId)
        .firstOrNull;
    final municipality = offer.municipalities
        .where((m) => m.id == _draft.municipalityId)
        .firstOrNull;
    return [
      _draft.addressLine.trim(),
      ?settlement?.name,
      ?municipality?.name,
    ].where((part) => part.isNotEmpty).join(', ');
  }

  Widget _buildReview() {
    final rows = <Widget>[
      _ReviewRow(label: AppStrings.wizardReviewTitleRow, value: _draft.title),
      _ReviewRow(
        label: AppStrings.wizardReviewCategoryRow,
        value: _signedIn ? _draft.categoryName : _draft.category.shortLabel,
      ),
      _ReviewRow(
        label: AppStrings.wizardReviewLocationRow,
        value: _placeSummary(),
      ),
      _ReviewRow(
        label: AppStrings.wizardReviewCapacityRow,
        value: _capacitySummary(),
      ),
      _ReviewRow(
        label: AppStrings.wizardReviewAmenitiesRow,
        value: _countSummary(
          _signedIn ? _draft.amenityIds.length : _draft.amenities.length,
          AppStrings.wizardAmenitySingular,
          AppStrings.wizardAmenitiesPlural,
        ),
      ),
      _ReviewRow(
        label: AppStrings.wizardReviewPhotosRow,
        value: _countSummary(
          _draft.photos.length,
          AppStrings.wizardPhotoSingular,
          AppStrings.wizardPhotosPlural,
        ),
      ),
      if (_signedIn ||
          categoryRequiresPrice(_draft.category) ||
          _draft.price != null)
        _ReviewRow(
          label: AppStrings.wizardReviewPriceRow,
          value: _draft.price != null
              ? '${formatPrice(_draft.price!)} ${_priceSuffix()}'
              : '',
        ),
      if (_signedIn && _draft.isExperience)
        _ReviewRow(
          label: AppStrings.wizardReviewSlotsRow,
          value: '${_draft.slotStarts.length}',
        ),
      if (_signedIn)
        _ReviewRow(
          label: AppStrings.wizardReviewTermsRow,
          value: _termsSentence(),
        ),
    ];

    return _stepColumn([
      _heading(AppStrings.wizardReviewHeading),
      _subtitle(
        _signedIn
            ? AppStrings.wizardReviewSubmitSubtitle
            : AppStrings.wizardReviewSubtitle,
      ),
      _buildReviewImage(),
      ...rows,
    ]);
  }

  Widget _buildReviewImage() {
    if (_draft.photos.isEmpty) {
      return Container(
        width: double.infinity,
        height: AppDimensions.wizardReviewImageHeight,
        decoration: BoxDecoration(
          color: AppColors.agroGreen100,
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
      child: XFileImage(
        path: _draft.photos.first.path,
        width: double.infinity,
        height: AppDimensions.wizardReviewImageHeight,
        fit: BoxFit.cover,
      ),
    );
  }

  String _priceSuffix() {
    if (!(_signedIn && _draft.isExperience)) {
      return AppStrings.wizardPricePerNightSuffix;
    }
    return _draft.pricing == ExperiencePricing.perPerson
        ? AppStrings.wizardPricePerPersonSuffix
        : AppStrings.wizardPricePerSlotSuffix;
  }

  String _capacitySummary() {
    final guests = _countSummary(
      _draft.guestCapacity,
      AppStrings.reservationGuestSingular,
      AppStrings.reservationGuestsPlural,
    );
    final rooms = _countSummary(
      _draft.roomCount,
      AppStrings.wizardRoomSingular,
      AppStrings.wizardRoomsPlural,
    );
    if (_signedIn && _draft.isExperience) {
      return '${_draft.minimumGuests}–${_draft.guestCapacity} · '
          '${_durationLabel(_draft.durationMinutes)}';
    }
    if (_signedIn) return '$guests · $rooms';
    final beds = _countSummary(
      _draft.bedCount,
      AppStrings.wizardBedSingular,
      AppStrings.wizardBedsPlural,
    );
    return '$guests · $rooms · $beds';
  }
}

String _countSummary(int count, String singular, String plural) {
  return '$count ${count == 1 ? singular : plural}';
}

Widget _stepColumn(List<Widget> children) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        children[i],
        if (i != children.length - 1)
          const SizedBox(height: AppDimensions.wizardContentGap),
      ],
    ],
  );
}

Widget _heading(String text) => Text(
  text,
  style: const TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: AppDimensions.wizardHeadingFontSize,
    color: AppColors.agroForest950,
  ),
);

Widget _subtitle(String text) => Text(
  text,
  style: const TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: AppDimensions.wizardSubtitleFontSize,
    color: AppColors.profileSecondaryText,
  ),
);

Widget _sectionLabel(String text) => Text(
  text,
  style: const TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: AppDimensions.profileSectionHeadingFontSize,
    color: AppColors.agroForest950,
  ),
);

class _WizardTopBar extends StatelessWidget {
  const _WizardTopBar({
    required this.currentStep,
    required this.totalSteps,
    required this.onClose,
  });

  final int currentStep;
  final int totalSteps;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.wizardTopBarTopPadding,
        bottom: AppDimensions.wizardTopBarBottomPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${AppStrings.wizardStepLabel} ${currentStep + 1} '
            '${AppStrings.wizardStepOfLabel} $totalSteps',
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsSubheadingFontSize,
              color: AppColors.profileSecondaryText,
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: const Text(
              AppStrings.wizardCloseGlyph,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.wizardCloseFontSize,
                color: AppColors.agroInk500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WizardProgressBar extends StatelessWidget {
  const _WizardProgressBar({
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        bottom: AppDimensions.wizardProgressBottomPadding,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.pillBorderRadius),
        child: Container(
          height: AppDimensions.wizardProgressTrackHeight,
          color: AppColors.agroCream100,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: (currentStep + 1) / totalSteps,
            child: Container(color: AppColors.agroForest950),
          ),
        ),
      ),
    );
  }
}

class _WizardFooter extends StatelessWidget {
  const _WizardFooter({
    required this.isLastStep,
    required this.nextEnabled,
    required this.lastLabel,
    required this.onBack,
    required this.onNext,
  });

  final bool isLastStep;
  final bool nextEnabled;

  /// The last step's button ("Објави", or what it's doing).
  final String lastLabel;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
        right: AppDimensions.dsBodyHorizontalPadding,
        top: AppDimensions.wizardFooterTopPadding,
        bottom: AppDimensions.wizardFooterBottomPadding,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.agroBorder300)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onBack,
            child: Text(
              AppStrings.wizardBackButton,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.wizardFooterBackFontSize,
                color: AppColors.agroForest950,
              ),
            ),
          ),
          _WizardPrimaryButton(
            label: isLastStep ? lastLabel : AppStrings.wizardNextButton,
            enabled: nextEnabled,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

/// Intrinsic-width primary button — unlike every other `PrimaryButton` in
/// the app (always `width: double.infinity`), Figma's footer button here
/// is sized to its content, so it needs its own small widget rather than
/// forcing the shared one into a shape it doesn't support.
class _WizardPrimaryButton extends StatelessWidget {
  const _WizardPrimaryButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.dsButtonHorizontalPadding,
          vertical: AppDimensions.dsButtonVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: enabled ? AppColors.actionPrimary : AppColors.agroBorder300,
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: AppDimensions.dsButtonFontSize,
            color: enabled ? AppColors.white : AppColors.agroInk500,
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.wizardChipHorizontalPadding,
          vertical: AppDimensions.wizardChipVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.agroForest950 : AppColors.white,
          border: isSelected
              ? null
              : Border.all(color: AppColors.agroBorder300),
          borderRadius: BorderRadius.circular(AppDimensions.pillBorderRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            fontSize: AppDimensions.wizardChipFontSize,
            color: isSelected ? AppColors.white : AppColors.agroInk500,
          ),
        ),
      ),
    );
  }
}

class _StepperDivider extends StatelessWidget {
  const _StepperDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: AppColors.agroBorder300);
  }
}

class _CapacityStepperRow extends StatelessWidget {
  const _CapacityStepperRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    this.min = 1,
    this.display,
  });

  final String label;
  final int value;
  final VoidCallback onDecrement;

  /// Null disables "+".
  final VoidCallback? onIncrement;

  /// The lowest value ("–" is disabled there).
  final int min;

  /// Shown instead of [value] (e.g. "2 ч 30 мин").
  final String? display;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.wizardStepperRowVerticalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.wizardStepperLabelFontSize,
              color: AppColors.agroForest950,
            ),
          ),
          Row(
            children: [
              _StepperButton(
                glyph: '–',
                onTap: value > min ? onDecrement : null,
              ),
              SizedBox(width: AppDimensions.wizardStepperGap),
              Text(
                display ?? '$value',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimensions.wizardStepperValueFontSize,
                  color: AppColors.agroForest950,
                ),
              ),
              SizedBox(width: AppDimensions.wizardStepperGap),
              _StepperButton(glyph: '+', onTap: onIncrement),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.glyph, required this.onTap});

  final String glyph;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: AppDimensions.wizardStepperButtonSize,
          height: AppDimensions.wizardStepperButtonSize,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.agroBorder300),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            glyph,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.wizardStepperButtonFontSize,
              color: AppColors.agroForest950,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmenityRow extends StatelessWidget {
  const _AmenityRow({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onChanged,
  });

  final String emoji;
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.wizardAmenityRowVerticalPadding,
      ),
      child: Row(
        children: [
          Text(
            emoji,
            style: const TextStyle(
              fontSize: AppDimensions.wizardAmenityEmojiFontSize,
            ),
          ),
          const SizedBox(width: AppDimensions.wizardAmenityRowGap),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.wizardAmenityLabelFontSize,
                color: AppColors.agroForest950,
              ),
            ),
          ),
          AppCheckbox(value: isSelected, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.wizardDescriptionLabel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroForest950,
          ),
        ),
        const SizedBox(height: AppDimensions.dsFieldGap),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.dsInputHorizontalPadding,
            vertical: AppDimensions.dsInputVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.agroBorder300),
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
          ),
          child: TextField(
            controller: controller,
            minLines: 4,
            maxLines: null,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsInputFontSize,
              color: AppColors.agroForest950,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.wizardDescriptionPlaceholder,
              hintStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dsInputFontSize,
                color: AppColors.profileSecondaryText,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.wizardReviewRowVerticalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.wizardReviewLabelFontSize,
              color: AppColors.profileSecondaryText,
            ),
          ),
          const SizedBox(width: AppDimensions.wizardContentGap),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.wizardReviewLabelFontSize,
                color: AppColors.agroForest950,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled dropdown ("Регион", "Општина"…). Disabled while it has no
/// options.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String? value;

  /// Id → name.
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroForest950,
          ),
        ),
        const SizedBox(height: AppDimensions.dsFieldGap),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.dsInputHorizontalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.agroBorder300),
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.containsKey(value) ? value : null,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(
                  fontSize: AppDimensions.dsInputFontSize,
                  color: AppColors.profileSecondaryText,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.agroInk500,
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dsInputFontSize,
                color: AppColors.agroForest950,
              ),
              items: [
                for (final entry in options.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: options.isEmpty
                  ? null
                  : (selected) {
                      if (selected != null) onChanged(selected);
                    },
            ),
          ),
        ),
      ],
    );
  }
}
