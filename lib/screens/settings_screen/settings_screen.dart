import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:agroekoturizam/blocs/account/account_bloc.dart';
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

  /// Staff accounts are deleted by an administrator (the website hides the
  /// option for them too).
  static const _staffRoles = {'Admin', 'Moderator', 'Support'};

  Future<void> _confirmExport() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.settingsExportDialogTitle),
        content: Text(AppStrings.settingsExportDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppStrings.cancelReservationDialogKeep,
              style: const TextStyle(color: AppColors.agroForest950),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppStrings.settingsExportDialogConfirm,
              style: const TextStyle(
                color: AppColors.agroGreen700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    context.read<AccountBloc>().add(const PersonalDataExportRequested());
  }

  /// The ZIP is saved; let the user keep it (Files, Drive, email...).
  Future<void> _shareExport(String path) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        title: AppStrings.settingsDownloadDataButton,
      ),
    );
  }

  Future<void> _openDeleteDialog(String email) async {
    context.read<AccountBloc>().add(const AccountDeletionDialogOpened());
    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteAccountDialog(email: email),
    );
    if (deleted != true || !mounted) return;
    // The backend closed the account; clear the session here too.
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    final messenger = ScaffoldMessenger.of(context);
    context.go(AppRoutes.login);
    messenger.showSnackBar(
      SnackBar(content: Text(AppStrings.settingsAccountDeleted)),
    );
  }

  void _showSnack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final emailEnabled = context
        .watch<NotificationPreferencesBloc>()
        .state
        .emailEnabled;
    return MultiBlocListener(
      listeners: [
        BlocListener<NotificationPreferencesBloc, NotificationPreferencesState>(
          listenWhen: (before, now) => now.saveFailed && !before.saveFailed,
          listener: (context, state) =>
              _showSnack(AppStrings.settingsNotificationsSaveFailed),
        ),
        BlocListener<AccountBloc, AccountState>(
          listenWhen: (before, now) =>
              before.export.status != now.export.status,
          listener: (context, state) {
            final export = state.export;
            if (export.status == AccountExportStatus.ready &&
                export.filePath != null) {
              _shareExport(export.filePath!);
            } else if (export.status == AccountExportStatus.failed) {
              _showSnack(export.error ?? AppStrings.settingsExportFailed);
            }
          },
        ),
      ],
      child: _buildScreen(context, emailEnabled),
    );
  }

  Widget _buildScreen(BuildContext context, bool? emailEnabled) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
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
                    Builder(
                      builder: (context) {
                        final preparing =
                            context.select(
                              (AccountBloc bloc) => bloc.state.export.status,
                            ) ==
                            AccountExportStatus.preparing;
                        return SecondaryButton(
                          label: preparing
                              ? AppStrings.settingsExportPreparing
                              : AppStrings.settingsDownloadDataButton,
                          onPressed: preparing || user == null
                              ? null
                              : _confirmExport,
                        );
                      },
                    ),
                    if (user != null &&
                        !user.roles.any(_staffRoles.contains)) ...[
                      const SizedBox(height: AppDimensions.settingsSectionGap),
                      SecondaryButton(
                        label: AppStrings.settingsDeleteAccountButton,
                        backgroundColor: AppColors.agroCream100,
                        borderColor: AppColors.settingsDangerColor,
                        textColor: AppColors.settingsDangerColor,
                        onPressed: () => _openDeleteDialog(user.email),
                      ),
                    ],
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

/// Asks for the account's email (the delete button stays off until it
/// matches, like the website) and the current password, then deletes the
/// account. Closes with `true` once the backend has deleted it; on failure
/// it stays open with the backend's reason.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.email});

  final String email;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailMatches =>
      _email.text.trim().toLowerCase() == widget.email.trim().toLowerCase();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccountBloc, AccountState>(
      listenWhen: (before, now) =>
          before.deletion.status != now.deletion.status,
      listener: (context, state) {
        if (state.deletion.status == AccountDeletionStatus.deleted) {
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        final deletion = state.deletion;
        final sending = deletion.status == AccountDeletionStatus.sending;
        final canDelete = _emailMatches && !sending;
        return AlertDialog(
          title: Text(AppStrings.settingsDeleteDialogTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.settingsDeleteDialogWarning),
                const SizedBox(height: AppDimensions.settingsSectionGap),
                TextField(
                  controller: _email,
                  enabled: !sending,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: AppStrings.settingsDeleteDialogEmailLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppDimensions.settingsSectionGap),
                TextField(
                  controller: _password,
                  enabled: !sending,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: AppStrings.settingsDeleteDialogPasswordLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (deletion.status == AccountDeletionStatus.failed) ...[
                  const SizedBox(height: AppDimensions.settingsSectionGap),
                  Text(
                    deletion.error ?? AppStrings.settingsDeleteFailed,
                    style: const TextStyle(
                      color: AppColors.settingsDangerColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(context, false),
              child: Text(
                AppStrings.cancelReservationDialogKeep,
                style: const TextStyle(color: AppColors.agroForest950),
              ),
            ),
            TextButton(
              onPressed: canDelete
                  ? () => context.read<AccountBloc>().add(
                      AccountDeletionRequested(
                        confirmation: _email.text,
                        currentPassword: _password.text,
                      ),
                    )
                  : null,
              child: sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.settingsDangerColor,
                      ),
                    )
                  : Text(
                      AppStrings.settingsDeleteDialogConfirm,
                      style: TextStyle(
                        color: canDelete
                            ? AppColors.settingsDangerColor
                            : AppColors.profileSecondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
