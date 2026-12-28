import 'package:flutter/material.dart';

// Values follow the Figma file's "AgroEko Palette" / "DS Semantic Colors"
// variables (December 2026 rebrand). The old names are kept so screens didn't
// have to change; the Figma variable is noted next to each changed value.
class AppColors {
  // ── SHARED BRAND COLORS ──
  // Core design-system palette, reused across multiple screens/components.

  // Splash Screen, screen background
  // Login Screen, Primary Button background
  static const Color agroGreen700 = Color(
    0xFF3D7A2E,
  ); // Figma: color/brand/primary-deep

  // Splash Screen, Title text; CTA button text
  // Login Screen, Header Band background; heading text
  static const Color agroForest950 = Color(
    0xFF1E3A20,
  ); // Figma: color/brand/heading

  // Splash Screen, CTA button background
  // Login Screen, Secondary Button background
  static const Color agroGreen100 = Color(
    0xFFEAF3D6,
  ); // Figma: color/bg/soft-green

  // Login Screen, secondary/muted text (subtitle, input placeholders, footer)
  static const Color agroInk500 = Color(0xFF655D55); // Figma: color/text/muted

  // Login Screen, input field border
  static const Color agroBorder300 = Color(
    0xFFE3D2B0,
  ); // Figma: color/border/default

  // Splash Screen, Logo backdrop; selected language pill background
  // Login Screen, Body background; Logo backdrop; Input box background; Primary Button text
  static const Color white = Color(0xFFFFFFFF);

  // ── LANGUAGE SWITCH (DS/LanguageSwitch component) ──
  // Shared component, used on the Splash, Login and Register screens.

  // Splash Screen, Login Screen, Register Screen — pill track background
  static const Color languageSwitchTrack = Color(0x2EFFFFFF);

  // Splash Screen, Login Screen, Register Screen — selected pill text
  static const Color agroGreen800 = Color(
    0xFF3D7A2E,
  ); // Figma: color/brand/primary-deep

  // ── CHECKBOX (DS/Checkbox component) ──
  // Checked fill now uses agroGreen700 (Figma: color/brand/primary).

  // ── ACTION BUTTONS ──
  // Primary buttons inside the app (Reserve, Add listing, Save, Send, the
  // wizard's Next...). Figma: color/action/primary → izvedeni/terakota-kopche.
  // Sign-in screens (Login, Register, password, verification) stay green.
  static const Color actionPrimary = Color(0xFFC4511A);

  // ── SPLASH SCREEN ──
  // Background (Figma: #2F6B3A, same value as status/uspeh) and title text
  // (Figma: osnovna/lenena).
  static const Color splashBackground = Color(0xFF2F6B3A);
  static const Color splashTitleText = Color(0xFFFBF5E9);

  // ── SPLASH SCREEN ONLY ──
  static const Color splashSubtitleText = Color(0xE6FFFFFF);
  static const Color languageLabelText = Color(0xD9FFFFFF);

  // ROLE SCREEN COLORS
  static const Color languageToggleGreen = Color(
    0xFF3D7A2E,
  ); // Figma: color/brand/primary-deep
  static const Color roleScreenBackground = Color(
    0xFFFBF5E9,
  ); // Figma: color/bg/page
  static const Color black = Color(0xFF1A1A1A);
  static const Color lightGrey = Color(0xFF8C8C8C);

  //FORGOT PASSWORD SCREEN BACKGROUND
  static const Color beigeBackground = Color(
    0xFFFBF5E9,
  ); // Figma: color/bg/page

  // REGISTER SCREEN ONLY
  static const Color registerRoleToggleTrack = Color(0xFFF2F5F2);

  // TERMS & PRIVACY SCREEN ONLY
  static const Color agroCream100 = Color(0xFFF3F6F4);

  // EMAIL VERIFICATION SCREEN ONLY
  static const Color agroGold100 = Color(0xFFD1BFA7);

  // PROFILE SCREEN ONLY
  // Avatar circle background; Role Badge background
  static const Color profileSoftMint = Color(0xFFE8F4EC);
  // Email under name; stat card labels
  static const Color profileSecondaryText = Color(0xFF707070);
  static const Color profileStatCardBackground = Color(0xFFF5FAF6);
  static const Color profileStatCardBorder = Color(0xFFCFE2D5);

  // SETTINGS SCREEN ONLY
  // Language row — selected pill text, on the "Light" surface variant of
  // DS/LanguageSwitch (distinct one-off value in Figma, not the shared
  // agro-green-800 token used by the dark-surface variant elsewhere).
  static const Color settingsLanguageSelectedText = Color(
    0xFF3D7A2E,
  ); // Figma: color/brand/primary-deep
  // Delete-account button border/text; DS/Toggle "on" track re-uses
  // agroForest950.
  static const Color settingsDangerColor = Color(0xFFD82830);

  // Header action buttons: a faint white circle on the green band. Not in
  // Figma.
  static const Color headerActionBackground = Color(0x1FFFFFFF);

  // PROVIDER DASHBOARD SCREEN ONLY
  // "На преглед" (pending review) counter value — a distinct amber, not
  // the same as agroGold100 above (no shared Figma variable for it).
  static const Color dashboardPendingReviewAccent = Color(0xFFF0B828);

  // PROVIDER OFFERS SCREEN ONLY
  // Status pill backgrounds — pendingReview pairs with
  // dashboardPendingReviewAccent above for its text; rejected pairs with
  // settingsDangerColor.
  static const Color listingPendingReviewBadgeBackground = Color(0xFFFFF0D0);
  static const Color listingRejectedBadgeBackground = Color(0xFFFAE3E3);

  // PROVIDER AVAILABILITY CALENDAR SCREEN ONLY
  // "Блокирано" (blocked) cell/legend swatch — plain grey, no shared
  // Figma variable for it. Screen background reuses beigeBackground
  // (exact hex match for Figma's agro-cream-50).
  static const Color calendarBlockedGrey = Color(0xFF999999);

  // TOURIST HOME SCREEN ONLY
  // Promo Banner 1 background — one-off gold, no shared Figma variable
  // (Banners 2/3 reuse agroInk500/agroGreen700 above).
  static const Color homeBannerGold = Color(0xFFF8C040);
  static const Color homeBannerImageScrim = Color(0x73000000);

  // LISTING DETAILS SCREEN ONLY
  // Hero image overlay chrome — semi-transparent white/black, no shared
  // Figma variable for either.
  static const Color detailsPhotoCounterBackground = Color(0x8C000000);

  // ALIASES
  static const Color background = roleScreenBackground;
  static const Color grey = lightGrey;
}
