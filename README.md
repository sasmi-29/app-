# Tevora

> **Platform:** Android & Web / Desktop (Flutter)  
> **Package ID:** `com.example.tevora`  
> **Version:** `1.0.0`  
> **Status:** Prompts 1–25 Complete (All Checks Passing)

---

## Description

**Tevora** is a friendly, trustworthy neighbourhood sports and community hub built with Flutter for both phones and desktops.
It brings local residents together to discover nearby sports teams, view team details, create and manage teams, schedule events, track attendance, share equipment, and respond to community needs.
Every screen uses a warm Material 3 design system in both light and dark modes with responsive layouts adapting seamlessly from phones to wide desktop screens.
Navigation stays simple across five destinations: **Discover**, **Teams**, **Schedule**, **Community Needs**, and **Profile**.
Account access provides dedicated **Sign-in**, **Sign-up**, and **Sign-out** screens with clear inline validation and friendly error messages.
Clear **loading**, **empty**, **success**, and **error** states appear throughout the app alongside keyboard-friendly focus rings, screen-reader `Semantics` labels, and strong colour contrast.
Private contact details (organizer and applicant emails) are restricted to authorized users, passwords use salted SHA-256 hashes, and neighbourhood location filtering is strictly opt-in with zero upfront Android location permissions.
In-app notifications keep everyone updated on **team requests**, **event changes**, and **community updates**, with user-controlled notification preferences.

---

## Outcome

- **Responsive Design System:** Welcoming teal, emerald, and warm amber Material 3 light & dark themes built with reusable design tokens and shared widgets.
- **Simple Five-Tab Navigation:** Bottom `NavigationBar` on phones (`< 600px`), compact `NavigationRail` on tablets (`600–1023px`), and extended `NavigationRail` with brand header on desktops (`>= 1024px`).
- **Complete Account & Profile Experience:** Sign-up, sign-in, sign-out, editable resident profile (`fullName`, `neighbourhood`, `bio`), teams, upcoming events, recent activity, saved teams, followed needs, privacy summary, and theme toggle.
- **Discovery, Details & Team Management:** Search & clearable filters, full `TeamDetailPage`, validated `CreateTeamScreen`, organizer-only `EditTeamScreen`, and membership request approve/decline workflow.
- **Schedule, Events & Attendance:** Practices, games, and events with dates/times/venues, organizer create/edit/cancel-with-confirmation, interactive RSVP chips, and live `AttendanceSummaryBar`.
- **Shared Resources, Community Help & Progress:** Team equipment/supplies list, community needs posting, **Offer help** responses showing who is helping and what is needed, plus owner progress updates across `Open`, `In progress`, and `Resolved`.
- **In-App Notifications & Preferences:** Live unread counts, category filters, mark-all-read/clear-all, and toggleable notification preferences.
- **Polish, Accessibility & Privacy:** Reusable `LoadingStateView`, live-region `FeedbackBanner`, error `EmptyStateView`, WCAG AA+ contrast improvements, visible keyboard focus outlines, 44–48px touch targets, `Semantics` labels, `PrivacyGuard` contact restrictions, and opt-in neighbourhood filtering.
- **Verified Quality:** Verified with `flutter analyze` (0 issues), `flutter test` (35/35 tests passed), `flutter build web --release`, `flutter build apk --release` (`50.3 MB`), and `flutter build appbundle --release` (`49.8 MB`).

---

## Technology Used

| Category | Technology / Tool |
| --- | --- |
| **Framework & Language** | Flutter `3.50.3`, Dart `3.14.3` |
| **UI & Design** | Material 3 via `package:material_ui/material_ui.dart` (light & dark themes) |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` |
| **Local Storage** | `shared_preferences` (offline-first accounts, teams, events, RSVPs, resources, needs, saved/followed items, notifications, prefs, theme) |
| **Security & Privacy** | Pure-Dart salted SHA-256 password hasher + `PrivacyGuard` access rules |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter build web --release` |
| **Version Control** | Git & GitHub with two-commit progression changelog workflow |

---

## Key Features (Prompts 1–25)

