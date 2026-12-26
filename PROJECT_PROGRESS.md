# AgroEkoTurizam — Project Progress

_Rural tourism app for Macedonia (Flutter). This page summarizes what has been built so far, how it's structured, and what's still open. Copy/paste this into the GitHub Wiki (e.g. as `Home` or `Project-Progress`) once you push the code._

## Where we left off

**Latest (2026-12-26): new name, new colors, Settings' GDPR buttons on the backend.**
- **Renamed to AgroEkoTurizam** (committed, `1fdba2c`). Package / bundle ID `mk.ukim.finki.agro` (was `com.example.bulka_frontend`), app label "AgroEkoTurizam" on every platform, Dart package `agroekoturizam` (all imports are `package:agroekoturizam/...`), `BulkaApp` → `AgroEkoTurizamApp`, the welcome string key `welcomeToBulka` → `welcomeToApp`. After pulling, run `flutter pub get`. The Google Maps key (when we add maps) must be restricted to `mk.ukim.finki.agro` + the debug SHA-1.
- **New color palette from Figma** (committed, `4cf1462`). `AppColors` now follows the Figma variables "AgroEko Palette" / "DS Semantic Colors": olive primary `#3D7A2E`, heading `#1E3A20`, soft green `#EAF3D6`, muted text `#655D55`, beige border `#E3D2B0`, linen page background `#FBF5E9`. The old names are kept (each changed value notes its Figma variable). New **`AppColors.actionPrimary`** (terracotta `#C4511A`) for the main buttons inside the app, as in Figma; the sign-in screens keep the green primary. Splash background `#2F6B3A` with a light title.
- **Listings without a photo show the app logo on soft green**, like the website's `public-default-image` (not committed yet). New `ListingImagePlaceholder` in `lib/widgets/listing_image.dart`, used by `ListingImage` (no URL / failed to load) and `ProviderListingPhoto`. While a photo loads the space is plain soft green. The per-screen `placeholderColor` option is gone.
- **Settings: "SQ" read as "SO"** (not committed yet). The language row (60 px, 14 px padding) squeezed the language pill, and the text clipping cut off the Q's tail. Vertical padding is now 10 (`settingsLanguageRowVerticalPadding`).
- **Settings: "Преземи ги моите податоци" and "Побарај бришење на сметката" call the backend** (not committed yet, not tried live). New `AccountBloc` (`lib/blocs/account/`): the export downloads `GET /api/users/me/personal-data/export.zip` (a ZIP, not JSON), saves it (`path_provider`) and opens the share sheet (`share_plus`); deletion sends `POST /api/users/me/delete` with `{confirmation: <email>, currentPassword: <or null>}` from a dialog that needs the account email typed first, then signs out. Six `ACCOUNT_DELETE…` errors translated. The button is hidden for Admin/Moderator/Support. Endpoints and texts taken from the website's Account page. See "Account (GDPR) (backend)".
- **The Tourist's profile is saved on the backend** (not committed yet, not tried live). "Зачувај промени" sends `PUT /api/users/me` with the body the website sends: `firstName`/`lastName` (the name field split like on Register), `phone`, and the user's own `displayName`, `preferredCurrencyCode` and `settlementId` unchanged (`AuthProfileUpdateRequested`, `AuthOperation.updateProfile`). The fields count as saved once the backend answers, with a "Профилот е зачуван." snackbar or the translated error. Email and city are read-only while signed in (`LabeledTextField.readOnly`): the backend's update has no email, and the city is a settlement picked from the backend's list (shown from the user's `city`, no picker yet). `AuthUser` now reads `preferredCurrencyCode`, `preferredLanguage` and `city`.
- **The Provider profile is on the backend** (not committed yet; loading checked live, saving not tried). New `ProviderProfileBloc` + `ProviderProfile` model, following the website's provider profile page: `GET /api/provider-profile/me` fills the form (Физичко/Правно лице from `legalType`); a Draft or Rejected profile is saved with `PUT /api/provider-profile/me` and sent for review with "Испрати на преглед" (`POST .../submit`, with a note that is required after a rejection); an **Approved** profile can't be saved directly, so the button becomes "Побарај промена" and sends `POST .../change-request` for an admin to approve; Submitted/Suspended/Blocked profiles can't be changed. The badge shows the real status (ВЕРИФИКУВАН / ЧЕКА ПРЕГЛЕД / ОДБИЕН / НЕ Е ВЕРИФИКУВАН), with the rejection reason under the form. Field mapping: name → `responsiblePerson`, phone → `contactPhone` (international format, checked as on the website), offer name → `businessName`, **"Локација" → `companyAddress`** (decided 2026-12-26; the website sends that field only for companies, so whether the backend keeps it for an individual is unchecked), the contact email is the account email for an individual; Правно лице adds company name, tax number, address, email and additional contacts. The logo is uploaded (`POST /api/media`, purpose `ProviderProfileImage`) and set as the profile's "Avatar" picture (`/api/provider-profile/me/media`); it's public only once an admin approves it. **The categories were removed from both forms** (the backend keeps categories per listing). The GET reply was checked against a real (approved, individual) account on 2026-12-26: the field names match.
- **New Ticket sends the ticket to the backend** (not committed yet, not tried live). `POST /api/me/tickets` with the website's body: `type`, `priority: Normal`, `subject`, `description`, the `linked…Id`s as null, `attachmentMediaAssetIds` and `turnstileToken: null`. An attachment is first uploaded to `POST /api/media` (multipart `file` + `purpose: HelpdeskAttachment`) for its id. The categories are now the backend's ticket types: Резервации, Огласи, Плаќање, **Рецензии**, **Технички проблем**, Друго ("Профил" is gone; the backend has no such type). The send button waits for the website's limits (title 4–160 characters, description 10–4000), with a hint below the form while they aren't met. Once sent, the screen goes back to My Tickets with "Тикетот е испратен." and the new ticket first; on failure the form stays filled in. Tickets are no longer created on the device only. **Unknown:** whether the backend accepts a ticket without a Turnstile token (the website sends one).
- **The chosen language is remembered on the backend** (not committed yet, not tried live). Like the website, when the app's language changes or someone signs in, `_PreferredLanguageSync` (in `app_bloc_providers.dart`) sends `AuthPreferredLanguageChanged`, and AuthBloc calls `PUT /api/users/me/language` with `{languageCode}` only if it differs from the user's `preferredLanguage`. Only `mk` and `en` are sent, as on the website (Albanian stays local). Failures are silent. The language on the phone itself is still kept in `shared_preferences`.

**Before that (2026-12-14, committed): chat from a booking, the Tourist's review and My Offers on the backend.**
- **Chat from a confirmed booking** — Reservation Details ("Пиши му на домаќинот") and each confirmed booking on the Dashboard ("Пиши му на гостинот") open the booking's conversation: its `chatConversationId` if it has one, else `POST /api/bookings/{id}/chat` / `POST /api/provider/bookings/{id}/chat`. Listing Details' chat button uses the Tourist's confirmed booking of that listing when there is one. See "Chat (backend)".
- **Leaving a review** on a backend booking goes to the backend (`POST /api/bookings/{id}/items/{itemId}/review`, or `.../review` for a non-itemized booking); "Остави рецензија" follows the backend's rules. See "Bookings and reviews (backend)".
- **My Offers** shows the host's listings from the backend (`ProviderListingsBloc`, which replaced `ProviderListingCountsBloc`), with a new "Нацрт" (draft) status. See "Provider bookings (backend)".

**Before that (2026-12-14, committed): recommendation events; Search Results without the filter icon.** The app tells the backend what a signed-in Tourist opens and searches for, so `GET /api/me/recommendations` can suggest listings: opening Listing Details sends `POST /api/me/recommendation-events/listing-view`, and a new search on Search Results sends `.../search` (only with a category or region, once per search). Search Results' top bar lost its ⚙ filter button ("Филтри" in the quick-filter row still opens the sheet). The location picker in Search Filters scrolls through all the regions (new test). See "Recommendations (backend)".

**Before that (2026-12-13): the Provider side and notifications go to the backend.**
- **Provider Dashboard** loads the host's bookings (`GET /api/provider/bookings`): confirm and reject (with a reason) on the backend, a new "Потврдени резервации" section, finishing a past booking ("Заврши" / "Не се појави") and **rating the guest on the backend**. The "Активни понуди"/"На преглед" counters come from `/api/provider/itemized-listings/page`. See "Provider bookings (backend)".
- **Booking Request** shows the quote (`BookingQuoteCard`: price per night, total, cancellation policy) and books exactly that quote; a changed quote (`BOOKING_QUOTE_CHANGED`) is shown again for the guest to accept. Booking photos come from the listing's backend cover image (`ProviderListingPhoto`).
- **Notifications** can be swiped away (`DELETE /api/me/notifications/{id}`), and booking notifications open that booking's Reservation Details. Settings' "Известувања" switch turns email notifications on/off (`/api/me/notification-preferences`).

**Before that (2026-12-12): booking goes to the backend.** Booking Request now books with `POST /api/bookings/itemized` and opens the confirmation for the new booking. The date picker only offers the listing's open nights (`/availability`). It first gets a quote (`POST /api/itemized-listings/{slug}/quote`) and sends its `quoteFingerprint` with the booking. The quote was checked live; the booking response hasn't been seen yet. See "Bookings and reviews (backend)".

**Before that (2026-12-08): the Tourist's bookings come from the backend.** My Reservations loads the signed-in Tourist's bookings (`GET /api/bookings`) next to the ones still created locally. A booking that isn't loaded yet (e.g. opened by link) is fetched with `GET /api/bookings/{id}`. Bookings the backend allows to be cancelled (`canSelfCancel`) get "Откажи резервација", with the deadline and an optional reason (`POST /api/bookings/{id}/cancel`). Experience bookings show their date and time slot and only the total price. See "Bookings and reviews (backend)".

**Before that (2026-12-03): listing reviews from the backend.** Listing Details loads a backend listing's reviews from `GET /api/listings/{slug}/reviews`. The response shape is a guess: no listing had a review to check it against (see "Bookings and reviews (backend)").

**Before that (2026-11-21): a connected Buyer flow, without the Dev launcher.**
- The Dev Screen Launcher is gone. The app always starts on Splash, in debug builds too. Its list of screens now lives only in the tests (`test/screen_catalog.dart`).
- My Reservations' "Прегледај детали" opens **Reservation Details**. This is the Reservation Confirmation screen at `AppRoutes.reservationDetails(id)`, showing the booking status instead of "request sent".
- Listing Details has a chat button in the header that starts a conversation with the host (`POST /api/chat/conversations`) and opens it. Listing Details also shows the header icons.
- Search Results' "Карта" opens a **placeholder Map screen** (header only; see "Known gaps").
- The date range picker's header no longer overflows on narrow phones in Macedonian.

**Before that (2026-11-20): the Buyer flow linked as in Figma.**
- The Search Filters sheet has **"Гости" steppers**: total guests plus "Од нив деца", with the number of adults shown, as on the website. Only the total is sent (`guests`), because the backend has no children filter.
- Tourist Home's promo banners open Search Results.
- Tapping a notification marks it read and opens its screen: Reservations (Tourist), Dashboard (Provider) or the ticket.
- Forgot Password notes that the code may be in the spam folder.
- Reset Password now has a Figma frame (04b).

**Before that (2026-11-18): header icons on every root screen.** The My Tickets / Notifications / Settings icons (style agreed with the team) are now on all signed-in root screens of both roles, not just Tourist Home. See "Header actions".

**Before that (2026-11-16): Chat sends and marks read (responses not seen yet); header icons on Home.** Sending (`POST .../messages` with a `clientMessageKey`) and mark as read (`POST .../read`) are wired, but **no Open conversation exists to test them on**: all test conversations are Closed/Blocked (sending returns 400 `CHAT_CONVERSATION_NOT_ACTIVE`), and starting one returns `CHAT_CONFIRMED_BOOKING_REQUIRED` (the Buyer test account has no Confirmed booking). Waiting on the backend team for a confirmed booking or a reopened conversation. Closed/Blocked conversations now show a note instead of the input box. Tourist Home has three new header icons (My Tickets, Notifications with unread badge, Settings) — **style to be agreed before adding them to other screens**. See "Chat (backend)" and "Header actions".

**Before that (2026-11-09): Chat reads from the backend.**
 The chat list loads `GET /api/chat/conversations` (also feeding the Messages badge) and each thread loads its newest 20 messages from `GET /api/chat/conversations/{id}`. Sending, marking read and older messages are still to do. Full detail in "Chat (backend)" below.

**Before that (2026-11-08):** support tickets (list + new Ticket Details screen) and notifications (list, unread count, mark read, mark all read) moved to the backend. Creating a ticket and deleting a notification are still to do. See "Support Tickets (backend)" and "Notifications (backend)".

_The rest of this section is from the earlier auth round:_

Last worked on: **the start of real backend integration** — the app now makes real HTTP calls against the hosted API instead of every action being local-only state. Login, registration (Buyer + Provider), `GET /api/users/me`, and logout are wired for real; the Tourist/Buyer and Provider flows from the previous round are otherwise untouched. Short-point summary below (see "Backend / Auth Integration" section for full detail); next up, whenever we pick this back up:

- **Real Buyer and Provider logins both now route correctly.** Confirmed role strings: `"Admin"` (no destination), `"Buyer"`, and `"Provider"`. **Critical, confirmed live:** a real Provider account's `roles` was `["Buyer", "Provider"]`, not just `["Provider"]` — a Provider account is apparently also a Buyer. `mapBackendRoleToUserRole` (`lib/models/backend_role_mapper.dart`) checks for `"Provider"` first via `List.contains` specifically because of this — an iterate-and-return-on-first-match approach would have routed every real Provider account to Tourist Home instead of the Provider Dashboard, since `"Buyer"` is listed first.
- **Session now restores on app restart.** `SplashScreen` kicks off `SessionController.restoreSession()` in the background (`initState`) and awaits it when "Продолжи" is tapped — a stored token that still works routes straight to Tourist Home/Provider Dashboard; anything else (nothing stored, or the stored token no longer works) falls through to Login exactly as before.
- **Token refresh and 401 handling are both fully real now.** `ApiClient` has a `QueuedInterceptor` that reacts to any 401 by calling `SessionController.attemptTokenRefresh`, which calls the now-confirmed `POST /api/auth/refresh` and, on success, retries the original request transparently with the new token. **Confirmed live: the backend rotates the refresh token on every use** — the response hands back a brand-new `refreshToken` that must overwrite the old one, which this does via the same `_applyAuthenticatedSession` tail end `login` uses. On any failure (no stored refresh token, or the backend call itself fails), it forces a clean local logout instead of leaving the app believing it's still authenticated.
- **Flutter Web is blocked against the real hosted backend by CORS** (no `Access-Control-Allow-Origin` on the backend's preflight response) — all backend-integration testing has to happen on Android or Windows desktop, not Chrome/web, until the backend owner adds a CORS policy.
- Still open from the Tourist/Buyer round: Map View has only a placeholder screen (see "Known gaps"), rejected/cancelled reservations still aren't shown on My Reservations, and the 2 Provider Offers `TODO` actions are still blocked on an Edit Listing screen. (Reservation Details and the Settings/Notifications/My Tickets entry points have since been added.)
- _(The names `SessionController`, `mapBackendRoleToUserRole` and the other `...Controller` singletons in these older notes were replaced by blocs when state moved to `flutter_bloc`: session handling is now `AuthBloc`, the role mapping is `AuthUser.role`. See "Architecture / design system".)_
- Everything below this point reflects the actual current state of the code, not just intentions — cross-check `lib/` if anything here looks stale.

## Status at a glance

| Screen | Status | Notes |
|---|---|---|
| Splash & Language | ✅ Implemented, **real backend call** | Vertically responsive on short devices; on start it restores the session (`AuthSessionRestoreRequested`), and "Продолжи" routes straight to Tourist Home/Provider Dashboard on a still-valid stored session, falling back to Login otherwise |
| Login | ✅ Implemented, **real backend auth** | `POST /api/auth/login` for real; routes Buyer accounts to Tourist Home and Provider accounts to the Provider Dashboard; Google sign-in button still UI-only |
| Forgot Password | ✅ Implemented, **real backend call** | "Send code" calls `POST /api/auth/forgot-password` for real, then opens the new Reset Password screen; a note says to check the spam folder |
| Reset Password | ✅ Implemented, **real backend call**, Figma "04b – Reset Password" | Code + new password calls `POST /api/auth/reset-password` for real; the Figma frame was drawn afterwards from this screen, reusing Forgot Password's layout |
| Register | ✅ Implemented | Submit gated on Terms checkbox; now collects first/last/display name (+ business name for Provider) needed by the real register endpoints |
| Terms & Privacy Acceptance | ✅ Implemented, **real backend call** | Submit gated on all 3 consents; "ПРИФАТИ И ПРОДОЛЖИ" now calls `POST /api/auth/register/buyer` or `.../provider` for real (see "Backend / Auth Integration") |
| Email Verification | ✅ Implemented, **real backend calls** | Now has a real code-entry field + "ПОТВРДИ" calling `POST /api/auth/verify-email` for real; "Resend" now calls `POST /api/auth/resend-email-verification` for real too. Temporary dev button removed. |
| Profile (Tourist) | ✅ Implemented, **real backend call** (not tried live yet) | Pre-filled from the signed-in user; "Зачувај промени" (only after an edit) saves the name and phone with `PUT /api/users/me`; email and city are read-only; hosts `TouristBottomNav` (`selectedIndex: 4`) |
| Profile (Provider · Физичко лице) | ✅ Implemented, **real backend call** (not tried live yet) | Loads and saves `/api/provider-profile/me` (change request once approved, "Испрати на преглед" for a draft/rejected profile); real review status badge; stat cards from the host's backend listings |
| Profile Setup (Provider · Правно лице) | ✅ Implemented, **real backend call** (not tried live yet) | Shown when the subject-type toggle is "Правно лице"; business fields saved to the provider profile, the logo as its "Avatar" picture |
| Bottom Nav — Tourist / Provider | ✅ Implemented | **Both** roles fully wired now — `TouristBottomNav` centrally resolves all 5 tabs (Дома/Пребарај/Резервации/Пораки/Профил), mirroring `ProviderBottomNav`'s pattern |
| Tourist · Home (Дома) | ✅ Implemented, **real backend call** | Search bar → Search Filters sheet; listings from `GET /api/listings`, categories from `GET /api/categories`; promo banners and category chips open Search Results (a chip searches its category) |
| Tourist · Search Filters (sheet) | ✅ Implemented, **real backend call** | Categories, regions and amenities from `GET /api/categories`, `/api/regions`, `/api/amenities`; Keyword/location/price range/dates/rating/**guests (total + children steppers)**/categories/amenities — one `ListingSearchFilter`, live result count. Only the total is sent (`guests`) |
| Tourist · Search Results | ✅ Implemented, **real backend call** | List view from `GET /api/listings`; quick-filter row ("Филтри" opens the sheet; the top bar's ⚙ button was removed); "Карта" opens the Map View placeholder; a signed-in Tourist's new searches are sent as recommendation events |
| Tourist · Map View | 🟡 Placeholder | Opens from "Карта"; header only. The map waits on a map package (backend has `/api/listings/map-clusters`) — see "Known gaps" |
| Tourist · Listing Details | ✅ Implemented | Gallery, favorites, host row, description, amenities, location placeholder, reviews (from `GET /api/listings/{slug}/reviews` for backend listings), booking footer (accommodation-only); header chat button opens the conversation of the Tourist's confirmed booking of this listing, otherwise tries `POST /api/chat/conversations` (the backend refuses without a confirmed booking); opening it as a signed-in Tourist sends a listing-view recommendation event |
| Tourist · Booking Request | ✅ Implemented, **real backend call** (open nights from `/availability`, quote from `/quote` shown in `BookingQuoteCard`, then `POST /api/bookings/itemized`; booking response not seen yet) | **Not a Figma screen** — built from existing app primitives since no current-design frame defines this step |
| Tourist · Reservation Confirmation | ✅ Implemented | Right after booking it shows "request sent" wording — reservation starts `pending`, not auto-confirmed |
| Tourist · Reservation Details | ✅ Implemented, **real backend call** | The same screen at `AppRoutes.reservationDetails(id)`, opened from "Прегледај детали": shows the booking status; loads `GET /api/bookings/{id}` if needed; "Откажи резервација" when the backend allows it |
| Tourist · My Reservations | ✅ Implemented | Претстојни/Минати toggle; loads the Tourist's bookings from `GET /api/bookings` next to local ones; rejected/cancelled reservations intentionally not shown yet |
| Tourist · Leave Review | ✅ Implemented | Only reachable from a completed, not-yet-reviewed reservation |
| Tourist · Review Submitted | ✅ Implemented | "Назад кон резервации" → My Reservations, Минати tab |
| Provider Dashboard | ✅ Implemented, **real backend call** | Hosts `ProviderBottomNav`; pending and completed bookings from `GET /api/provider/bookings`, "Прифати"/"Одбиј" confirm/reject on the backend; confirmed bookings listed, past ones can be finished ("Заврши" / "Не се појави"); listing counters from `/api/provider/itemized-listings/page`; "Оцени гостин" opens Rate Guest while the backend allows a rating, then shows "Гостинот е оценет" |
| Provider · Моите понуди (Offers) | ✅ Implemented, **real backend call** (`GET /api/provider/itemized-listings/page`, not yet checked live) | The signed-in host's listings, plus offers made with the wizard on this device; 2 of its per-card actions are `TODO` (need an Edit Listing screen) |
| Provider · Availability Calendar | ✅ Implemented | Reachable via nav "Календар" |
| Provider · Create Offer Wizard (7 steps + Review) | ✅ Implemented | Reachable via both "+ Додади нова понуда" buttons (Dashboard, Offers) |
| Provider · Offer Published (Success) | ✅ Implemented | Reached only after a successful publish |
| Provider · Rate Guest | ✅ Implemented, **real backend call** (not yet tried live) | Opened only from a completed reservation's "Оцени гостин" on the Dashboard; backend bookings are rated with `POST .../guest-review`, sample reservations still locally |
| Provider · Rating Saved (Success) | ✅ Implemented | Reached only after a successful rating submit |
| Settings | ✅ Implemented, **real backend call** | Reachable from the Settings icon in the root screens' headers (see "Header actions"); "Известувања" turns email notifications on/off (`/api/me/notification-preferences`); "Преземи ги моите податоци" downloads the personal-data ZIP and opens the share sheet; "Побарај бришење на сметката" deletes the account after the email is typed (both not tried live yet); "Одjava" really logs out to Login |
| Notifications | ✅ Implemented, **real backend call** | Loads the list and unread count; tapping marks read on the backend and opens the notification's screen (the booking's Reservation Details, Reservations or Dashboard, or the ticket); swipe left to dismiss (`DELETE`). Reachable from the bell icon in the root screens' headers, which shows the unread count as a badge |
| Messages · Chat List | ✅ Implemented, **real backend call** (`GET /api/chat/conversations`) | Reachable via "Пораки" on both the Tourist and Provider bottom nav; no bottom nav of its own (see "Confusing" section) |
| Messages · Chat Thread | ✅ Implemented, **real backend call** (`GET /api/chat/conversations/{id}`) | Reachable from Chat List, Listing Details' chat button, Reservation Details and the Dashboard's confirmed bookings. Shows the newest 20 messages. Sending (`POST .../messages`) and marking read (`POST .../read`) call the backend, but neither has been tested on an Open conversation yet; Closed/Blocked conversations show a note instead of the input box |
| Support · My Tickets | ✅ Implemented, **real backend call** | Loads `GET /api/me/tickets`; tapping a ticket opens Ticket Details. Reachable from the My Tickets icon in the root screens' headers |
| Support · New Ticket | ✅ Implemented, **real backend call** (not tried live yet) | Reachable from My Tickets only. Sends `POST /api/me/tickets` (the attachment first to `POST /api/media`); categories are the backend's ticket types; title/description length checked as on the website |
| Support · Ticket Details | ✅ Implemented, **real backend call**, **not a Figma screen** | Loads `GET /api/me/tickets/{id}`. Shows number, status, dates, category, title, description and attachments. Built from the My Tickets card and the New Ticket field styles |
| Choose Role | ❌ Not started | No Figma frame implemented yet |
| Edit Listing screen | ❌ Not started | Blocks 2 Offers-screen actions |
| Real Map View / coordinates | ❌ Not started | Needs a package + `ProviderListing` lat/lng decision — see "Known gaps" |
| Backend / API integration | 🟡 In progress | Calls the real hosted API (`https://agro.finki.net.mk`) for: auth (login, registration, email verification, password reset, token refresh, `GET /api/users/me`, logout); public listings, categories, regions and amenities; notifications (list, unread count, mark read, mark all read, dismiss, email preferences); support tickets (list, details, create); chat (conversation list, messages, sending, marking read — the last two not yet tested on an Open conversation — and starting a conversation, also from a booking); the Tourist's bookings (list, details, cancel, open nights, quote, create, review); listing reviews (read); the Provider's bookings (list, confirm, reject, finish, rate the guest) and listings; recommendation events; the account's personal-data export and deletion; saving the Tourist's and the Provider's profile and the preferred language. Still local only: favorites, the Provider's offers (Create Offer, reactivate), the Provider's availability calendar |

All screens above were built directly from the team's Figma file ("Rural Tourism"), matched frame-by-frame — colors, typography, spacing, and assets pulled from Figma via MCP rather than eyeballed.

## What's left to wire to the backend (2026-12-26)

Checked against the code (TODOs, blocs without HTTP calls) and the website's API client. Endpoints in brackets are the ones the website uses.

**Screens that exist but still save only on the device:**
| Feature | Screen | Endpoint(s) to use |
|---|---|---|
| Publish an offer | Create Offer wizard (7 steps) | `POST /api/provider/itemized-listings` (+ items, photos); the location step needs a map first |
| Edit / reactivate an offer | My Offers ("Уреди", "Уреди и поднеси повторно") | needs an Edit Listing screen, then `PUT /api/provider/itemized-listings/{id}` |
| Availability calendar | Provider Calendar | `GET /api/provider/itemized-listings/{id}/calendar`, `.../items/{itemId}/availability` |

**Backend features with no app screen yet:**
- **Map** — Map View is a placeholder; the backend has `/api/listings/map-clusters` (+ `/{id}/listings`). Needs a map package and the Maps key.
- **Recommendations** — the app sends the events, but nothing shows `GET /api/me/recommendations` yet (e.g. a "Препорачано" row on Home).
- **Promo banners** — Home's banners are local; the backend has `/api/banners` (+ `/click`, `/impression`).
- **Provider: cancel a booking** (`/api/provider/bookings/{id}/cancel`, `/cancel-confirmed`) and **reply to a review** (`/api/provider/reviews/{id}/reply`).
- **Chat: older messages** — only the newest 20 load.
- **Tickets: reply and reopen** — Ticket Details only shows a ticket; the backend has `POST /api/me/tickets/{id}/messages` and `/reopen`.
- **Google / Facebook sign-in** (`/api/auth/external/...`) — the Login button is UI only. **2FA** (`/api/auth/2fa/...`) — accounts with 2FA get a "not supported" message.
- **Legal documents** — Terms & Privacy text is in the app; the backend serves `/api/legal/requirements` and `/api/legal-documents/{id}` and records acceptance (`/api/account/legal-acceptance`).
- Not in the app's Figma at all: the product marketplace (`/api/product-offerings`, `/api/product-orders`, ...), events and news, newsletter, provider payments and reports.

**Stays on the device for now (no backend support):** favorites — the website's API has no favorites endpoint.

**Wired but not yet confirmed live:** chat sending and marking read (no Open conversation to test on), the booking response, rating the guest, the personal-data export and account deletion, saving the Tourist's profile and the language, creating a ticket.

**Smaller follow-ups:** a city picker on the Tourist profile (`/api/regions/{id}/municipalities`, `/api/municipalities/{id}/settlements`, then `settlementId`); the display currency (`PUT /api/users/me/display-currency`).

## Navigation flow implemented so far

The original registration flow is unchanged and still the only "start to finish" wired path for a brand new user:

```mermaid
flowchart TD
    Splash["Splash & Language"] -->|"Продолжи, no/expired session"| Login
    Splash -->|"Продолжи, session restored"| RestoredHome["Tourist Home / Provider Dashboard"]
    Login -->|Заборавена лозинка?| ForgotPassword["Forgot Password"]
    ForgotPassword -->|ИСПРАТИ КОД succeeds| ResetPassword["Reset Password"]
    ResetPassword -->|РЕСЕТИРАЈ ЛОЗИНКА succeeds| Login
    Login -->|Регистрирајте се| Register
    ForgotPassword -->|Најавете се| Login
    Register -->|Веќе имате сметка?| Login
    Register -->|РЕГИСТРИРАЈ СЕ enabled| Terms["Terms & Privacy"]
    Terms -->|ПРИФАТИ И ПРОДОЛЖИ enabled| EmailVerify["Email Verification"]
    EmailVerify -->|Промени е-пошта| Register
    EmailVerify -->|"ПОТВРДИ succeeds, role = Гостин"| Profile["Profile · Tourist"]
    EmailVerify -->|"ПОТВРДИ succeeds, role = Понудувач"| ProviderProfile["Profile · Provider"]
    ProviderProfile -->|"Тип на субјект = Правно лице"| ProviderLegal["Profile Setup · Правно лице"]
```

**The Provider role has a real, fully-connected shell**, all through `ProviderBottomNav` (every tap either switches tabs in place or `pushReplacement`s to the target screen — never a silent stacked push):

```mermaid
flowchart TD
    Dashboard["Provider Dashboard (Табла)"] <--> |nav tabs| Offers["Моите понуди (Понуди)"]
    Offers <--> |nav tabs| Calendar["Availability Calendar (Календар)"]
    Calendar <--> |nav tabs| Chat["Chat List (Пораки)"]
    Chat <--> |nav tabs| ProviderProfileNav["Profile (Профил)"]
    Dashboard -->|"+ Додади нова понуда"| Wizard["Create Offer Wizard (7 steps)"]
    Offers -->|"+ Додади нова понуда"| Wizard
    Wizard -->|Објави, success| OfferSuccess["Offer Published"]
    OfferSuccess -->|"Прегледај ги моите понуди"| Offers
    OfferSuccess -->|"Оди на контролна табла"| Dashboard
    Dashboard -->|"Оцени гостин (unrated completed reservation)"| RateGuest["Rate Guest"]
    RateGuest -->|"Испрати оцена, success"| RatingSaved["Rating Saved"]
    RatingSaved -->|"Оди на контролна табла"| Dashboard
```

Note this diagram is a simplification — Dashboard/Offers/Calendar/Chat/Profile don't literally form a ring; every nav tap resolves independently to whichever of those 5 screens was tapped, from whichever one you're currently on. See "Provider Create Offer Wizard" and "Provider Rate Guest" below for exactly how exiting/cancelling and publishing/submitting manage the navigation stack, which is more involved than a simple push/pop.

**The Tourist role now has an equally real, fully-connected shell**, through `TouristBottomNav` (same "resolve centrally, guard against re-pushing the tab you're already on" pattern as `ProviderBottomNav`):

```mermaid
flowchart TD
    Home["Tourist Home (Дома)"] <-->|nav tabs| Results["Search Results (Пребарај)"]
    Results <-->|nav tabs| MyRes["My Reservations (Резервации)"]
    MyRes <-->|nav tabs| Chat["Chat List (Пораки)"]
    Chat <-->|nav tabs| Profile["Profile (Профил)"]
    Home -->|Search bar| Filters["Search Filters (sheet)"]
    Filters -->|"Прикажи резултати"| Results
    Home -->|Listing card| Details["Listing Details"]
    Results -->|"Прикажи детали"| Details
    Results -->|"Карта"| Map["Map View (placeholder)"]
    Home -->|Promo banner| Results
    Details -->|Header chat button| Thread["Chat Thread"]
    Details -->|"Резервирај (accommodation only)"| Booking["Booking Request"]
    Booking -->|Submit, success| Confirm["Reservation Confirmation"]
    Confirm -->|"Прегледај ги моите резервации"| MyRes
    Confirm -->|"Назад кон почетна"| Home
    MyRes -->|"Прегледај детали"| ResDetails["Reservation Details"]
    MyRes -->|"Остави рецензија (completed, unreviewed)"| Review["Leave Review"]
    Review -->|"Испрати рецензија, success"| ReviewDone["Review Submitted"]
    ReviewDone -->|"Назад кон резервации"| MyRes
```

Same simplification note as the Provider diagram — the 5-tab ring is really "every tab resolves independently from wherever you are," not a literal cycle. `ListingDetailsScreen`/`BookingRequestScreen` carry an `originTabIndex` (0 from Home, 1 from Search Results) so the navbar highlights the section the user actually came from instead of hardcoding "Дома" — only `ReservationConfirmationScreen` onward switches to "Резервации", once a reservation genuinely exists. Search Results' "Карта" opens Map View, which is only a placeholder so far.

**A third cluster of screens opens from the header icons** (`HeaderActions`, see "Header actions") on the root screens of both roles:

```mermaid
flowchart TD
    Header["Header icons (root screens, both roles)"] --> Settings
    Header --> MyTickets["My Tickets"]
    Header --> Notifications
    MyTickets -->|Креирај нов тикет| NewTicket["New Support Ticket"]
    NewTicket -->|Испрати барање, success| MyTickets
    MyTickets -->|Tap a ticket| TicketDetails["Ticket Details"]
    Notifications -->|"Tap (ticket notification)"| TicketDetails
    Settings -->|Одјава| Login
```

Tapping a booking notification opens Reservations (Tourist) or the Dashboard (Provider).

**Navigation** is `go_router` (`lib/core/routing/app_router.dart`, paths in `AppRoutes`). The diagrams above show screen-to-screen transitions, not literal `Navigator` calls.

**Data flow.** The data entered on Register travels to Terms & Privacy as a `SignUpData` (a `RegistrationProfile` plus the password) in GoRouter's `extra`, in memory only, because it contains the password. Every other screen that needs an object gets its id in the URL and looks it up in a bloc.

**Shared feature state** uses `flutter_bloc`: one Bloc per feature in `lib/blocs/<feature>/` (auth, locale, public listings, categories, regions, amenities, Provider listings (sample/local), the Provider's backend listings, reservations, Provider bookings, availability, listing availability, booking quote, listing reviews, guest ratings, search, favorites, chat, notifications, notification preferences, support tickets). All of them are created once in `AppBlocProviders` (`lib/blocs/app_bloc_providers.dart`) above the router, and screens read them with `context.read`/`context.watch`/`BlocBuilder`. Because every screen reads the same bloc, a change made on one screen shows up on every other screen straight away. For example, a Tourist's new review updates the rating on Listing Details, Search Results, Provider Offers and Provider Profile at once, since they all read `ListingReviewsBloc`. Blocs don't depend on each other; logic that needs two features is a pure function taking both states (e.g. `AvailabilityState.statusFor`).

**Two pieces of state stay local on purpose**: the Create Offer wizard's `CreateListingDraft` is a mutable object owned by the wizard screen's own `State`, and the Search Filters sheet edits its own copy of `ListingSearchFilter`, which only reaches `SearchBloc` (`SearchFilterApplied`) when "Прикажи резултати" is pressed.

## Screen-by-screen notes

**Splash & Language** (`lib/screens/splash_screen/`)
Solid green background, logo, title/subtitle, language switch (MK/SQ/EN), CTA. Vertically responsive (Galaxy S8+ / 360×740 tested). Covered by `test/splash_screen_responsive_test.dart`.

**Login / Forgot Password / Register / Terms & Privacy / Email Verification**
**This round**: Login, Register, Terms & Privacy, Email Verification (verify + resend), and now Forgot/Reset Password all make real backend calls — see "Backend / Auth Integration" below for the full detail. Register's role toggle still drives which Profile screen Email Verification routes to after a real successful verify.

**Profile · Tourist** (`lib/screens/profile_screen/`)
Pre-filled from `RegistrationProfile`; Save disabled until an actual edit is made; "Резервации" counts the bookings My Reservations lists (pending, confirmed and completed; not cancelled or rejected), loading them when the screen opens; "Омилени места" counts the hearts in `FavoritesBloc` (kept on this device only) and changes as soon as one is tapped. **This round**: gained `bottomNavigationBar: TouristBottomNav(selectedIndex: 4)` — it previously had none at all.

**Profile · Provider (Физичко лице) / Profile Setup · Provider (Правно лице)** (`lib/screens/provider_profile_screen/`, one file)
Selecting "Правно лице" swaps the **entire** screen body (own header, logo upload, company fields, business details, additional contacts, real multi-photo picker) rather than just the personal-data fields. The "Активни понуди"/"Просечна оценка" stat cards count the host's active listings from the backend (`ProviderListingsBloc`, requested when the screen opens; the sample `ListingsBloc` listings when nobody is signed in) and average their `ListingReviewsState.effectiveRating`, updating live. Edits aren't saved to the backend (`TODO`).

**Bottom Nav — Tourist / Provider** (`lib/widgets/bottom_nav_bar.dart`, `lib/widgets/app_bottom_nav.dart`)
**This round**: `TouristBottomNav` now resolves all 5 tabs centrally (Дома/Пребарај/Резервации/Пораки/Профил), exact same switch-and-guard-against-duplicate-push shape `ProviderBottomNav` already used — previously only "Пораки" worked and the other 4 taps were silent no-ops on every Tourist screen. `ProviderBottomNav` itself is untouched.

## Tourist / Buyer flow

Short points — see the code/commit history for full detail; every screen below is real, wired, and reading from shared state, not mocked in place. The backend parts are described in their own sections below.

- **`TouristHomeScreen`** (`lib/screens/tourist_home_screen/`) — recommended (newest) listings from `PublicListingsBloc` (`RecommendedListingsRequested`, `GET /api/listings`) and categories from `CategoriesBloc`; the search bar opens the Search Filters sheet; a category chip searches that category and opens Search Results; promo banners open Search Results.
- **Search Filters sheet** (`lib/screens/tourist_home_screen/search_filters_sheet.dart`) — one `ListingSearchFilter` model (keyword, location (region), price range, dates, rating, **guest count**, categories, amenities). Edits a local copy; only becomes the shared filter on "Прикажи резултати", which shows a **live** result count. The location picker scrolls, so every region can be reached.
- **`SearchBloc`** — holds the one shared "current search" filter, so Search Results and Map View (once built) see the same search. The results come from `PublicListingsBloc` (`ListingSearchRequested`, `MoreSearchResultsRequested`).
- **`SearchResultsScreen`** (`lib/screens/search_results_screen/`) — list of the current search's results; quick-filter row (category/rating chips + "Филтри"/"Цена" reopen the full sheet; the top bar's separate ⚙ button was removed on 2026-12-14); "Карта" opens the Map View placeholder (`lib/screens/map_view_screen/`). Sends a search recommendation event for a signed-in Tourist (see "Recommendations (backend)").
- **`ListingDetailsScreen`** (`lib/screens/listing_details_screen/`) — photo gallery (swipeable), favorite toggle (`FavoritesBloc`, local-only), host row, description, amenities (only what's actually set), location (map still a placeholder), reviews section (`ListingReviewsBloc`), header chat button, and a booking footer **gated to accommodation-category listings only** (`categoryRequiresPrice`) — other categories show the button dimmed/inert rather than a fake nights-based booking flow. Sends a listing-view recommendation event for a signed-in Tourist. The chat button opens the conversation of the Tourist's confirmed booking of this listing if there is one.
- **`BookingRequestScreen`** (`lib/screens/booking_request_screen/`) — **not a Figma screen.** No current-design frame defines a date/guest-count input step, so this reuses existing primitives instead of inventing new visual language: the same date range picker as the filter sheet (`date_range_picker_theme.dart`), plus a capacity stepper matching the Create Offer wizard's own guest-count row. The picker only offers the listing's open nights (`ListingAvailabilityBloc`), the quote is shown in `BookingQuoteCard` (`BookingQuoteBloc`), and "Резервирај" books that quote on the backend (`BookingCreateRequested`). See "Bookings and reviews (backend)".
- **Bookings start `pending`** — a new booking goes through the Provider's accept/reject queue; this intentionally does *not* match Figma's literal "Резервацијата е потврдена!" wording, since that would misrepresent an unapproved booking as confirmed. Local (sample) reservations, still made with `ReservationRequested` for tests and sample data, get a local `bookingReference` (`RB-XXXXX`) and a price snapshot (`nightlyPriceAtBooking`/`serviceFee`/`totalAmount`); backend bookings use the backend's own price (`priceAmountSnapshot`).
- **`ReservationConfirmationScreen`** (`lib/screens/reservation_confirmation_screen/`) — shows the just-created reservation's real data; wording says "request sent", matching the `pending` status. The same screen is Reservation Details.
- **`TouristMyReservationsScreen`** (`lib/screens/tourist_my_reservations_screen/`) — Претстојни (`pending`+`accepted`) / Минати (`completed`) toggle. Shows the signed-in user's reservations (`ReservationsState.forGuest(user.id)`): their backend bookings plus any made locally with their id. **`rejected`/`cancelled` reservations are intentionally shown in neither tab** — flagged with a `TODO`, not silently dropped.
- **`LeaveReviewScreen` / `ReviewSubmittedScreen`** (`lib/screens/leave_review_screen/`, `lib/screens/review_submitted_screen/`) — reachable only from a completed, not-yet-reviewed reservation; already-reviewed reservations show the action dimmed/inert rather than a new invented "already reviewed" badge. A backend booking's review goes to the backend (`BookingReviewSubmitted`, see "Bookings and reviews (backend)"); the thank-you screen opens once it's saved and says when a moderator checks it first. A sample reservation's review still goes to `ListingReviewsBloc`, which re-checks eligibility + no-duplicate regardless of what the UI already checked.
- **`ListingReviewsState.effectiveRating(listing)`** — **the one authoritative rating calculation app-wide.** Real average of a listing's actual `ListingReview`s when any exist; falls back to the old stored `ProviderListing.rating` only for listings with zero reviews. **Every screen that shows a rating** (Listing Details, Search Results, Provider Offers, Provider Profile's average, and the search filter's rating threshold) now calls this instead of reading `listing.rating` directly — `ProviderListing.rating` itself is unchanged/still stored, just demoted to "fallback only."

**Provider Dashboard** (`lib/screens/provider_dashboard_screen/`)
"Контролна табла" — greets the signed-in user; 3 counters ("Активни понуди"/"На преглед" from `ProviderListingsBloc`, "Резервации овој месец" from `ProviderBookingsBloc`); "Резервации кои чекаат" with Прифати/Одбиј (reject asks for a reason), "Потврдени резервации" (not in Figma; each gets "Пиши му на гостинот", past ones also "Заврши"/"Не се појави") and "Завршени резервации". All of it comes from the backend when someone is signed in — see "Provider bookings (backend)"; without a signed-in user (tests, screen catalog) it shows the sample reservations. **"Оцени гостин"** opens `RateGuestScreen` with that exact `Reservation` while a rating is still allowed (backend: before the review deadline and not yet rated; sample: not yet in `GuestRatingsBloc`); a rated backend booking shows "Гостинот е оценет" instead. Hosts `ProviderBottomNav` at `selectedIndex: 0`.

**Provider · Моите понуди (Offers)** (`lib/screens/provider_offers_screen/`)
For a signed-in host: their listings from the backend (`ProviderListingsBloc`, loaded each time the screen opens, see "Provider bookings (backend)") after the offers made with the Create Offer wizard on this device (`ListingsState.created`), with a spinner, "Понудите не можат да се вчитаат." with "Обиди се повторно", or "Сè уште немате понуди.". Without a signed-in user (tests, screen catalog): the sample listings. 4 filter chips (Сите/Активни/На преглед/Одбиени, matching Figma exactly — archived listings and drafts show under "Сите" with no dedicated chip). Status pill/message/action per card driven by `ListingStatus`, never scattered strings. Each card shows the listing's photo (`ProviderListingPhoto`), or the placeholder. A backend listing shows its region's name (it has no address) and, when active, its bookings starting this month (pending/confirmed/completed, from `ProviderBookingsBloc`). Only "Активирај повторно" is wired (`ListingReactivated`, local), and only on local listings: the backend (and the website) has no reactivate. "Уреди"/"Уреди и поднеси повторно" remain `TODO`s pending an Edit Listing screen.

**Provider · Availability Calendar** (`lib/screens/provider_availability_calendar_screen/`)
Real `DateTime`-driven month calendar backed by `AvailabilityBloc` (**local only**; `TODO` to load from the availability API), `AvailabilityStatus` derived per-day through `AvailabilityState.statusFor` (`occupied` computed from the reservations, `blocked` is the only stored state), multi-select `Set<DateTime>` UI state kept separate from availability itself.

**Provider · Create Offer Wizard** (`lib/screens/create_offer_wizard_screen/`)
One route/one `StatefulWidget`, `_currentStep` swaps content, one shared mutable `CreateListingDraft`. See the previous revision of this doc (or the code itself) for the full step-by-step breakdown; the short version: 7 Figma steps + Review, per-step validation, a centralized `categoryRequiresPrice` rule, exit/cancel via a discard-confirmation dialog only when the draft has real content, and `ListingCreated(draft)` to `ListingsBloc` on publish (always `status: pendingReview`). **Local only** — nothing is sent to the backend yet.

**Provider · Offer Published (Success)** (`lib/screens/create_offer_success_screen/`)
Reached only via `pushReplacement`; both actions leave with `context.go(...)`, which replaces the whole stack with the target screen.

**Provider · Rate Guest** (`lib/screens/rate_guest_screen/`)
Rates the guest of one specific `completed` `Reservation`, passed in directly (not looked up by id) from the Dashboard. Guest row shows a derived avatar (initials computed from `reservation.guestName`, same pattern used elsewhere in the app), name, and a listing+date-range+year context line (the year is a one-off composition local to this screen — no other screen using the shared `formatMkDateRange` shows one, so the shared formatter itself wasn't changed). A 5-star control (`agroGold100` filled / `agroBorder300` empty — exact Figma colors) drives a single `int _rating` (0 = unselected), plus an optional multi-line note. "Испрати оцена" is disabled until `_rating >= 1`. For a backend booking, submitting sends `ProviderGuestReviewSubmitted` to `ProviderBookingsBloc` (`POST .../guest-review`, see "Provider bookings (backend)") and opens Rating Saved once the backend has saved it; a refusal shows its message. A sample reservation goes to `GuestRatingsBloc` instead, which re-checks eligibility (`status == completed`) and no-duplicates regardless of what the UI already checked. Both then `pushReplacement` to the Rating Saved screen.

**Provider · Rating Saved (Success)** (`lib/screens/rating_saved_screen/`)
Visually and structurally mirrors `CreateOfferSuccessScreen` (same check-circle/heading tokens, different top padding, only one action button instead of two). "Оди на контролна табла" does `context.go(AppRoutes.dashboard)`, same pattern as the offer-published flow — Back can never return to a submitted rating form.

**Settings / Notifications / Messages / Support**
See "Notifications (backend)", "Chat (backend)" and "Support Tickets (backend)". Settings' "Известувања" switch controls email notifications; data export and account deletion are still `TODO` (no backend endpoint known).

**Screen catalog** (`test/screen_catalog.dart`) — test-only, formerly the Dev Screen Launcher
The Dev Screen Launcher was removed from the app on 2026-11-21 so debug builds walk the real, connected flow from Splash. Its list of screens moved to the tests: `all_screens_localized_test.dart` opens every entry through its real route in every language, several seeding mock data first (e.g. a `pending`/`completed` reservation) so the screen isn't empty.

## Backend / Auth Integration

_Written before the move to `flutter_bloc`: `SessionController` and `AuthRepository` below are now `AuthBloc` (`lib/blocs/auth/`), and the 401 refresh lives in `AuthInterceptor`. The endpoint findings are unchanged; see "Architecture / design system" for the current structure._

The API contract is `lib/docs/api/swagger.json` (gitignored — kept locally, not in the repo; it used to be in `backend/`), fetched from the hosted **AgroEco Mobile API**. It documents **request schemas only** — no response schemas, no status codes beyond 200, and no role enum anywhere — so every response shape below was confirmed against the real live backend (`https://agro.finki.net.mk`) before being typed, never guessed from the spec alone.

- **Login** (`POST /api/auth/login`) — real request/response, confirmed live. Requires header `X-Client-Type: mobile`; response is `{ success, data: { accessToken, accessTokenExpiresAtUtc, refreshToken, user, twoFactorChallenge, webSession }, errors, traceId }`. `user` matches `AuthUser` exactly. 2FA (`twoFactorChallenge` non-null) is detected and treated as "login not completed" rather than crashing, but isn't implemented — out of scope so far. A failed login due to an unverified email is also confirmed live: 403, `errors: [{ code: "AUTH_EMAIL_NOT_VERIFIED", message: "Email is not verified." }]` — `LoginScreen` detects that specific code (`SessionController.emailNotVerified`) and redirects straight to `EmailVerificationScreen` instead of just showing the message inline. A real **Buyer** login is now confirmed too: `roles: ["Buyer"]`, `emailVerified: true`, plus `phone`/`phoneCompletionRequired`/`providerQuestionnaireRequired` on `user` that weren't visible on the Admin account — a real Buyer login now routes all the way to Tourist Home for the first time. The curl used to get this included a `rememberMe` field in the request body, but it isn't part of `LoginRequest`'s documented schema (`additionalProperties: false`), so it was left out rather than added on a guess.
- **Registration** (`POST /api/auth/register/buyer` / `.../provider`) — real request and response, both confirmed live via a real Swagger UI call. `TermsPrivacyScreen` is where the call actually fires (the first point terms/privacy consent exists). Buyer's `data` decodes into `RegisterResult` (`{ userId, status, emailVerificationRequired }`); Provider's decodes into the separate `ProviderRegisterResult` (`{ userId, providerProfileId, userStatus, providerProfileStatus, emailVerificationRequired }`) — deliberately not shared with Buyer's model since the status field is named differently (`status` vs. `userStatus`). Both observed responses mean "go verify your email next" (`status`/`userStatus: "PendingVerification"`, `emailVerificationRequired: true`), so both branches proceed straight to Email Verification — no token/session is established by registration itself, and no raw-response debug dialog remains.
- **Email verification** (`POST /api/auth/verify-email`, `POST /api/auth/resend-email-verification`) — real requests; `resend`'s response is fully confirmed live (`{ sent: true }`, decodes into `ResendEmailVerificationResult`). `verify`'s *failure* envelope is confirmed live (400, `{ code: "AUTH_EMAIL_VERIFICATION_INVALID", message: "Invalid verification code." }`), but its *success* `data` hasn't actually been observed yet (no real code tried) — `AuthRepository.verifyEmail` deliberately leaves it untyped, same as `registerProvider` before its response was confirmed; the UI only needs success/failure, not any field inside `data`. `EmailVerificationScreen` now has a real code-entry field wired to `verifyEmail` and a real "Resend" button wired to `resendEmailVerification`; the old "Продолжи (привремено)" stand-in button is gone.
- **Forgot/reset password** (`POST /api/auth/forgot-password`, `POST /api/auth/reset-password`) — real requests, neither response confirmed live yet (both untyped in `AuthRepository`, same pattern as `verifyEmail`'s unconfirmed success case — the UI only needs success/failure). `ForgotPasswordScreen`'s "Send code" now calls `forgotPassword` for real and opens the new `ResetPasswordScreen` (code + new password + confirm, client-side-only match check) on success, which calls `resetPassword` and returns to Login. `ResetPasswordScreen` was built from `ForgotPasswordScreen`'s composition; the Figma frame "04b – Reset Password" was drawn from it afterwards.
- **Token refresh** (`POST /api/auth/refresh`) — real request and response, both confirmed live. Response decodes into `LoginResponseData` directly — it's exactly the same shape as login's. **Confirmed live: the backend rotates the refresh token on every use** (the response's `refreshToken` was a different value from the one sent in the request), so `AuthRepository.refreshToken`/`SessionController.attemptTokenRefresh` were deliberately left as a no-op until this was confirmed — calling it without being able to persist the new refresh token would have silently broken the session for real. `SessionController.attemptTokenRefresh` is registered with `ApiClient` as its 401 handler (a `QueuedInterceptor`, so a burst of concurrent 401s triggers exactly one refresh attempt) and now actually refreshes + retries transparently on success, or forces a local logout on any failure. Also powers `restoreSession` for free: a stored access token that's expired by the time the app restarts gets silently refreshed mid-restore rather than forcing a fresh login.
- **Current user** (`GET /api/users/me`) — confirmed live to return exactly the same `AuthUser` shape as login's `user` object; no separate model needed.
- **Logout** (`POST /api/auth/logout`) — takes `{ refreshToken }` (the request body's schema is actually shared with `/api/auth/refresh` in the OpenAPI contract — `RefreshRequest`, not a logout-specific one), no `Authorization` header (the refresh token itself identifies the session). Response is now fully confirmed live too: `{ loggedOut: true }`, decodes into `LogoutResult`. Implemented as **best-effort**: the backend call's success/failure is irrelevant to whether the local session gets cleared — it always does. Wired to Settings' "Одjава", which calls `SessionController.logout()` and disables itself while the call is in flight (to avoid a double-tap firing two concurrent logout calls), then navigates to Login regardless of backend outcome.
- **Base URL**: `ApiEnvironment.baseUrl` defaults to `https://agro.finki.net.mk`, overridable via `--dart-define=API_BASE_URL=...`.
- **Not implemented yet, on purpose**: `/api/auth/invitations/accept` (no UI/entry point anywhere in the app for it), `/api/auth/external/complete` (not even documented in the local `lib/docs/api/swagger.json` — may need a fresh pull from the live Swagger UI; also blocked on the still-UI-only Google sign-in button, which needs real OAuth SDK integration).

## Support Tickets (backend)

All in `SupportTicketsBloc` (`lib/blocs/support_tickets/`); the mock ticket data is deleted.

**Implemented:**
- **List** (`GET /api/me/tickets`), confirmed live. `SupportTicketsRequested` is sent each time My Tickets opens. The state has a `status` (initial/loading/loaded/failed) and My Tickets shows a spinner, "Couldn't load your tickets" with "Try again", or "You don't have any tickets yet". A reload drops the old list straight away (it may belong to a previous account), and a late response from an older request is ignored. Newest ticket first.
- **Details** (`GET /api/me/tickets/{id}`), response confirmed live. `SupportTicketDetailsRequested(id)` is sent each time Ticket Details opens; results are kept per id (`detailsFor(id)`, `detailsStatusFor(id)`). The ticket from the list shows straight away while the details load, and a failed reload keeps what's shown. A 404 shows the Not Found screen. Tickets created on this device aren't requested (the backend doesn't know them).
- **Ticket Details screen** (`lib/screens/ticket_details_screen/`, route `/tickets/:ticketId`, `AppRoutes.ticket(id)`). **Not a Figma screen**: the summary card matches the My Tickets card (number, status pill, title, created date, last updated), and category/title/description are read-only boxes styled like the New Ticket fields. Image attachments show as a preview, other files as a file-name row; the section is hidden when there are none.
- **`SupportTicket` model**: `fromJson`, the backend's `ticketNumber` as `number`, a new `closed` status (`TicketStatus.fromApi` maps `Open`/`InProgress`/`Resolved`/`Closed`), and `attachments` is now a list. The response has no "last changed" time, so `updatedAt` is the latest of created, closed and message times. `categoryLabel` translates the backend type (`Booking` → Reservations, `Listing`, `Payment`, `Account`/`Profile`, `Other`).
- **`SupportAttachment`**: gained `url` and `fromJson`; `localPath` is now optional (empty for a backend file).
- New strings in all 3 languages: `ticketStatusClosed`, `ticketsLoadFailed`, `ticketsEmpty`, `ticketDetailsTitle`, `ticketDetailsLoadFailed`, `ticketCreatedLabel`, `ticketAttachmentLabel`.
- Screen catalog entry "Ticket Details" (opens the first ticket, creating a local one if the list is empty), so the all-languages overflow test covers it. Bloc tests in `test/blocs_test.dart` cover list loading, parsing, failures, details, 404, failed reload, and local tickets.

**Still to do:**
- **Create a ticket on the backend (`POST /api/me/tickets`).** Body: `type`, `priority`, `subject`, `description`, optional `linkedBookingId`/`linkedListingId`/`linkedPaymentTransactionId`/`linkedReviewId`/`linkedConversationId`, `attachmentMediaAssetIds`, `turnstileToken`. A Swagger test returned 404 `MEDIA_NOT_FOUND` only because it sent Swagger's placeholder GUID; it needs to be retried with the linked ids `null` and `attachmentMediaAssetIds: []`. Open questions:
  - The allowed `type` and `priority` values. Seen so far: types `Booking`, `Payment`, `Technical`, `Other`; priorities `High`, `Normal`. New Ticket's categories (Reservations/Listings/Payment/Profile/Other) need mapping to real types, and the form has no priority field.
  - Whether `turnstileToken` is checked (auth requests don't send one today).
  - Attachments need an upload endpoint that returns a media asset id first; none found yet.
  - Until this is done, a ticket created in the app disappears the next time My Tickets loads.
- **Attachment JSON shape is a guess.** No ticket with an attachment has been seen yet; `SupportAttachment.fromJson` reads `publicUrl`/`url`, `originalFileName`/`fileName`, `contentType`/`mimeType`, `sizeBytes`/`fileSizeBytes`. Check it against a real response.
- **Unknown ticket types show as the raw English word** (e.g. `Technical`) until the full list of types is known.
- **Not shown on Ticket Details:** the `messages` thread (replies from support), priority, assigned moderator and resolution note. A message thread with a reply box is the natural next step (needs the send-message endpoint).
- Not yet tested on a device against the real backend (Android/Windows; web is blocked by CORS).

## Notifications (backend)

In `NotificationsBloc` (`lib/blocs/notifications/`); the mock data is deleted.

**Implemented:**
- `GET /api/me/notifications`, response confirmed live. `NotificationsRequested` is sent each time Notifications opens; the state has a `status` (initial/loading/loaded/failed), and the screen shows a spinner, "Couldn't load your notifications" with "Try again", or "You don't have any notifications". Newest first; a reload drops the old list (may belong to a previous account) and late responses from older requests are ignored.
- `NotificationItem.fromJson`: `body` → `message`, `createdAtUtc` → `timestamp`, read = `readAtUtc` is set. Also keeps `type` and `linkUrl`. Notifications with `dismissedAtUtc` set are left out.
- **Unread count** — `GET /api/me/notifications/unread-count`, response confirmed live (`data: { count }`). `UnreadNotificationsCountRequested` is sent right after the list each time Notifications opens, and the "N unread notifications" subtitle uses it (`serverUnreadCount`). If it fails, the subtitle counts the unread ones in the loaded list instead. Reading a notification lowers it by one, and a list reload clears it (may belong to a previous account).
- **Mark as read** — `POST /api/me/notifications/{id}/read` (id in the path, no body), response confirmed live: the updated notification with `readAtUtc` set. Tapping an unread notification shows it read straight away, then sends the request; on success the backend's copy replaces it, on failure it shows as unread again (and the count goes back up). Already-read notifications aren't sent again.
- **Mark all as read** — `POST /api/me/notifications/read-all` (no parameters, no body), response confirmed live: `data: { count }`, how many it marked (not needed by the app). A "Mark all as read" text link sits above the list while any notification is unread — **not in the Figma design**, styled like the app's other text links. It shows everything read straight away; on failure the ones that were unread show as unread again and the count is restored. New string `notificationsMarkAllRead` in all 3 languages.
- Strings `notificationsLoadFailed` and `notificationsEmpty` in all 3 languages; bloc tests in `test/blocs_test.dart`.

**Also implemented (2026-12-13)** (responses not seen yet):
- **Dismiss** — `DELETE /api/me/notifications/{id}`; the website calls it "archive" (`archiveNotification`), so it's a dismiss: the notification comes back with `dismissedAtUtc` set and the app already leaves those out. **Done 2026-12-13:** swipe a card left (red background with a bin icon; not in Figma) → `NotificationDismissed`: it's gone straight away (and the unread count drops if it was unread), and if the backend refuses it's put back where it was. The response hasn't been seen yet; the app doesn't use it.
- **Opening `linkUrl`** — `notificationTarget` in `notifications_screen.dart`: ticket notifications open that ticket (or My Tickets); a Tourist's booking ones open that booking's Reservation Details when the link has the id (`/bookings/{id}`, done 2026-12-13), otherwise Reservations; a Provider's open the Dashboard.
- **Email notification settings** — `NotificationPreferencesBloc` (`lib/blocs/notification_preferences/`), done 2026-12-13. `GET /api/me/notification-preferences` returns one entry per type (`Booking`, `Chat`, `Payment`, `Review`, `Helpdesk`, `Account`, `System`, `Moderation`, `Listing`, `Marketing`) with `emailEnabled`; `PUT` with `{ preferences: [...] }` saves them. Shape taken from the website, not yet seen from the app. The backend has no switch for in-app notifications, so Settings' single "Известувања" switch (Figma) turns **email** on/off for every type: on while any type is emailed, faded and inactive until the settings load (or if loading fails). A failed save puts the switch back and shows "Your notification settings weren't saved". A per-type list like the website's would need a design.

**Still to do:**
- Check the dismiss and notification-preferences responses from the app; a per-type email settings list (needs a design).
- Not yet tested on a device against the real backend.

## Chat (backend)

In `ChatBloc` (`lib/blocs/chat/`); the mock conversations are deleted.

**Implemented:**
- **Conversation list** — `GET /api/chat/conversations` (no parameters; both roles), response confirmed live. `ChatConversationsRequested` is sent when the Tourist/Provider tabs open (so the Messages badge has a count) and each time the chat list opens. The state has a `status` (initial/loading/loaded/failed); the chat list shows a spinner, "Couldn't load your messages" with "Try again", or "You don't have any conversations yet". Newest message first; a reload drops the old list (may belong to a previous account) and late responses from older requests are ignored.
- **`ChatConversation` model** rebuilt around the response: buyer/provider names, `buyerUserId`, `title` (shown under the name), `status` (`Open`/`Closed`/`Blocked`), `startedAtUtc`, `lastMessageBody`/`lastMessageAtUtc` (the row's preview and time) and the backend's `unreadCount` (the row badge and the nav badge). The name shown is the other person's: `participantNameFor(myUserId)` gives the Provider's name when the signed-in user is the conversation's Buyer, otherwise the Buyer's. Initials come from that name.
- **Messages** — `GET /api/chat/conversations/{id}`, response confirmed live: the conversation plus `messages: { items, page, pageSize, totalCount, totalPages }`, items newest first (shown oldest first). `ChatConversationDetailsRequested` is sent each time a thread opens; results are kept per conversation (`detailsFor(id)`, `detailsStatusFor(id)`). The header shows straight away from the list while messages load; the thread shows a spinner, "Couldn't load the messages" with "Try again", or "No messages yet", and jumps to the newest message once they arrive. A failed reload keeps the messages shown; a 404 with no list entry shows Not Found.
- **Whose message:** `ChatMessage.isMineFor(myUserId)` compares `senderUserId` with the signed-in user's id (right/green bubble when it matches). Messages with `deletedAtUtc` set show as "This message was deleted" in italics. `senderRole`, `senderDisplayName`, `mediaAssetIds` and the flag fields are read from the response but not used yet.
- Chat Thread opened directly (e.g. `/messages/:id`) loads the list and the messages, and shows a spinner until one of them finds the conversation.
- The live Swagger has an optional `messageId` **query** parameter on this endpoint (the local `lib/docs/api/swagger.json` is out of date and doesn't show it). It isn't sent; what it does is unknown (probably paging from a given message).
- Strings `chatLoadFailed`, `chatEmpty`, `chatMessagesLoadFailed`, `chatNoMessages` and `chatMessageDeleted` in all 3 languages; bloc tests for the list and the messages; the fake test backend answers `/api/chat/conversations` and `/api/chat/conversations/conv-1`, and the "Chat Thread" screen catalog entry loads the list and opens the first conversation.
- **Test setup fix:** `test/flutter_test_config.dart` now uses `FlutterSecureStorage.setMockInitialValues({})`. Without it, any signed-in request in a widget test waited forever for the keychain, and since the auth interceptor is queued, every request behind it waited too (Home's categories/listings never loaded once the tabs started loading conversations).

- **Sending** — `POST /api/chat/conversations/{id}/messages` with `{ body, mediaAssetIds: [], clientMessageKey }`. `clientMessageKey` is only in the live Swagger (the local `lib/docs/api/swagger.json` lacks it); the app sends a random UUID v4 per message, assumed to let the backend drop a repeated send (unconfirmed). The message shows straight away, faded while sending. On success the backend's copy replaces it if the response is a message (has `id`), otherwise it's just marked sent — **the success response hasn't been seen yet**. On failure it shows "Not sent. Tap to try again." under the bubble; a retry sends the same `clientMessageKey`. Messages still sending or failed survive a reload of the list/messages.
- **Closed/Blocked** — confirmed live: sending to them returns 400 `CHAT_CONVERSATION_NOT_ACTIVE`. The thread shows "This conversation is closed/blocked." with a lock icon instead of the input bar (not in Figma). If a send gets that error, the message is marked failed and the conversation shown as closed.
- **Mark as read** — `POST /api/chat/conversations/{id}/read` with `{ lastReadMessageId }` (the newest message that's on the backend). Tapping a conversation clears its unread count straight away; the request is sent once the thread's messages have loaded (it needs the newest id) and only if something is unread. If it fails, the count comes back. **Response not seen yet**; whether it resets `unreadCount` to 0 is unconfirmed.
- **Messages badge no longer flickers** — the chat list reloads with `ChatConversationsRequested(keepShown: true)`, which keeps the list (and badge) while loading. The tabs' load (after sign-in) still drops the old list, as it may belong to another account.
- **Starting a conversation** — tried live: `POST /api/chat/conversations` (`{ providerProfileId, initialMessage }`) returns 400 `CHAT_CONFIRMED_BOOKING_REQUIRED` ("Start the conversation from your own confirmed booking"). So "Contact the host" belongs on a confirmed reservation. Listing Details' header chat button sends `ChatConversationStartRequested(providerProfileId)` (`POST /api/chat/conversations`) when the Tourist has no confirmed booking of that listing, and the refusal now says why ("You can message the host once you have a confirmed booking with them", `CHAT_CONFIRMED_BOOKING_REQUIRED` translated).
- **Starting a conversation from a booking** — added 2026-12-14, **not yet tried live**. `BookingChatLauncher` (`lib/widgets/booking_chat_launcher.dart`) is on Reservation Details ("Пиши му на домаќинот", Tourist), on each confirmed booking on the Dashboard ("Пиши му на гостинот", host) and behind Listing Details' chat button when the Tourist has a confirmed booking of that listing. Shown only for a confirmed backend booking (`Reservation.canChat`, like the website). If the booking already has a conversation (`chatConversationId` in the booking) it opens it; otherwise it sends `ChatBookingConversationStartRequested`: `POST /api/bookings/{id}/chat` (Tourist) or `POST /api/provider/bookings/{id}/chat` (host) with `{ initialMessage: null }`, as the website does, and opens the returned conversation. A refusal shows the backend's message. Labels not in Figma.

**Still to do:**
- **Older messages** — only the first page (20, the newest) is loaded. Conversations with more need paging: find out how (`messageId` query? a `page` parameter?) and load more when scrolling up.
- **Images in messages** — `mediaAssetIds` is always empty so far; needs a media URL endpoint to show them.
- **Refresh `lib/docs/api/swagger.json`** from the live Swagger — it's missing at least the `messageId` parameter above.
- **Test send and mark as read against a real Open conversation** (blocked on backend test data, see above): check the success responses, adjust `_sentMessageFrom` if needed, check that sending the same `clientMessageKey` twice doesn't create two messages, and that `read` resets `unreadCount`.
- **Try starting a conversation from a booking live**, and refresh the booking afterwards so its `chatConversationId` is known without a reload.
- **Delete a message** — `DELETE /api/chat/conversations/{id}/messages/{messageId}`.
- `bookingContexts` (always empty so far) and `bookingId` aren't used yet — could show the booking a conversation is about.
- Not yet tested on a device against the real backend.

## Bookings and reviews (backend)

**Bookings** — in `ReservationsBloc` (`lib/blocs/reservations/`), next to the reservations still created on the device.
- **List** — `GET /api/bookings`. `MyBookingsRequested(userId)` is sent each time My Reservations opens. Bookings are kept per account (`fetchedFor`), so a different sign-in drops them. The screen shows "Couldn't load your bookings" if the request fails.
- **Details** — `GET /api/bookings/{id}`. `BookingDetailsRequested` is sent when a booking that isn't loaded yet is opened (e.g. by link). `ReservationLoader` (`lib/widgets/reservation_loader.dart`) shows a spinner, "Couldn't load this booking", or Not Found on a 404.
- **Cancel** — `POST /api/bookings/{id}/cancel` with an optional reason (sent as null when empty). The button only shows when the booking's `canSelfCancel` is true, with the deadline (`selfCancellationDeadlineUtc`). It asks for confirmation first, then reloads the booking for its new status.
- **`Reservation.fromJson`** reads `BookingDetailDto`. Statuses are matched by keyword (`ReservationStatus.fromApi`: cancel/expire/no-show → cancelled, reject/decline → rejected, …). A booking with an unknown status is skipped and printed in debug builds. Experience bookings (with a time slot) show the date and time and only the total price.
- If a booking's listing isn't loaded, its card is built from the booking's own title and address, with no photo (`listingForReservation`, `lib/core/utils/booked_listing.dart`).
- **Create** — two requests, both sent by Booking Request (`BookingCreateRequested`):
  **How the backend checks it (from the backend team):** `quoteFingerprint` is a SHA-256 hash (64 hex characters) of the quote the guest saw and accepted — items, prices, nights, total, payment method and cancellation rule. On booking, the server prices the selection again and compares hashes; if the host changed the price, terms or offer in between, it refuses with `BOOKING_QUOTE_CHANGED` and the guest must review and accept the new quote. A missing or malformed fingerprint is `BOOKING_QUOTE_REQUIRED`. The fingerprint is also part of the idempotency check: the same request sent twice with the same `Idempotency-Key` makes one booking.
  1. **Quote** — `BookingQuoteBloc` (`lib/blocs/booking_quote/`), `POST /api/itemized-listings/{slug}/quote` with `{ selections, couponCode: null }`, confirmed live (no sign-in needed). Booking Request asks for it whenever the dates or guests change, and shows it in `BookingQuoteCard` under the guests (not in Figma; built from the confirmation screen's price rows): one "price x nights" row, or each night when prices differ, the total, and the cancellation policy (name in the app's language, else English, else Macedonian; each refund tier). "Резервирај" is only enabled when the quote for the current dates and guests is on screen, and books exactly that quote. The response has the price (`totalAmount`, `currencyCode`, per-night `lines[].charges`), the cancellation policy and a `quoteFingerprint`. Nights that aren't open give 409 `BOOKING_CAPACITY_EXCEEDED`, shown as "the selected dates aren't available".
  2. **Book** — `POST /api/bookings/itemized` with `listingId`, the same `selections` (`BookingSelection.toJson`), and the shown quote's `quoteFingerprint` (without it: 400 `BOOKING_QUOTE_REQUIRED`). On `BOOKING_QUOTE_CHANGED` the screen fetches the new quote and shows it with "The price or terms changed. Check the new price and book again." (red border); the guest presses "Резервирај" again to accept it. `turnstileToken` and `couponCode` are null. It also needs an **`Idempotency-Key` header** (without it: 400 `BOOKING_IDEMPOTENCY_REQUIRED`; found in the website's `apiClient` JS, which sends it the same way). Booking Request makes a random UUID (`randomUuidV4`, `lib/core/utils/uuid.dart`, shared with chat's `clientMessageKey`) and keeps it for retries of the same quote, so a repeat can't book twice; a new quote (new fingerprint) gets a new key, since reusing a key with other data is `BOOKING_IDEMPOTENCY_CONFLICT`.
  - One selection: the accommodation item (`PublicListing.bookableItem`), `arrivalDate`/`departureDate` as `yyyy-MM-dd`, the guest count as both `participantCount` and `adultCount` (children/seniors/students 0, `experienceSlotId` null) and **`unitCount: null`** — confirmed live: `1` and `0` are refused for shared accommodation ("select one item per unit"), null works for private and shared.
  - **The booking response hasn't been seen yet**: if it's a booking it's added to the Tourist's bookings straight away; if it only has an `id`/`bookingId`, the confirmation loads it with `GET /api/bookings/{id}`; with no id at all, the app opens My Reservations. A refusal shows the error in a snackbar and the form stays filled in.
  - **Test data:** on the dev backend only `asdf-c5fd7f` (one private room) has open nights; every other accommodation has none.
- **Reservation Confirmation / Details** show a backend booking's own price (`priceAmountSnapshot`) as the total only — no service fee and no averaged "price x nights" row — and no price section if the backend sent none. Local (sample) reservations still show the old breakdown with the placeholder fee.
- **Booking photos:** a booking only has its listing's id, and listings can only be fetched by slug, so My Reservations finds missing listings in `GET /api/listings` (pages of 100, at most 5, once per listing per app run: `BookedListingsRequested`) and uses their cover image. Every booking photo (My Reservations card, Booking Request, Confirmation/Details, Leave Review) goes through `ProviderListingPhoto`: the backend image, else a photo picked on this device, else the placeholder. A listing that's no longer published keeps the placeholder.
- **Still to do:** check the booking response.
- **Open nights** — `GET /api/itemized-listings/{slug}/availability` (public), confirmed live: `{ listingId, nights: [{ id, listingItemId, date, remainingCapacity, priceAmountOverride }], slots }`. It returns every open night (date filters are ignored), with gaps. `ListingAvailabilityBloc` (`lib/blocs/listing_availability/`, not the Provider's local `AvailabilityBloc`) loads it each time Booking Request opens. The date picker then only allows check-in on an open night of the booked item (`remainingCapacity > 0`) and check-out on a later day whose nights in between are all open (`isBookableDay`/`allNightsOpen`, tested in `test/booking_open_nights_test.dart`); the last allowed day is the one after the last open night. The field can't be tapped while the nights load; with none it says "This offer has no open nights right now." If loading fails, any dates can be picked and the quote refuses closed ones. The local `AvailabilityBloc` check is no longer used on this screen. `slots` (experiences) aren't used yet.
- **Also still to do:** booking experiences (needs a time-slot picker); showing cancelled/rejected bookings.

**Listing reviews** — in `ListingReviewsBloc`. `ListingReviewsRequested` loads the first page of `GET /api/listings/{slug}/reviews` (public, no token) when a backend listing's details open. A failed request keeps whatever was shown. **The response shape is a guess:** Swagger doesn't describe it and no listing had a review to check against. `ListingReview.fromJson` accepts `rating`, `reviewText`/`comment`/`text`, `submittedAtUtc`/`createdAtUtc` and several author-name keys, and shows "Guest" when no name is sent. Reviews with no rating are left out.

**Leaving a review** — added 2026-12-14, **not yet tried live** (needs a completed booking). The rules are the website's: an itemized booking can be reviewed while one of its items has the outcome `Completed`, no `review` yet and its `reviewDeadlineUtc` hasn't passed; any other booking while it's `Completed`, not reviewed (`hasReview`/`review`) and before its deadline (`BookingFollowUp.canReview`). "Остави рецензија" on My Reservations is dimmed otherwise. Leave Review sends `BookingReviewSubmitted` to `ReservationsBloc`: `POST /api/bookings/{id}/items/{itemId}/review` with `{ rating, reviewText }` (text null when empty) for each such item, or `POST /api/bookings/{id}/review`, then fetches the booking again (`GET /api/bookings/{id}`) so it shows as reviewed. The response is a `BuyerReviewDto`; when its `status` is `PendingModeration` the thank-you screen adds "Your review will be published once a moderator has checked it." A refusal shows the backend's message. Sample reservations are still reviewed locally (`ListingReviewsBloc`).

## Provider bookings (backend)

In `ProviderBookingsBloc` (`lib/blocs/provider_bookings/`), added 2026-12-13. Paths and rules taken from the website's code (`listProviderBookings`, `confirmProviderBooking`, ...).

**Implemented:**
- **List** — `GET /api/provider/bookings`, the signed-in Provider's bookings (same `BookingDetailDto` shape as the Tourist's, read with `Reservation.fromBookingJson`; the guest's name comes from `participantSnapshot.buyerDisplayName`). `ProviderBookingsRequested(userId)` is sent each time the Dashboard opens; bookings are kept per account. Confirmed live on a phone with the host account "Local Provider".
- **Dashboard** — when someone is signed in, "Резервации кои чекаат" lists the `Pending` bookings, "Завршени резервации" the `Completed` ones, and "Резервации овој месец" counts this month's pending/confirmed/completed bookings. Spinner while loading, "Couldn't load your bookings" with "Try again", or "You have no requests waiting for confirmation" (new string `dashboardNoPendingReservations`). Without a signed-in user (tests, screen catalog) it still shows the sample reservations. A one-day booking shows as "14 декември, 10:00" instead of "14–14 декември".
- **Confirm** — `POST /api/provider/bookings/{id}/confirm` (no body). Confirmed live (200): the booking leaves the pending list. The response replaces the booking if it's a booking, otherwise its status is set to confirmed.
- **Reject** — `POST /api/provider/bookings/{id}/reject` with `{ reason }`. The backend requires a reason (`BOOKING_REJECT_REASON_REQUIRED`, found in the website's error texts, now translated), so "Одбиј" first opens a dialog (not in Figma) asking why; its "Одбиј" stays off until something is typed, "Назад" sends nothing. **Not yet tried live.**
- **Confirmed bookings** — a "Потврдени резервации" section (not in Figma) between pending and completed lists the confirmed bookings that aren't over yet, soonest first, each with "Пиши му на гостинот" (see "Chat (backend)"). Before, a confirmed booking wasn't shown anywhere.
- **The host's listings** — `ProviderListingsBloc` (`lib/blocs/provider_listings/`, replaced `ProviderListingCountsBloc` on 2026-12-14): `ProviderListingsRequested` loads `GET /api/provider/itemized-listings/page?page=1&pageSize=100&view=active` and then `view=archive` (the website's two tabs; if only the archive fails, the active ones still show). Response read as `data.page.items` (`ProviderItemizedListingSummaryDto`: id, title, status, `shortDescription`, `regionId`, `coverImageUrl`, `createdAtUtc`, `submittedForApprovalAtUtc`, `rejectionReason`, …) into `ProviderListing.fromProviderSummaryJson`. Statuses follow the website's JS (`ListingStatus.fromApi`): `Published` = active; `Draft`/`Unpublished` sent for approval (`submittedForApprovalAtUtc` set) = under review; a `Draft` with a `rejectionReason` = rejected; other `Draft` = the new "Нацрт" (draft); `Unpublished`/`Suspended`/`Archived` = archived. Used by My Offers, the Provider Profile's stat cards and the Dashboard's "Активни понуди"/"На преглед" counters ("–" until loaded). The statuses seen are printed in debug builds (`[API] Provider listing statuses: ...`). **Not yet checked live.**
- While a confirm/reject is on its way that card's buttons are faded and inactive; a refusal shows the backend's message in a snackbar and the booking stays pending.

- **Finishing a booking** — added 2026-12-13, **not yet tried live** (needs a confirmed booking whose time has passed; the Kumanovo test booking of 14 Dec qualifies from then). `BookingFollowUp` (`lib/models/booking_follow_up.dart`, attached to each backend `Reservation` as `followUp`) reads the booking's `version`, `mode`, `endUtc`, `reviewDeadlineUtc`, `providerGuestReview` and each item's `id`, `version`, `endUtc`, `outcome`, `reviewDeadlineUtc`, `providerGuestReview`. A confirmed booking whose time has passed stays under "Потврдени резервации" with "Заврши" / "Не се појави" (labels not in Figma). Each asks first ("Гостинот дојде?" / "Гостинот не се појави?", "the outcome is final"), then `ProviderBookingOutcomeRecorded`: an itemized booking gets `POST .../items/{itemId}/outcome` with `{ outcome: Completed|NoShow, expectedVersion, expectedItemVersion }` for each item still without an outcome (the booking is fetched again with `GET /api/provider/bookings/{id}` after each, for the new versions); any other booking `POST .../complete` or `.../no-show`. `MixedOutcome` (some items completed, some no-shows) now counts as completed.
- **Rating the guest** — "Оцени гостин" on a completed backend booking only shows while the backend allows it (an item `Completed` and before its review deadline, or a non-itemized booking `Completed` and before its deadline); once rated, "Гостинот е оценет" shows instead (no Figma state for it). Rate Guest sends `ProviderGuestReviewSubmitted`: `POST .../items/{itemId}/guest-review` with `{ rating, reviewText }` (text null when empty) for each ratable item, or `POST .../guest-review` for a non-itemized booking; the success screen opens once the backend has saved it, a refusal shows its message. Sample reservations are still rated locally (`GuestRatingsBloc`). Editing a rating (`PUT`) isn't used.

**Website rules** (`ke()` in `ItemizedBookingItems-*.js`): confirm only while `Pending` and before the start; reject while `Pending`; cancel while `Pending`/`Confirmed` and not paid (`POST .../cancel`, `{ reason }`); a confirmed booking can be cancelled with a refund before the start (`POST .../cancel-confirmed`, `{ reason, expectedVersion }`); complete / no-show (`POST .../complete`, `.../no-show`) only for non-itemized bookings within a day after the end; itemized bookings record an outcome per item (`POST .../items/{itemId}/outcome`, `{ outcome, expectedVersion, expectedItemVersion }`). None of these act on bookings that are part of a rural trip.

**Still to do:**
- Try finishing and rating live; cancelling (`.../cancel`, `.../cancel-confirmed`) and a details screen for a Provider's booking.
- Check My Offers live (statuses, region names, cover images); listings made with the Create Offer wizard still stay on the device.

## Recommendations (backend)

**Added 2026-12-14, not committed yet.** `RecommendationEvents` (`lib/core/network/recommendation_events.dart`) tells the backend what the signed-in Tourist opens and searches for, so it can recommend listings (`GET /api/me/recommendations`, not used by the app yet). Both are `/api/me/...` endpoints, so the screens only send them while someone is signed in.
- **Listing view** — `POST /api/me/recommendation-events/listing-view` with `{ listingId }` (`PublicListing.id`), sent when Listing Details opens and when it switches to another listing.
- **Search** — `POST /api/me/recommendation-events/search` with `{ query, categoryId, regionId, municipalityId }`, sent from Search Results. Only sent when a category, region or municipality is set: the backend counts the search text as sensitive and refuses a text-only search (400 `VALIDATION_INVALID`, "At least one non-sensitive search signal is required"). Search Results remembers the last keyword/category/region it sent, so changing only the price or dates, or switching the language, doesn't count as another search. `municipalityId` is always null (the app has no municipality filter).
- Sent in the background: nothing waits for them, and a failure is only printed in debug builds.
- Tests: `test/recommendation_events_test.dart` and the "recommendation events" group in `test/signed_in_profile_test.dart`.

**Still to do:** show the backend's recommendations (`GET /api/me/recommendations`) — Home's "recommended" listings are still just the newest ones.

## Account (GDPR) (backend)

**New (2026-12-26), not tried live yet.** `AccountBloc` (`lib/blocs/account/`) backs Settings' two privacy buttons. Paths, body and error codes come from the website's Account page (`AccountPage` / `apiClient` chunks), since Swagger needs a login.
- **Export:** a confirmation dialog, then `GET /api/users/me/personal-data/export.zip` with `responseType: bytes` (2-minute receive timeout). The file name comes from `Content-Disposition` (`filename*=` or `filename=`), cut down to a safe name; fallback `agroeco-personal-data.zip` (the website's). It's written to the temporary folder and offered through `SharePlus.instance.share`. An error body arrives as bytes too, so it's decoded and translated like any other error.
- **Delete:** `_DeleteAccountDialog` shows the website's warning, an email field (the delete button stays off until it matches the account email, case and spaces ignored) and a password field. `POST /api/users/me/delete` with `{currentPassword: <text or null>, confirmation: <email>}`. On success Settings sends `AuthLogoutRequested`, goes to Login and shows "Сметката е избришана."; on failure the dialog stays open with the reason. Hidden for Admin/Moderator/Support accounts.
- **Errors translated:** `ACCOUNT_DELETE_ACTIVE_BOOKINGS`, `ACCOUNT_DELETE_CONFIRMATION_INVALID`, `ACCOUNT_DELETE_PASSWORD_INVALID`, `ACCOUNT_DELETE_FAILED`, `ACCOUNT_DELETION_POLICY_NOT_CONFIGURED` (deletion may still be switched off on the server), `ACCOUNT_SELF_DELETE_FORBIDDEN`.
- Tests: `test/account_bloc_test.dart`, plus two Settings tests in `signed_in_profile_test.dart`.

## Header actions

**New (2026-11-16), Tourist Home only for now — style not agreed yet.** `HeaderActions` (`lib/widgets/header_actions.dart`): three round buttons (faint white circle, white 18px icon, 32px) at the top right of the green header band, above the title: My Tickets (`/tickets`), Notifications (`/notifications`, red badge with `NotificationsBloc.unreadCount`) and Settings (`/settings`). **Not in the Figma design.** They use the space above the title the 56px top padding already leaves; on phones with a tall status bar the title moves down so they sit below it. The tabs now load `GET /api/me/notifications/unread-count` when they open, so the badge has a number before Notifications is visited. These are the first real entry points to My Tickets, Notifications and Settings.

**2026-11-18 — style agreed, added to the other root screens.** `ScreenHeader` has a `showActions` flag that puts `HeaderActions` at the right end of its back-arrow row (where the language switch goes on the sign-in screens; the two can't be used together). Turned on for: Search Results, My Reservations, Profile (Tourist); Dashboard, My Offers, Calendar, Profile (both the individual and legal-entity versions) (Provider); and Messages (both roles). Left out on purpose: sign-in/sign-up screens, the screens the icons open (Settings, Notifications, My Tickets and its sub-screens), screens inside a task (Listing Details, Booking, Confirmation, Reviews, Create Offer, Rate Guest, Chat Thread) and Not Found.

## Architecture / design system

**Backend integration (`lib/core/network/`, `lib/blocs/`, `lib/models/`):**
- **`ApiClient`** (`api_client.dart`) — one shared `Dio` instance (`ApiClient.instance.dio`). Every request sends `X-Client-Type: mobile` (without it the auth endpoints use a web cookie session and return no tokens) and `Accept-Language` set to the app's current language. In debug builds it also logs requests.
- **`AuthInterceptor`** (`auth_interceptor.dart`) — a `QueuedInterceptor` that adds `Authorization: Bearer <token>` to every request, except those marked `extra: {skipAuth: true}` (login, register, refresh, public endpoints). On a 401 it refreshes the tokens once through `POST /api/auth/refresh`, using a separate Dio so the refresh can't loop into itself, then retries the request. When several requests get a 401 at once, only the first refreshes; the rest retry with the new token. If the refresh fails it clears the tokens and calls `ApiClient.onSessionExpired`, which `AppBlocProviders` points at `AuthBloc` (`AuthSessionExpired`).
- **`public_api.dart`** — `getPublicData`/`getPublicList` for public GETs (listings, categories, regions, amenities): no token sent, and a 401 doesn't trigger a refresh.
- **`ApiEnvironment`** (`api_environment.dart`) — the one place `baseUrl` is defined.
- **`ApiResponse<T>`/`PaginatedResponse<T>`/`ApiError`** (`api_response.dart`) and **`ApiException`/`ApiErrorKind`** (`api_exception.dart`) — decode the backend's envelope (`success`/`data`/`errors`/`traceId`) and its paged lists. `ApiException` is the one error type blocs catch, built with `ApiException.fromDio` or `.fromEnvelope`; `hasErrorCode(code)` checks for a specific backend code such as `AUTH_EMAIL_NOT_VERIFIED`.
- **`translateApiError`** (`api_error_translator.dart`) — the backend's error messages are always English, so the app shows its own text in the current language, picked by the error's `code` and `field`. Unknown errors fall back to a generic message. To support a new error, add its code here and its text to the `.arb` files.
- **`TokenStorage`** (`token_storage.dart`) — wraps `flutter_secure_storage` and is the only thing that touches it. Stores the access and refresh tokens; never a password.
- **`AuthBloc`** (`lib/blocs/auth/`) — every `/api/auth/*` call and `GET /api/users/me`: login, registration, email verification and resend, password reset code and reset, session restore, logout, and session expiry. `AuthState` holds the signed-in `user` plus the latest `operation` and its `status`/`error`, so each screen reacts only to its own request through a `BlocListener`. `SplashScreen` sends `AuthSessionRestoreRequested` on start. A restore that gets rejected clears the tokens, but after a network error they're kept so the next start can try again.
- **`AuthUser`** (`lib/models/auth_user.dart`) — the user from login and `GET /api/users/me`, with the fields confirmed live (including `phone`, `phoneCompletionRequired`, `providerQuestionnaireRequired`, `providerProfileStatus`). **`AuthUser.role`** maps the backend's `roles` to the app's `UserRole`: `"Provider"` → `owner`, `"Buyer"` → `buyer`, anything else (e.g. `"Admin"`) → `null`, ignoring case. Provider is checked first because real Provider accounts have `roles: ["Buyer", "Provider"]`. An account whose role is `null` is signed out again, and the user sees an "unsupported account" error.
- **`RegistrationProfile`** (`lib/models/`) — name, email, phone, display name and business name entered on Register. It travels to Terms & Privacy inside `SignUpData` (`lib/core/routing/app_routes.dart`) together with the password, as GoRouter `extra`, so the password is only ever held in memory.

**Colors and images (2026-12-26):**
- **`AppColors`** values follow the Figma variables "AgroEko Palette" / "DS Semantic Colors"; the old names were kept, with the Figma variable noted next to each changed value. `actionPrimary` (terracotta) is for the main buttons inside the app; the sign-in screens use the green `agroGreen700`.
- **`ListingImagePlaceholder`** (`lib/widgets/listing_image.dart`) — the logo (`assets/images/SplashScreen/logo.png`, the same file the website uses) on `agroGreen100`, for every listing without a photo.

**From the Rate Guest round:**
- **`lib/widgets/xfile_image.dart`** — **`Image.file`/`FileImage` (both backed by `dart:io`) hard-fail on Flutter Web** — the browser has no real filesystem. `XFileImage`/`xfileImageProvider` branch on `kIsWeb`: `Image.network`/`NetworkImage` on web (a picked file's `.path` is a `blob:` URL there), `Image.file`/`FileImage` everywhere else. Used everywhere the app renders a locally-picked image, including every new Tourist card/gallery this round.
- **`GuestRating`/`GuestRatingsBloc`** — Provider rates a guest after a completed reservation. Submitting checks "only completed" and "no duplicates" again, whatever the UI already checked.

**From this round (Tourist/Buyer flow) — new models:**
- **`ListingSearchFilter`** (`lib/models/`) — mutable search-filter draft (keyword, location, price range, dates, rating, guests — `minimumGuests` total plus `children`, `adults` derived —, categories, amenities). `children` isn't sent: the backend has no such filter. Edited by the Search Filters sheet; sent to `SearchBloc` on apply.
- **`ListingReview`** (`lib/models/`) — a guest's review of a *listing*, deliberately the opposite direction from `GuestRating` (different author, different subject). Has `reservationId` (nullable — the 2 original mock reviews predate this relationship) as the duplicate-review boundary.
- **`Reservation`** extended with `listingId` (real FK, backfilled onto mock data), `bookingReference`, `nightlyPriceAtBooking`, `serviceFee`, `totalAmount` — a price/reference *snapshot* taken at booking time, deliberately not re-derived from the listing's current price later.

**Tourist blocs** (all in `lib/blocs/`):
- **`SearchBloc`** — holds the Tourist's current search filter, so Search Results and Map View (once built) share one search. The results themselves come from `PublicListingsBloc` (`GET /api/listings`).
- **`ListingReviewsBloc`** — reviews per listing and **`ListingReviewsState.effectiveRating(listing)`**, the one rating calculation used app-wide (see "Tourist / Buyer flow" above). Submitting a review checks eligibility and duplicates again, the same way `GuestRatingsBloc` does.
- **`FavoritesBloc`** — the ids of favorited listings, on this device only. No backend sync yet.
- **`ReservationsBloc`** — the Tourist's bookings: made on the backend from Booking Request (`BookingCreateRequested`, result in `ReservationsState.create`) and loaded from it — see "Bookings and reviews (backend)". `ReservationRequested` still makes a local booking, used only for sample data and tests.

- **`ListingAvailabilityBloc`** / **`BookingQuoteBloc`** — a listing's open nights and the booking quote on Booking Request (see "Bookings and reviews (backend)").
- **Who the Tourist is** comes from the signed-in user (`AuthBloc`): My Reservations shows `ReservationsState.forGuest(user.id)`. The old `mockTouristGuestName` constant is gone.

**Provider blocs:**
- **`ProviderBookingsBloc`** / **`ProviderListingCountsBloc`** — the host's bookings and listing counts from the backend (see "Provider bookings (backend)").
- **`NotificationPreferencesBloc`** — email notification settings (see "Notifications (backend)").
- **`AccountBloc`** — personal-data export and account deletion (see "Account (GDPR) (backend)").
- Provider-side state lives in `ListingsBloc` (the Provider's own listings, still mock data) and `AvailabilityBloc` (blocked dates; booked dates are computed from reservations through `AvailabilityState.statusFor`). The Provider-side rating displays use `ListingReviewsState.effectiveRating`.

## Known gaps / not yet implemented

**Carried over from before:**
- **Some actions that change data are still local only.** See "What's left to wire to the backend" above for the full list with endpoints: the Provider's offers (Create Offer, edit, reactivate) and the availability calendar. Favorites stay on the device because the backend has no favorites endpoint.
- **"Already rated"** on the Provider Dashboard now shows "Гостинот е оценет" for backend bookings (no Figma state for it); sample reservations still just do nothing when tapped again. Tourist's "Остави рецензија" still has no "already reviewed" treatment (see below).
- **No Edit Listing screen** — blocks "Уреди"/"Уреди и поднеси повторно" on Provider Offers.
- **Choose Role screen** still has no Figma frame implemented.
- **Profile edits** — both profiles save to the backend; the Provider profile's descriptions (`translations`) and bank account have no fields in the app and are sent back unchanged. Favorites (and so the Tourist profile's "Омилени места") are kept on the device only, shared by every account on it.
- **Local-only state is lost on app restart** — local reservations, reviews, sample ratings, favorites, searches and the Provider's listings live only in memory. Only the login tokens (secure storage) and the chosen language (`shared_preferences`) survive a restart.
- Tests: bloc tests (`test/blocs_test.dart` plus one file per newer bloc, e.g. `provider_bookings_bloc_test.dart`, `booking_quote_bloc_test.dart`), the all-screens-in-every-language overflow test (`test/all_screens_localized_test.dart`), signed-in screen tests (`test/signed_in_profile_test.dart`), widget tests for the filter sheet, quote card, date picker and photos, and the Splash/Email Verification responsive-layout tests.

**New this round (Tourist/Buyer flow):**
- **Map View is only a placeholder.** `SearchResultsScreen`'s "Карта" opens `MapViewScreen`, which has the header and nothing else. Building the *real* thing (not a decorative placeholder — explicitly ruled out) needs, at minimum: (1) picking a map package (no map package is in `pubspec.yaml` today), (2) adding nullable `latitude`/`longitude` to `ProviderListing`, (3) a way to actually collect them — the Create Offer wizard's location step is still a static pin placeholder with its own pre-existing `TODO`. None of this exists yet; do not invent random coordinates to make markers render.
- **`rejected`/`cancelled` reservations don't appear on `TouristMyReservationsScreen` at all.** Not silently hidden — they're still fully present in `ReservationsBloc`'s shared state — but neither the Претстојни nor Минати tab renders them, because where they belong is a genuinely open product question, not something Figma or existing code defines. `TODO`'d at the exact filtering point.
- **No "already reviewed" visual treatment** for `TouristMyReservationsScreen`'s "Остави рецензија" — mirrors the Provider "already rated" gap exactly. The action is disabled/dimmed (reusing the existing non-bookable-category pattern from Listing Details) so it's at least not misleadingly "active", but no real badge/label design exists yet.
- ~~No Tourist identity beyond a mock constant~~ — **resolved**: reservations are matched to the signed-in user's id (`ReservationsState.forGuest`), and `mockTouristGuestName` is gone.
- **Booking reference (`RB-XXXXX`) and reservation ids are generated locally for local (sample) reservations only** — collision-checked against in-memory state, not authoritative. Backend bookings use the backend's own ids.
- **Service fee is a flat placeholder 7.5% of subtotal** (`lib/core/utils/booking_price.dart`), not a quoted business rule — used only for local (sample) reservations now; backend bookings show the backend's quoted price.
- **Date-range search** — the dates are sent with the search (`listingSearchQuery` in `public_listings_bloc.dart`); whether the backend actually leaves out listings with no open nights on those dates hasn't been checked.
- **Category filter chips in the Search Filters sheet are multi-select** — a judgment call (Figma's mockup only shows one example chip highlighted, not a stated interaction rule), not an explicit spec. Worth double-checking against the real prototype if that ever gets clarified.
- **Location/date pickers in the Search Filters sheet are custom-built**, not literal Figma "open state" reproductions (Figma only shows the closed field) — a location bottom-sheet list and Flutter's built-in `showDateRangePicker`, themed to match.

**New this round (Backend / Auth Integration):**
- **Flutter Web can't reach the real backend** — `agro.finki.net.mk` sends no CORS headers, so every request from Chrome/web fails at the browser's preflight check before it reaches the app. Backend-integration testing must happen on Android or Windows desktop until the backend adds a CORS policy for the app's web origin(s).
- **No `turnstileToken` is sent** with auth requests — the backend accepts login and registration without one so far, but there's no real Cloudflare Turnstile integration.

## Confusing / worth knowing before touching this again

Things that aren't bugs, but aren't obvious from reading the code cold either:

- **The Figma file has a second, entirely different "01–14" numbered frame set** (Splash, Choose Role, Home, Filter, Property Detail, Calendar Picker, Availability, Booking Confirmation, Messages, Profile Edit, Map View) using a completely different visual design system — different green (`#118e43` vs. the app's real `agro-forest-950`), different fonts/tokens, an MK/AL/EN language switch styled nothing like the real one. **None of the implemented app is based on these** — they're an earlier, superseded design pass. If a frame link ever resolves to one of these, it's the wrong one; the real design system is the "20–27 – Buyer ·"/equivalent Provider-numbered frames.
- **`BookingRequestScreen` has no Figma design at all.** It was built from existing app primitives (the filter sheet's date picker, the wizard's capacity stepper) because no current-design frame defines a date/guest-count input step between Listing Details and the booking confirmation. If a real frame for this ever gets designed, this screen should be reconciled against it rather than assumed correct forever.
- **`ResetPasswordScreen` now has a Figma frame**, "04b – Reset Password" (node `930:1066`, below "04 – Forgot Password"). It was drawn from this screen, which is built from `ForgotPasswordScreen`'s composition (icon/heading/fields/button), so the two match. Forgot Password's primary button links to it in the prototype.
- **Guests in the search filter are sent as a *minimum threshold* (`guests`), not an exact headcount** (the children stepper only splits that total; it isn't sent) — conceptually different from `Reservation.guestCount` (a real booking's exact number of guests), even though both render as "N гости" in different places. Don't conflate the two if extending either.
- **Villa Zdravkovski's displayed rating visibly changed from 4.8 to 5.0** the moment review-based rating aggregation shipped, with no user action involved — it already had 2 seeded reviews (5, 5) that were previously disconnected from the displayed number. This is correct (the review collection is now the one authoritative source), not a regression, but it can look like one if you're comparing screenshots before/after.
- **`ListingDetailsScreen`/`BookingRequestScreen`'s selected nav tab depends on where the user came from** (`originTabIndex`, 0 from Home / 1 from Search Results), not a fixed value. Any *new* entry point into either screen needs to explicitly pass the right origin — the default is 0, which will silently look right coming from Home and silently wrong coming from anywhere else.
- **`ChatListScreen` has no bottom nav for either role**, on purpose (pre-existing, unchanged) — it's a push-only destination. "Messages → another tab" works by using its own back button (which returns to whichever navbar-equipped screen opened it), not by tapping a tab from inside Messages itself.
- **"Оценка" (rating) vs. "Број на гости" (guest count) in the filter sheet were originally either/or in the spec, then both were confirmed needed** — the sheet keeps both as separate rows on purpose; don't "simplify" this back down to one without checking history first.
- **`lib/docs/api/swagger.json` documents request schemas only — zero response schemas, zero non-200 status codes, no role enum, no `servers` entry anywhere in the whole document.** Every response shape used in this app (login's envelope, `AuthUser`'s fields, the error envelope's `success`/`errors`/`traceId` shape) was confirmed by making a real call against the live backend and reading the actual response — never inferred from the spec. Keep doing this for every new endpoint; the spec alone isn't sufficient.
- **The hosted backend's base URL (`https://agro.finki.net.mk`) was found by inspecting the Swagger UI URL the team was given, not from `lib/docs/api/swagger.json` itself** (which has no `servers` entry) — if that host ever changes, there's nothing in the OpenAPI doc that would tell you; it has to come from whoever hosts the backend.

## Running the project

```bash
flutter pub get
flutter run          # starts on Splash, in debug builds too
flutter analyze
flutter test
```

**Testing an individual screen without walking the real flow:** the Dev Screen Launcher was removed (2026-11-21), so in the app every screen is reached through the real flow. For a quick look at every screen in every language, run `flutter test test/all_screens_localized_test.dart`, which opens each entry of `test/screen_catalog.dart` through its real route.
