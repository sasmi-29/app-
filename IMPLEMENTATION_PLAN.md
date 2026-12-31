# Tevora — Implementation Plan

## Goal

**Tevora** is a friendly, trustworthy neighbourhood sports and community hub built with Flutter for both phones and desktops. It helps residents discover local sports teams (by sport, location, and skill level), manage their account with clear validation and error feedback, and navigate easily between Discover, Teams, Schedule, Community Needs, and Profile.

## Framework & Conventions

- **Framework:** Flutter `3.50.3` / Dart `3.14.3`
- **UI Package:** `package:material_ui/material_ui.dart` (Material 3, matching the existing repository convention)
- **Persistence:** Offline-first local storage via `shared_preferences`
- **State Management:** `ChangeNotifier` providers wired cleanly with `ListenableBuilder`
- **Project Layout:** `Source-Code/lib/` organized into `core/`, `models/`, `providers/`, `routes/`, `screens/`, `services/`, `theme/`, `utils/`, and `widgets/`

## Design System (Responsive Phone & Desktop)

- **Tone:** Friendly, welcoming, trustworthy, accessible contrast
- **Palette:** Warm deep teal (`#0F766E`) primary, vibrant meadow emerald (`#10B981`) secondary, soft amber (`#D97706`) accent for skill/community highlights, crisp neutral surfaces in both light and dark modes
- **Breakpoints:**
  - Phone: `< 600px` (bottom `NavigationBar`, single-column cards)
  - Tablet: `600px–1023px` (compact `NavigationRail`, 2-column grids)
  - Desktop: `>= 1024px` (extended `NavigationRail` with brand header, 3-column grids, centered max-width containers)

## Navigation Structure

| Tab | Icon | Purpose |
| --- | --- | --- |
| Discover | `explore` | Browse neighbourhood sports teams with search, sport, location, and skill filters |
| Teams | `groups` | Manage teams the resident has joined |
| Schedule | `calendar_month` | Upcoming practices and community match overview |
| Community Needs | `volunteer_activism` | Local equipment, coaching, and volunteer requests overview |
| Profile | `person` | Account access (Sign-in, Sign-up, Sign-out), theme toggle, and profile summary |

## Data Models & Offline-First Persistence

- **`UserAccount`**: `id`, `fullName`, `email`, `neighbourhood`, `createdAt`, `passwordHash`, `salt`
- **`SportTeam`**: `id`, `name`, `sport`, `location`, `neighbourhood`, `skillLevel`, `schedule`, `captainName`, `memberCount`, `maxMembers`, `description`, `isOpenForNewPlayers`
- **`SharedPreferences` keys:**
  - Registered users list (JSON, salted SHA-256 password hash)
  - Current active session user ID
  - Joined team IDs list
  - Preferred theme mode (`system` / `light` / `dark`)

## Checkpoints (20 Checkpoints → 40 Commits)

Each checkpoint produces 2 commits: the scoped change commit + `docs(changelog): record progression for <hash>`.

1. **CP1:** Workspace scaffold, `.gitignore`, resolved `setup/AGENTS.md`
2. **CP2:** Implementation plan (`IMPLEMENTATION_PLAN.md`)
3. **CP3:** Copy & rebrand Flutter project in `Source-Code/` from `rainwater_calculator` to `tevora`
4. **CP4:** Clean Tevora `lib/` folder skeleton and compiling entry points
5. **CP5:** Design tokens (`app_colors.dart`, `app_spacing.dart`, `app_typography.dart`)
6. **CP6:** Material 3 light & dark themes (`app_theme.dart`)
7. **CP7:** Responsive layout utilities (`responsive.dart`)
8. **CP8:** Shared Tevora brand & UI widgets
9. **CP9:** Navigation destinations metadata (`app_destinations.dart`)
10. **CP10:** Adaptive `AppShell` (`NavigationBar` on phone, `NavigationRail` on tablet/desktop)
11. **CP11:** Initial `Teams`, `Schedule`, and `Community Needs` screens
12. **CP12:** `UserAccount` model, validators, and `AuthException`
13. **CP13:** Password hasher, offline-first `AuthService`, and `AuthProvider`
14. **CP14:** `SignInScreen` with validation and clear error states
15. **CP15:** `SignUpScreen` with full validation and duplicate-email handling
16. **CP16:** `ProfileScreen` with guest view, theme toggle, and `SignOut` confirmation dialog
17. **CP17:** `SportTeam` models and curated neighbourhood seed dataset
18. **CP18:** `TeamsProvider` with search, sport, skill, and location filters + local persistence
19. **CP19:** `TeamCard`, `TeamDetailSheet`, full `DiscoverScreen`, and joined teams wired to `TeamsScreen`
20. **CP20:** Comprehensive unit & widget tests, verification, and complete `README.md`

## Verification

- `flutter analyze` → 0 errors / 0 warnings
- `flutter test` → all unit and widget tests passing
- Clean Git history with two-commit progression entries in `CHANGELOG.md` pushed to `origin/main`

## Risks & Notes

- Release APK/AAB binaries remain gitignored per repository guidelines.
- Authentication is local/offline-first for this prototype (no live backend server yet).
- Keylogger logs are never read or committed.