- **Prompt 1 — Project Setup:** Rebranded `Source-Code/` to `tevora` (`com.example.tevora`), configured `.gitignore`, resolved `setup/AGENTS.md`, and documented architecture in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).
- **Prompt 2 — Friendly Responsive Design:** Design tokens (`app_colors.dart`, `app_spacing.dart`, `app_typography.dart`), Material 3 light/dark `AppTheme`, responsive breakpoints, and shared UI components.
- **Prompt 3 — Five-Tab Navigation:** Adaptive `AppShell` routing across **Discover**, **Teams**, **Schedule**, **Community Needs**, and **Profile**, preserving tab state with `IndexedStack`.
- **Prompt 4 — Account Access:** Dedicated **Sign-in**, **Sign-up**, and **Sign-out** screens with validation, `FormErrorBanner`, and salted SHA-256 local auth.
- **Prompt 5 — Team Discovery:** Responsive `DiscoverScreen` and `TeamCard` displaying each team's **sport**, **location**, and **skill level**.
- **Prompt 6 — Search & Clearable Filters:** Search teams (name, sport, venue, neighbourhood, skill, organizer), filter by sport, neighbourhood, skill level, and open spots, dismiss individual pills in `ActiveFiltersBar`, and clear all filters in one tap.
- **Prompt 7 — Team Details Page:** Full responsive `TeamDetailPage` showing description, schedule, venue, organizer, squad size, skill level, and a clear **Request membership** flow.
- **Prompt 8 — Create a Team:** Validated `CreateTeamScreen` using shared `TeamFormFields` and `TeamValidators`, persisted locally with organizer ownership.
- **Prompt 9 — Edit Team Details (Organizer Only):** `EditTeamScreen` blocks unauthorized access with an explicit access-restricted screen; `TeamsProvider.updateTeam` double-checks organizer ownership.
- **Prompt 10 — Membership Request Management:** Residents request to join and track status; authorized organizers approve or decline requests with live member count updates.
- **Prompt 11 — Build the Schedule:** `ScheduleScreen` displays upcoming practices, games, and events with clear date badges, times, venues, and type filters.
- **Prompt 12 — Manage Events:** `EventFormScreen` lets organizers create and edit team events and cancel events with a confirmation dialog.
- **Prompt 13 — Track Attendance:** Team members respond **Going**, **Maybe**, or **Can't attend**; `AttendanceSummaryBar` displays live counts and a proportional summary bar.
- **Prompt 14 — Share Team Resources:** `TeamResourcesSection` and `ResourceFormSheet` track shared team equipment and supplies with availability (`Available`, `In use`, `Needed`) and optional notes.
- **Prompt 15 — Post Community Needs:** `CommunityNeedsScreen` and `PostNeedScreen` let residents post local sports needs with category filtering and validation.
- **Prompt 16 — Offer Community Help:** Residents respond to needs and offer help via `CommunityNeedDetailPage`, clearly showing **what is needed** and **who is helping**.
- **Prompt 17 — Track Need Progress:** Need owners post progress updates and change status across **Open**, **In progress**, and **Resolved** with owner-only authorization checks.
- **Prompt 18 — Build User Profiles:** `ProfileScreen` displays a user's teams, upcoming events, recent activity, bio, and editable basic profile details via `EditProfileSheet`.
- **Prompt 19 — Save and Follow Items:** Users bookmark/save teams and follow community needs; saved and followed items appear directly in `ProfileScreen` with quick unsave/unfollow.
- **Prompt 20 — Add Notifications:** `NotificationsScreen` displays in-app alerts for **team requests**, **event changes**, and **community updates**, with unread badges, category filters, mark-all-read/clear-all, and toggleable notification preferences.
- **Prompt 21 — Add Interface States:** Reusable `LoadingStateView`, live-region `FeedbackBanner` (success, error, warning, info), and error-capable `EmptyStateView`, wired to `isLoading` / `loadError` with Retry actions across Discover, Teams, Schedule, Community Needs, and Notifications.
- **Prompt 22 — Improve Accessibility:** Strengthened WCAG AA+ contrast in `AppColors`, added visible keyboard focus borders and 44–48px minimum touch targets in `AppTheme`, wrapped shell panes in `FocusTraversalGroup`, and added `Semantics` labels and live regions across core widgets.
- **Prompt 23 — Protect User Information:** Added `PrivacyGuard` restricting organizer emails to organizers or approved members and applicant emails strictly to organizers; verified `AndroidManifest.xml` declares zero upfront location permissions; added an opt-in **Use my area** confirmation dialog and a **Privacy & permissions** card on `ProfileScreen`.
- **Prompt 24 — Test Key Features:** Added `key_features_test.dart` covering team discovery, team creation, membership requests, event responses & cancellation, community needs lifecycle, privacy visibility rules, and loading/error state widgets.
- **Prompt 25 — Final Checks:** Ran `flutter analyze` (0 issues), `flutter test` (35/35 passed), and `flutter build web --release` (succeeded cleanly); fixed a narrow-phone `4.2px` overflow in `DiscoverScreen`.

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── core/          # AppConstants & AuthException
│   │   ├── models/        # UserAccount, SportTeam, MembershipRequest, TeamEvent, TeamResource, CommunityNeed, AppNotification
│   │   ├── providers/     # AuthProvider, TeamsProvider, EventsProvider, ResourcesProvider, CommunityNeedsProvider, NotificationsProvider
│   │   ├── routes/        # AppDestinations (5 navigation tabs)
│   │   ├── screens/       # shell, discover, teams, schedule, community, profile, auth, notifications
│   │   ├── services/      # AuthService, TeamSeedData, EventSeedData
│   │   ├── theme/         # AppColors, AppSpacing, AppTypography, AppTheme
│   │   ├── utils/         # Responsive, Validators, TeamValidators, PasswordHasher, PrivacyGuard
│   │   ├── widgets/       # TevoraLogo, TeamCard, EventCard, AttendanceSummaryBar, ActiveFiltersBar, LoadingStateView, FeedbackBanner, etc.
│   │   ├── app.dart       # TevoraApp root widget
│   │   └── main.dart      # App entry point
│   ├── test/              # Unit & widget tests (35 tests across 8 suites)
│   └── pubspec.yaml       # Flutter dependencies & Tevora package metadata
├── apk/                   # Release APK/AAB drop folder (binaries gitignored)
├── assets/screenshots/    # Future development screenshots
├── .agents/               # commit-progression-changelog-builder skill
├── setup/                 # AGENTS.md, COMMIT_COMMAND.md, setup scripts
├── IMPLEMENTATION_PLAN.md # Milestone plan and architecture notes
├── CHANGELOG.md           # Full two-commit progression history
└── README.md              # Project overview and workflow guide
```

---

## How to Run Tevora

### Prerequisites
- Flutter SDK `3.50+` (Dart `3.14+`)
- Chrome (for quick desktop/web preview) or Android Studio / Android SDK (for Android builds)
- Git & Python 3 (for the progression changelog script)

### 1. Clone & Install Dependencies
```bash
git clone https://github.com/sasmi-29/app-.git
cd app-/Source-Code
flutter pub get
```

### 2. Run in Chrome (Desktop & Responsive Phone Preview)
```bash
flutter run -d chrome --web-port=8080
```

### 3. Run on an Android Emulator or Physical Device
```bash
flutter devices
flutter run
```

### 4. Run Linting, Tests, and Production Builds
```bash
# Static analysis (linting)
flutter analyze

