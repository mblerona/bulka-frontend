import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/notification_preferences/notification_preferences_bloc.dart';
import 'package:agroekoturizam/widgets/language_switch.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationPreferencesBloc>().add(
      const NotificationPreferencesRequested(),
    );
  }

  /// Logging out finishes in AuthBloc (backend + local tokens); the user
  /// doesn't have to wait for it.
  void _handleLogout() {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final emailEnabled = context
        .watch<NotificationPreferencesBloc>()
        .state
        .emailEnabled;
    return BlocListener<
      NotificationPreferencesBloc,
      NotificationPreferencesState
    >(
      listenWhen: (before, now) => now.saveFailed && !before.saveFailed,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppStrings.settingsNotificationsSaveFailed)),
        ),
      child: _buildScreen(context, emailEnabled),
    );
  }

  Widget _buildScreen(BuildContext context, bool? emailEnabled) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ScreenHeader(
            title: AppStrings.settingsTitle,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeading(AppStrings.settingsLanguageHeading),
                    const SizedBox(height: AppDimensions.settingsSectionGap),
                    Container(
                      width: double.infinity,
                      height: AppDimensions.settingsLanguageRowHeight,
                      padding: const EdgeInsets.symmetric(
                        horizontal:
                            AppDimensions.settingsLanguageRowHorizontalPadding,
                        vertical:
                            AppDimensions.settingsLanguageRowVerticalPadding,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.profileStatCardBackground,
                        border: Border.all(
                          color: AppColors.profileStatCardBorder,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.dsRadiusMd,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.settingsLanguageRowLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: AppDimensions
                                  .settingsLanguageRowLabelFontSize,
                              color: AppColors.agroForest950,
                            ),
                          ),
                          LanguageSwitch(
                            selectedLanguageCode: context
                                .watch<LocaleBloc>()
                                .state
                                .switchCode,
                            surface: LanguageSwitchSurface.light,
                            onChanged: (code) {
                              // Saved app-wide; AgroEkoTurizamApp rebuilds every screen.
                              context.read<LocaleBloc>().add(
                                LanguageChanged(code),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _sectionHeading(AppStrings.settingsNotificationsLabel),
                        // Email notifications for every type (the backend
                        // has no switch for in-app ones). Faded and
                        // inactive until the settings load.
                        Opacity(
                          opacity: emailEnabled == null ? 0.4 : 1,
                          child: _SettingsToggle(
                            value: emailEnabled ?? false,
                            onChanged: emailEnabled == null
                                ? null
                                : (value) => context
                                      .read<NotificationPreferencesBloc>()
                                      .add(EmailNotificationsToggled(value)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    _sectionHeading(AppStrings.settingsPrivacyHeading),
                    const SizedBox(height: AppDimensions.settingsSectionGap),
                    Text(
                      AppStrings.settingsPrivacyDescription,
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize:
                            AppDimensions.settingsPrivacyDescriptionFontSize,
                        color: AppColors.profileSecondaryText,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.settingsSectionGap),
                    SecondaryButton(
                      label: AppStrings.settingsDownloadDataButton,
                      // TODO: wire up once data export exists on the backend.
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppDimensions.settingsSectionGap),
                    SecondaryButton(
                      label: AppStrings.settingsDeleteAccountButton,
                      backgroundColor: AppColors.agroCream100,
                      borderColor: AppColors.settingsDangerColor,
                      textColor: AppColors.settingsDangerColor,
                      // TODO: wire up once account deletion exists on the
                      // backend — this should also need a confirmation step.
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppDimensions.profileBodyGap),
                    SecondaryButton(
                      label: AppStrings.settingsLogoutButton,
                      onPressed: _handleLogout,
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

/// DS/Toggle — a small on/off pill switch. Built from scratch rather than
/// Flutter's Material [Switch] because that widget can't be shrunk to
/// Figma's exact 44x24 track without distorting the thumb.
class _SettingsToggle extends StatelessWidget {
  const _SettingsToggle({required this.value, required this.onChanged});

  final bool value;

  /// Null: can't be changed (yet).
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: AppDimensions.settingsToggleWidth,
        height: AppDimensions.settingsToggleHeight,
        padding: const EdgeInsets.all(AppDimensions.settingsToggleThumbInset),
        decoration: BoxDecoration(
          color: value ? AppColors.agroForest950 : AppColors.agroBorder300,
          borderRadius: BorderRadius.circular(AppDimensions.pillBorderRadius),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: AppDimensions.settingsToggleThumbSize,
            height: AppDimensions.settingsToggleThumbSize,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
