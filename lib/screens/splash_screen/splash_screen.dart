import 'package:flutter/material.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/models/user_role.dart';
import 'package:agroekoturizam/widgets/language_switch.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Continue was tapped before the saved session was checked; move on as
  /// soon as the check finishes.
  bool _waitingForSession = false;

  @override
  void initState() {
    super.initState();
    // Checked in the background while the user picks a language, so
    // Continue usually doesn't have to wait.
    context.read<AuthBloc>().add(const AuthSessionRestoreRequested());
  }

  void _handleContinue() {
    final auth = context.read<AuthBloc>().state;
    if (auth.isInProgress(AuthOperation.restoreSession)) {
      setState(() => _waitingForSession = true);
      return;
    }
    _goNext(auth);
  }

  /// Signed in again: straight to the account's side of the app.
  /// Otherwise: Login.
  void _goNext(AuthState auth) {
    // No role means not a Tourist or Provider account (AuthBloc doesn't
    // restore those anyway).
    final role = auth.user?.role;
    if (role == null) {
      context.push(AppRoutes.login);
      return;
    }
    context.go(switch (role) {
      UserRole.buyer => AppRoutes.home,
      UserRole.owner => AppRoutes.dashboard,
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          _waitingForSession &&
          current.operation == AuthOperation.restoreSession &&
          current.status != AuthOperationStatus.inProgress,
      listener: (context, state) {
        setState(() => _waitingForSession = false);
        _goNext(state);
      },
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.splashHorizontalPadding,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double availableHeight = constraints.maxHeight;

              // The logo is the only fixed-size (non-text) element allowed to
              // shrink. It stays at its full design size as long as the
              // flexible gaps can absorb the shortfall on their own; only
              // once available height drops below what the rest of the
              // content needs does the logo start giving up room, down to a
              // floor that keeps it recognizable.
              final double logoSize =
                  (availableHeight -
                          AppDimensions.splashFixedContentHeightExcludingLogo)
                      .clamp(
                        AppDimensions.splashLogoMinSize,
                        AppDimensions.splashLogoSize,
                      )
                      .toDouble();

              final Widget content = _SplashContent(
                logoSize: logoSize,
                selectedLanguageCode: context
                    .watch<LocaleBloc>()
                    .state
                    .switchCode,
                onLanguageChanged: (code) {
                  // Saved app-wide; AgroEkoTurizamApp rebuilds every screen.
                  context.read<LocaleBloc>().add(LanguageChanged(code));
                },
                onContinuePressed: _waitingForSession ? null : _handleContinue,
              );

              // Absolute floor: fixed text/controls + smallest logo, with the
              // flexible gaps collapsed to zero. Only below this point can
              // spacing/logo shrinking alone no longer prevent overflow, so
              // only then does the screen become scrollable.
              final double minPossibleHeight =
                  AppDimensions.splashFixedContentHeightExcludingLogo +
                  AppDimensions.splashLogoMinSize;

              if (availableHeight < minPossibleHeight) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: availableHeight),
                    child: content,
                  ),
                );
              }

              return content;
            },
          ),
        ),
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent({
    required this.logoSize,
    required this.selectedLanguageCode,
    required this.onLanguageChanged,
    required this.onContinuePressed,
  });

  final double logoSize;
  final String selectedLanguageCode;
  final ValueChanged<String> onLanguageChanged;

  /// Null while the saved session is still being checked.
  final VoidCallback? onContinuePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          flex: AppDimensions.splashTopSpacerHeight.round(),
          child: const SizedBox(height: AppDimensions.splashTopSpacerHeight),
        ),
        _SplashLogo(size: logoSize),
        Flexible(
          flex: AppDimensions.splashContentGap.round(),
          child: const SizedBox(height: AppDimensions.splashContentGap),
        ),
        Text(
          AppStrings.splashTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: AppDimensions.splashTitleFontSize,
            color: AppColors.splashTitleText,
          ),
        ),
        Flexible(
          flex: AppDimensions.splashContentGap.round(),
          child: const SizedBox(height: AppDimensions.splashContentGap),
        ),
        SizedBox(
          width: AppDimensions.splashSubtitleMaxWidth,
          child: Text(
            AppStrings.splashSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.splashSubtitleFontSize,
              color: AppColors.splashSubtitleText,
            ),
          ),
        ),
        Flexible(
          flex: AppDimensions.splashMidSpacerHeight.round(),
          child: const SizedBox(height: AppDimensions.splashMidSpacerHeight),
        ),
        Text(
          AppStrings.chooseLanguage,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: AppDimensions.languageLabelFontSize,
            color: AppColors.languageLabelText,
          ),
        ),
        Flexible(
          flex: AppDimensions.splashContentGap.round(),
          child: const SizedBox(height: AppDimensions.splashContentGap),
        ),
        LanguageSwitch(
          selectedLanguageCode: selectedLanguageCode,
          onChanged: onLanguageChanged,
        ),
        Flexible(
          flex: AppDimensions.splashContentGap.round(),
          child: const SizedBox(height: AppDimensions.splashContentGap),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onContinuePressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.agroGreen100,
              foregroundColor: AppColors.agroForest950,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.ctaVerticalPadding,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppDimensions.ctaBorderRadius,
                ),
              ),
            ),
            child: Text(
              AppStrings.continueButton,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppDimensions.ctaFontSize,
              ),
            ),
          ),
        ),
        Flexible(
          flex: AppDimensions.splashBottomSpacerHeight.round(),
          child: const SizedBox(height: AppDimensions.splashBottomSpacerHeight),
        ),
      ],
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final double scale = size / AppDimensions.splashLogoSize;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            left: AppDimensions.splashLogoMarkLeft * scale,
            top: AppDimensions.splashLogoMarkTop * scale,
            width: AppDimensions.splashLogoMarkWidth * scale,
            height: AppDimensions.splashLogoMarkHeight * scale,
            child: Image.asset(
              'assets/images/SplashScreen/logo.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