# All unit & widget tests
flutter test

# Web release build
flutter build web --release

# Android release APK (optional — copy output to apk/tevora-1.0.0.apk; gitignored)
flutter build apk --release
```

---

## Testing & Verification

| Check | Command | Result |
| --- | --- | --- |
| Static Analysis | `flutter analyze` | **PASS** — `No issues found!` |
| Unit & Widget Tests | `flutter test` | **PASS** — `35/35 tests passed` |
| Web Release Build | `flutter build web --release` | **PASS** — `Built build\web` (Wasm dry run succeeded) |
| Android Release APK | `flutter build apk --release` | **PASS** — `apk/tevora-1.0.0.apk` (`50.3 MB`, gitignored) |
| Android App Bundle | `flutter build appbundle --release` | **PASS** — `apk/tevora-1.0.0.aab` (`49.8 MB`, gitignored) |
| Auth, Discovery & Filters | `auth_provider_test.dart`, `teams_provider_test.dart`, `validators_test.dart` | **PASS** |
| Teams, Details & Requests | `team_management_test.dart`, `widget_test.dart` | **PASS** |
| Schedule, Resources & Needs | `schedule_resources_community_test.dart` | **PASS** |
| Help, Progress, Profile, Saved & Notifications | `community_profile_notifications_test.dart` | **PASS** |
| Key Features, Privacy & UI States | `key_features_test.dart` | **PASS** |

---

## Git & Changelog Workflow

Every milestone in this repository follows the two-commit progression workflow defined in [setup/AGENTS.md](setup/AGENTS.md) and `.agents/skills/commit-progression-changelog-builder/SKILL.md`:

1. Commit the scoped change with a descriptive conventional commit message.
2. Prepend the progression entry to [CHANGELOG.md](CHANGELOG.md) using `update_changelog.py`.
3. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
4. Push both commits to `origin/main`.

Prompts 1–25 are recorded across **57 checkpoints (114 progression commits)** in [CHANGELOG.md](CHANGELOG.md).

---

## Limitations & Future Scope

- **Current Scope:** Offline-first local demo dataset and on-device accounts/teams/events/resources/needs/notifications (no live cloud backend or push notification server yet).
- **Android Binaries:** Local release artifacts `apk/tevora-1.0.0.apk` (`50.3 MB`) and `apk/tevora-1.0.0.aab` (`49.8 MB`) are built and verified locally (kept gitignored to avoid committing large binaries).
- **Future Enhancements:** Cloud sync and authentication, live team chat, push reminders before events, and photo uploads for shared equipment and community needs.
