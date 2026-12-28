import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/models/registration_profile.dart';
import 'package:agroekoturizam/models/user_role.dart';
import 'package:agroekoturizam/widgets/app_checkbox.dart';
import 'package:agroekoturizam/widgets/form_error_text.dart';
import 'package:agroekoturizam/widgets/labeled_text_field.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/role_toggle.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _selectedRoleIndex = 0;
  bool _agreedToTerms = false;

  final _nameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  /// A function, not the text itself, so a message on screen follows a
  /// language switch.
  String Function()? _errorMessage;

  late final TapGestureRecognizer _termsOfServiceRecognizer =
      TapGestureRecognizer()..onTap = () {};
  late final TapGestureRecognizer _privacyPolicyRecognizer =
      TapGestureRecognizer()..onTap = () {};

  // Extend this with any future field-validation requirements; today
  // accepting the terms is the only gate on submission.
  bool get _canSubmit => _agreedToTerms;

  bool get _isProvider => _selectedRoleIndex == 1;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// International format, like the backend requires: "+" and digits.
  /// Spaces and dashes are allowed (the backend accepts them too).
  static bool _isInternationalPhone(String phone) {
    final digitsOnly = phone.replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^\+\d{8,15}$').hasMatch(digitsOnly);
  }

  /// Same password rules the backend enforces.
  static bool _isStrongPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'\p{Lu}', unicode: true).hasMatch(password) &&
        RegExp(r'\d').hasMatch(password) &&
        RegExp(r'[^\p{L}\p{N}]', unicode: true).hasMatch(password);
  }

  /// Returns the first problem with the form (as a function, so its text
  /// follows a language switch), or null when it's valid.
  String Function()? _validate(RegistrationProfile profile) {
    if (profile.firstName.isEmpty || profile.lastName.isEmpty) {
      return () => AppStrings.registerErrorFullName;
    }
    if (profile.role == UserRole.owner &&
        (profile.businessName ?? '').isEmpty) {
      return () => AppStrings.registerErrorBusinessName;
    }
    if (!_emailPattern.hasMatch(profile.email)) {
      return () => AppStrings.registerErrorEmail;
    }
    if (!_isInternationalPhone(profile.phone)) {
      return () => AppStrings.registerErrorPhone;
    }
    if (!_isStrongPassword(_passwordController.text)) {
      return () => AppStrings.registerErrorPasswordRules;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      return () => AppStrings.registerErrorPasswordMismatch;
    }
    return null;
  }

  void _handleSubmit() {
    final profile = RegistrationProfile(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _isProvider ? UserRole.owner : UserRole.buyer,
      businessName: _isProvider ? _businessNameController.text.trim() : null,
    );
    final error = _validate(profile);
    setState(() => _errorMessage = error);
    if (error != null) return;

    context.push(
      AppRoutes.registerTerms,
      extra: SignUpData(profile: profile, password: _passwordController.text),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _businessNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsOfServiceRecognizer.dispose();
    _privacyPolicyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beigeBackground,
      body: Column(
        children: [
          ScreenHeader(
            title: AppStrings.registerTitle,
            titleFontSize: AppDimensions.dsCompactHeaderTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsCompactHeaderGap,
            selectedLanguageCode: context.watch<LocaleBloc>().state.switchCode,
            onLanguageChanged: (code) {
              // Saved app-wide; AgroEkoTurizamApp rebuilds every screen.
              context.read<LocaleBloc>().add(LanguageChanged(code));
            },
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.dsBodyPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.registerRoleLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppDimensions.registerRoleLabelFontSize,
                        color: AppColors.agroForest950,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    RoleToggle(
                      options: [
                        AppStrings.registerRoleGuest,
                        AppStrings.registerRoleProvider,
                      ],
                      selectedIndex: _selectedRoleIndex,
                      onChanged: (index) {
                        setState(() => _selectedRoleIndex = index);
                      },
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    LabeledTextField(
                      label: AppStrings.registerNameLabel,
                      hintText: AppStrings.registerNamePlaceholder,
                      controller: _nameController,
                    ),
                    if (_isProvider) ...[
                      const SizedBox(height: AppDimensions.dsBodyGap),
                      LabeledTextField(
                        label: AppStrings.registerBusinessNameLabel,
                        hintText: AppStrings.registerBusinessNamePlaceholder,
                        controller: _businessNameController,
                      ),
                    ],
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    LabeledTextField(
                      label: AppStrings.emailLabel,
                      hintText: AppStrings.emailPlaceholder,
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    LabeledTextField(
                      label: AppStrings.registerPhoneLabel,
                      hintText: AppStrings.registerPhonePlaceholder,
                      keyboardType: TextInputType.phone,
                      controller: _phoneController,
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    LabeledTextField(
                      label: AppStrings.passwordLabel,
                      hintText: AppStrings.passwordPlaceholder,
                      obscureText: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    LabeledTextField(
                      label: AppStrings.registerConfirmPasswordLabel,
                      hintText: AppStrings.passwordPlaceholder,
                      obscureText: true,
                      controller: _confirmPasswordController,
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppCheckbox(
                          value: _agreedToTerms,
                          onChanged: (value) {
                            setState(() => _agreedToTerms = value);
                          },
                        ),
                        const SizedBox(width: AppDimensions.dsCheckboxTextGap),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: AppDimensions.registerTermsFontSize,
                                color: AppColors.agroInk500,
                              ),
                              children: [
                                TextSpan(text: AppStrings.registerTermsPrefix),
                                TextSpan(
                                  text: AppStrings.registerTermsOfService,
                                  recognizer: _termsOfServiceRecognizer,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.agroGreen700,
                                  ),
                                ),
                                const TextSpan(
                                  text: AppStrings.registerTermsSeparator,
                                ),
                                TextSpan(
                                  text: AppStrings.registerPrivacyPolicy,
                                  recognizer: _privacyPolicyRecognizer,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.agroGreen700,
                                  ),
                                ),
                                TextSpan(text: AppStrings.registerTermsSuffix),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    if (_errorMessage != null) ...[
                      FormErrorText(_errorMessage!()),
                      const SizedBox(height: AppDimensions.dsBodyGap),
                    ],
                    PrimaryButton(
                      label: AppStrings.registerSubmitButton,
                      onPressed: _canSubmit ? _handleSubmit : null,
                    ),
                    const SizedBox(height: AppDimensions.dsBodyGap),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.registerFooterPrompt,
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: AppDimensions.dsFooterFontSize,
                            color: AppColors.agroInk500,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.maybePop(context),
                          child: Text(
                            AppStrings.backToLoginAction,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: AppDimensions.dsFooterFontSize,
                              color: AppColors.agroGreen700,
                            ),
                          ),
                        ),
                      ],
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
