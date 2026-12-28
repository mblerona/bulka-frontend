import 'package:flutter/material.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:bulka_frontend/models/reservation.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/favorites/favorites_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/models/registration_profile.dart';
import 'package:agroekoturizam/models/user_role.dart';
import 'package:agroekoturizam/widgets/labeled_text_field.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.profile});

  /// Null shows the signed-in user (or the sample guest when nobody is
  /// signed in, e.g. in tests).
  final RegistrationProfile? profile;

  static const RegistrationProfile _sampleProfile = RegistrationProfile(
    fullName: 'Јована Јованова',
    email: 'jovana@example.com',
    phone: '070 123 456',
    city: 'Охрид, Северна Македонија',
  );

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;

  late String _savedName;
  late String _savedEmail;
  late String _savedPhone;
  late String _savedCity;

  late final RegistrationProfile _profile;

  bool _hasChanges = false;

  /// The reservations My Reservations lists for the signed-in Tourist:
  /// upcoming (pending or confirmed) and past (completed), not cancelled
  /// or rejected ones. 0 when nobody is signed in.
  int _reservationsCount(BuildContext context) {
    final userId = context.select((AuthBloc bloc) => bloc.state.user?.id);
    return context.select(
      (ReservationsBloc bloc) => bloc.state
          .forGuest(userId)
          .where(
            (r) =>
                r.status == ReservationStatus.pending ||
                r.status == ReservationStatus.accepted ||
                r.status == ReservationStatus.completed,
          )
          .length,
    );
  }

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    // For the reservations counter, as My Reservations loads them.
    if (user != null) {
      context.read<ReservationsBloc>().add(MyBookingsRequested(user.id));
    }
    _profile =
        widget.profile ??
        (user != null
            ? RegistrationProfile.fromAuthUser(user)
            : ProfileScreen._sampleProfile);
    _savedName = _profile.fullName;
    _savedEmail = _profile.email;
    _savedPhone = _profile.phone;
    _savedCity = _profile.city;

    _nameController = TextEditingController(text: _savedName)
      ..addListener(_handleFieldChanged);
    _emailController = TextEditingController(text: _savedEmail)
      ..addListener(_handleFieldChanged);
    _phoneController = TextEditingController(text: _savedPhone)
      ..addListener(_handleFieldChanged);
    _cityController = TextEditingController(text: _savedCity)
      ..addListener(_handleFieldChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _handleFieldChanged() {
    final changed =
        _nameController.text != _savedName ||
        _emailController.text != _savedEmail ||
        _phoneController.text != _savedPhone ||
        _cityController.text != _savedCity;
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  /// Signed in: the name and phone go to the backend
  /// ([AuthProfileUpdateRequested]) and count as saved once it accepts them
  /// (see [_onAuthChanged]). The city stays on this screen only: the
  /// backend takes a city from its own list (`settlementId`), which the app
  /// doesn't have yet. Signed out (tests, screen catalog): saved locally.
  void _handleSave() {
    final signedIn = context.read<AuthBloc>().state.user != null;
    final nameOrPhoneChanged =
        _nameController.text != _savedName ||
        _phoneController.text != _savedPhone;
    if (!signedIn || !nameOrPhoneChanged) {
      _markSaved();
      return;
    }
    final parts = _nameController.text.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) {
      _showMessage(AppStrings.profileNameNeedsBoth);
      return;
    }
    context.read<AuthBloc>().add(
      AuthProfileUpdateRequested(
        firstName: parts.first,
        lastName: parts.skip(1).join(' '),
        phone: _phoneController.text,
      ),
    );
  }

  void _markSaved() {
    setState(() {
      _savedName = _nameController.text;
      _savedEmail = _emailController.text;
      _savedPhone = _phoneController.text;
      _savedCity = _cityController.text;
      _hasChanges = false;
    });
  }

  void _onAuthChanged(BuildContext context, AuthState state) {
    if (state.status == AuthOperationStatus.succeeded) {
      _markSaved();
      _showMessage(AppStrings.profileSaved);
    } else if (state.status == AuthOperationStatus.failed) {
      _showMessage(state.error?.message ?? AppStrings.apiErrorUnknown);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _roleLabel => _profile.role == UserRole.buyer
      ? AppStrings.registerRoleGuest
      : AppStrings.registerRoleProvider;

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
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (before, now) =>
          now.operation == AuthOperation.updateProfile &&
          before.status != now.status,
      listener: _onAuthChanged,
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final signedIn = context.select((AuthBloc bloc) => bloc.state.isLoggedIn);
    final saving = context.select(
      (AuthBloc bloc) => bloc.state.isInProgress(AuthOperation.updateProfile),
    );
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ScreenHeader(
            showActions: true,
            title: AppStrings.profileTitle,
            titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsCompactHeaderGap,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppDimensions.dsBodyHorizontalPadding,
                  right: AppDimensions.dsBodyHorizontalPadding,
                  top: AppDimensions.dsBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                            _initials,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize:
                                  AppDimensions.profileAvatarInitialsFontSize,
                              color: AppColors.agroInk500,
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: AppDimensions.profileAvatarRowGap,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _nameController.text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: AppDimensions.profileNameFontSize,
                                  color: AppColors.agroForest950,
                                ),
                              ),
                              const SizedBox(
                                height: AppDimensions.profileNameColGap,
                              ),
                              Text(
                                _emailController.text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: AppDimensions.profileEmailFontSize,
                                  color: AppColors.profileSecondaryText,
                                ),
                              ),
                              const SizedBox(
                                height: AppDimensions.profileNameColGap,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions
                                      .profileRoleBadgeHorizontalPadding,
                                  vertical: AppDimensions
                                      .profileRoleBadgeVerticalPadding,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.profileSoftMint,
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.pillBorderRadius,
                                  ),
                                ),
                                child: Text(
                                  _roleLabel.toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize:
                                        AppDimensions.profileRoleBadgeFontSize,
                                    color: AppColors.agroInk500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    Text(
                      AppStrings.profilePersonalDataHeading,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimensions.profileSectionHeadingFontSize,
                        color: AppColors.agroForest950,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    Column(
                      children: [
                        LabeledTextField(
                          label: AppStrings.registerNameLabel,
                          hintText: AppStrings.registerNamePlaceholder,
                          controller: _nameController,
                        ),
                        const SizedBox(height: AppDimensions.profileFieldsGap),
                        LabeledTextField(
                          label: AppStrings.emailLabel,
                          hintText: AppStrings.emailPlaceholder,
                          keyboardType: TextInputType.emailAddress,
                          controller: _emailController,
                          // The backend changes it only through its own
                          // confirmation flow.
                          readOnly: signedIn,
                          helperText: signedIn
                              ? AppStrings.profileEmailReadOnlyHint
                              : null,
                        ),
                        const SizedBox(height: AppDimensions.profileFieldsGap),
                        LabeledTextField(
                          label: AppStrings.profilePhoneLabel,
                          hintText: AppStrings.registerPhonePlaceholder,
                          keyboardType: TextInputType.phone,
                          controller: _phoneController,
                        ),
                        const SizedBox(height: AppDimensions.profileFieldsGap),
                        LabeledTextField(
                          label: AppStrings.profileCityLabel,
                          hintText: AppStrings.profileCityPlaceholder,
                          controller: _cityController,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    Row(
                      children: [
                        _StatCard(
                          value: '${_reservationsCount(context)}',
                          label: AppStrings.profileReservationsLabel,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    PrimaryButton(
                      label: AppStrings.profileSaveButton,
                      disabledBackgroundColor: AppColors.agroGreen600,
                      disabledForegroundColor: AppColors.white,
                      onPressed: _hasChanges && !saving ? _handleSave : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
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
