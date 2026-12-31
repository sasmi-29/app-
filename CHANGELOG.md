# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [93966ce] - 2026-12-31 14:32:23 IST

- **Progression**: `0a8d8bf` --> `b6dae0a` --> `93966ce`
- **Old Commit Hash**: `0a8d8bf` (changelog commit: `b6dae0a`)
- **New Commit Hash**: `93966ce`
- **Timestamp (IST)**: `2026-12-31 14:32:23 IST`
- **Commit Message**: `docs(release): record verified Android APK and AAB builds in README`

### Progression Summary
Built and verified Android release APK (apk/tevora-1.0.0.apk, 50.3 MB) and App Bundle (apk/tevora-1.0.0.aab, 49.8 MB).
Kept both large release binaries gitignored per repository policy.
Updated README.md verification table and progression commit count (57 checkpoints, 114 progression commits).

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [0a8d8bf] - 2026-12-31 13:04:54 IST

- **Progression**: `9e02f63` --> `fb63e8e` --> `0a8d8bf`
- **Old Commit Hash**: `9e02f63` (changelog commit: `fb63e8e`)
- **New Commit Hash**: `0a8d8bf`
- **Timestamp (IST)**: `2026-12-31 13:04:54 IST`
- **Commit Message**: `docs(readme): convert README.md to UTF-8 for GitHub rendering`

### Progression Summary
Converted README.md from legacy UTF-16 LE BOM to UTF-8 (no BOM) so GitHub renders Markdown cleanly instead of treating it as binary.
Updated progression commit count in README.md to reflect 56 checkpoints (112 progression commits).

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [9e02f63] - 2026-12-31 13:03:24 IST

- **Progression**: `bf6bc1e` --> `8ccdf17` --> `9e02f63`
- **Old Commit Hash**: `bf6bc1e` (changelog commit: `8ccdf17`)
- **New Commit Hash**: `9e02f63`
- **Timestamp (IST)**: `2026-12-31 13:03:24 IST`
- **Commit Message**: `docs(readme): finalize tevora README with final checks and run guide`

### Progression Summary
Verified final production web build with flutter build web --release (exit code 0, MaterialIcons tree-shaken 99.0%).
Finalized README.md covering all 25 prompts, accessibility, privacy safeguards, test suite, and run instructions.
Completed 55 two-commit progression checkpoints (110 progression commits) on main.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [bf6bc1e] - 2026-12-31 12:53:00 IST

- **Progression**: `d1e5ea0` --> `a4bcb38` --> `bf6bc1e`
- **Old Commit Hash**: `d1e5ea0` (changelog commit: `a4bcb38`)
- **New Commit Hash**: `bf6bc1e`
- **Timestamp (IST)**: `2026-12-31 12:53:00 IST`
- **Commit Message**: `test(core): add key feature and privacy tests, fix narrow-phone wrap`

### Progression Summary
Added key_features_test.dart covering team discovery, creation, membership requests, event responses, community needs, privacy guards, and UI state widgets.
Fixed a 4.2px horizontal overflow on narrow phones (390px) by wrapping the Skill level / Use my area row in DiscoverScreen.
Verified flutter analyze (0 issues) and flutter test (35/35 passed).

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [d1e5ea0] - 2026-12-31 12:49:54 IST

- **Progression**: `5a7cba1` --> `076dc99` --> `d1e5ea0`
- **Old Commit Hash**: `5a7cba1` (changelog commit: `076dc99`)
- **New Commit Hash**: `d1e5ea0`
- **Timestamp (IST)**: `2026-12-31 12:49:54 IST`
- **Commit Message**: `feat(privacy): protect private emails and gate location usage`

### Progression Summary
Added PrivacyGuard restricting organizer emails to organizers or approved members and applicant emails to organizers.
Hid organizer email in TeamDetailPage until authorized and verified AndroidManifest declares zero upfront location permissions.
Added opt-in 'Use my area' consent dialog in DiscoverScreen and a Privacy & permissions card in ProfileScreen.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [5a7cba1] - 2026-12-31 12:49:10 IST

- **Progression**: `60dc83e` --> `9ce4a0c` --> `5a7cba1`
- **Old Commit Hash**: `60dc83e` (changelog commit: `9ce4a0c`)
- **New Commit Hash**: `5a7cba1`
- **Timestamp (IST)**: `2026-12-31 12:49:10 IST`
- **Commit Message**: `feat(a11y): improve contrast, keyboard focus rings, and screen-reader labels`

### Progression Summary
Strengthened light and dark secondary/status color contrast in AppColors for clearer readability.
Added visible keyboard focus outlines and 44-48px minimum touch targets in AppTheme, plus FocusTraversalGroups in AppShell.
Added Semantics labels and live regions to TevoraLogo, StatusBadge, TeamCard, AttendanceSummaryBar, and FormErrorBanner.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [60dc83e] - 2026-12-31 12:48:09 IST

- **Progression**: `112a499` --> `c97d42b` --> `60dc83e`
- **Old Commit Hash**: `112a499` (changelog commit: `c97d42b`)
- **New Commit Hash**: `60dc83e`
- **Timestamp (IST)**: `2026-12-31 12:48:09 IST`
- **Commit Message**: `feat(ui): add clear loading, empty, success, and error states`

### Progression Summary
Added reusable LoadingStateView and live-region FeedbackBanner (success, error, warning, info) widgets.
Added isLoading and loadError tracking across TeamsProvider, EventsProvider, CommunityNeedsProvider, and NotificationsProvider.
Wired loading, error-with-retry, and semantic empty states into Discover, Teams, Schedule, Community Needs, and Notifications.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [112a499] - 2026-12-31 12:28:06 IST

- **Progression**: `10ed59b` --> `711e7ad` --> `112a499`
- **Old Commit Hash**: `10ed59b` (changelog commit: `711e7ad`)
- **New Commit Hash**: `112a499`
- **Timestamp (IST)**: `2026-12-31 12:28:06 IST`
- **Commit Message**: `test(core): add prompts 16-20 tests, polish UI, complete README`

### Progression Summary
Added community_profile_notifications_test.dart covering help offers, owner updates, profile editing, saved teams, followed needs, and notification preferences.
Fixed null-aware element lints in ProfileScreen, made notification preferences sheet scrollable, and bumped TeamCard height to 296.
Verified flutter analyze (0 issues) and flutter test (29/29 passed); finalized README.md for Prompts 1-20.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [10ed59b] - 2026-12-31 12:25:12 IST

- **Progression**: `d4b7e07` --> `b17bf86` --> `10ed59b`
- **Old Commit Hash**: `d4b7e07` (changelog commit: `b17bf86`)
- **New Commit Hash**: `10ed59b`
- **Timestamp (IST)**: `2026-12-31 12:25:12 IST`
- **Commit Message**: `feat(notifications): wire live notifications and alerts button in app`

### Progression Summary
Wired NotificationsProvider into TevoraApp, ProfileScreen, ScheduleScreen, and CommunityNeedsScreen.
Connected event cancellations and community help/progress updates to live preference-gated notifications.
Added Alerts button with unread count in DiscoverScreen banner.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [d4b7e07] - 2026-12-31 12:24:39 IST

- **Progression**: `a0815d7` --> `7fdcb54` --> `d4b7e07`
- **Old Commit Hash**: `a0815d7` (changelog commit: `7fdcb54`)
- **New Commit Hash**: `d4b7e07`
- **Timestamp (IST)**: `2026-12-31 12:24:39 IST`
- **Commit Message**: `feat(profile): display teams, events, activity, and saved items`

### Progression Summary
Upgraded ProfileScreen to display user teams, upcoming events, recent activity, saved teams, and followed community needs.
Added Edit profile button launching EditProfileSheet and Alerts button launching NotificationsScreen with unread count.
Supported quick unsave/unfollow and tap-through navigation from ProfileScreen.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [a0815d7] - 2026-12-31 12:24:06 IST

- **Progression**: `8201a20` --> `fc07e56` --> `a0815d7`
- **Old Commit Hash**: `8201a20` (changelog commit: `fc07e56`)
- **New Commit Hash**: `a0815d7`
- **Timestamp (IST)**: `2026-12-31 12:24:06 IST`
- **Commit Message**: `feat(notifications): add NotificationsScreen and preferences sheet`

### Progression Summary
Built NotificationsScreen with unread count, category filters, mark-as-read/mark-all-read, and clear-all.
Added modal Notification preferences sheet allowing users to toggle Team requests, Event changes, and Community updates.
Displayed clear unread indicators and category badges on each notification card.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [8201a20] - 2026-12-31 12:23:40 IST

- **Progression**: `6c4efce` --> `d48bf06` --> `8201a20`
- **Old Commit Hash**: `6c4efce` (changelog commit: `d48bf06`)
- **New Commit Hash**: `8201a20`
- **Timestamp (IST)**: `2026-12-31 12:23:40 IST`
- **Commit Message**: `feat(notifications): add AppNotification model and provider`

### Progression Summary
Added AppNotification, NotificationCategory, and NotificationPreferences models.
Added NotificationsProvider backed by SharedPreferences with preference-gated notify(), markRead, markAllRead, clearAll, and unreadCount.
Seeded welcoming initial notifications across team requests, event changes, and community updates.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [6c4efce] - 2026-12-31 12:23:05 IST

- **Progression**: `cbeb231` --> `981aefb` --> `6c4efce`
- **Old Commit Hash**: `cbeb231` (changelog commit: `981aefb`)
- **New Commit Hash**: `6c4efce`
- **Timestamp (IST)**: `2026-12-31 12:23:05 IST`
- **Commit Message**: `feat(saved): add save-team bookmarks across discovery and details`

### Progression Summary
Added savedTeamIds persistence with isSaved, toggleSaveTeam, savedTeams, and savedCount in TeamsProvider.
Added bookmark toggle buttons to TeamCard and TeamDetailPage.
Wired save/unsave actions through DiscoverScreen and TeamsScreen.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [cbeb231] - 2026-12-31 12:22:20 IST

- **Progression**: `3c0b371` --> `d58c2cb` --> `cbeb231`
- **Old Commit Hash**: `3c0b371` (changelog commit: `d58c2cb`)
- **New Commit Hash**: `cbeb231`
- **Timestamp (IST)**: `2026-12-31 12:22:20 IST`
- **Commit Message**: `feat(profile): add bio field, updateProfile, and EditProfileSheet`

### Progression Summary
Added bio field and copyWith to UserAccount with backwards-compatible JSON serialization.
Added updateProfile persistence in AuthService and AuthProvider.
Built validated EditProfileSheet for updating name, neighbourhood, and optional short bio.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [3c0b371] - 2026-12-31 12:21:51 IST

- **Progression**: `e1e807e` --> `6bb8dc0` --> `3c0b371`
- **Old Commit Hash**: `e1e807e` (changelog commit: `6bb8dc0`)
- **New Commit Hash**: `3c0b371`
- **Timestamp (IST)**: `2026-12-31 12:21:51 IST`
- **Commit Message**: `feat(community): add need details, offer help, and progress updates UI`

### Progression Summary
Built CommunityNeedDetailPage showing what is needed, who is helping, offer-help dialog, follow toggle, progress timeline, and owner update controls.
Added optional what-is-needed summary and ownerId capture in PostNeedScreen.
Upgraded CommunityNeedsScreen cards with status badges, helper counts, follow buttons, and tap-through navigation.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [e1e807e] - 2026-12-31 12:21:13 IST

- **Progression**: `ca718de` --> `ec79926` --> `e1e807e`
- **Old Commit Hash**: `ca718de` (changelog commit: `ec79926`)
- **New Commit Hash**: `e1e807e`
- **Timestamp (IST)**: `2026-12-31 12:21:13 IST`
- **Commit Message**: `feat(community): add help offers, progress updates, and follow state`

### Progression Summary
Upgraded CommunityNeedsProvider with offerHelp, withdrawHelp, and owner-guarded updateStatus/postProgressUpdate.
Added followedNeedIds local persistence via toggleFollowNeed, isFollowing, and followedNeeds.
Seeded a sample in-progress need with a helper offer and owner update.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [ca718de] - 2026-12-31 12:20:41 IST

- **Progression**: `9114239` --> `81408ae` --> `ca718de`
- **Old Commit Hash**: `9114239` (changelog commit: `81408ae`)
- **New Commit Hash**: `ca718de`
- **Timestamp (IST)**: `2026-12-31 12:20:41 IST`
- **Commit Message**: `feat(community): add help offers, progress updates, and NeedStatus`

### Progression Summary
Extended CommunityNeed with NeedStatus (open, in progress, resolved), whatIsNeeded, ownerId, helpers, and updates.
Added CommunityHelpOffer and NeedProgressUpdate models with JSON serialization.
Added storage keys for saved teams, followed needs, notifications, and notification preferences.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [9114239] - 2026-12-31 12:09:45 IST

- **Progression**: `9925428` --> `58e0447` --> `9114239`
- **Old Commit Hash**: `9925428` (changelog commit: `58e0447`)
- **New Commit Hash**: `9114239`
- **Timestamp (IST)**: `2026-12-31 12:09:45 IST`
- **Commit Message**: `test(core): add prompts 11-15 tests and update README`

### Progression Summary
Added schedule_resources_community_test.dart covering EventsProvider (create/edit/cancel/RSVP/auth guards), ResourcesProvider, CommunityNeedsProvider, PostNeedScreen validation, and ScheduleScreen display.
Verified with flutter analyze (0 issues) and flutter test (23/23 tests passed).
Updated README.md with complete Prompts 1-15 feature summary and verification table.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [9925428] - 2026-12-31 12:07:52 IST

- **Progression**: `dafc31b` --> `fae04dc` --> `9925428`
- **Old Commit Hash**: `dafc31b` (changelog commit: `fae04dc`)
- **New Commit Hash**: `9925428`
- **Timestamp (IST)**: `2026-12-31 12:07:52 IST`
- **Commit Message**: `feat(community): add PostNeedScreen and category filtering`

### Progression Summary
Built PostNeedScreen validating title, category (Equipment, Volunteers, Venues, Coaching, Other), location, and description.
Upgraded CommunityNeedsScreen with category filter chips, open/fulfilled status toggle, and Post a need workflow.
Wired CommunityNeedsProvider persistence inside TevoraApp.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [dafc31b] - 2026-12-31 12:07:14 IST

- **Progression**: `9623a5c` --> `b977ea2` --> `dafc31b`
- **Old Commit Hash**: `9623a5c` (changelog commit: `b977ea2`)
- **New Commit Hash**: `dafc31b`
- **Timestamp (IST)**: `2026-12-31 12:07:14 IST`
- **Commit Message**: `feat(community): add CommunityNeed model and CommunityNeedsProvider`

### Progression Summary
Added CommunityNeed model and NeedCategory enum (equipment, volunteers, venues, coaching, other).
Added CommunityNeedsProvider backed by SharedPreferences with seed local requests, category filtering, posting, and resolved status toggling.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [9623a5c] - 2026-12-31 12:06:43 IST

- **Progression**: `b9a3c7b` --> `f98bfb8` --> `9623a5c`
- **Old Commit Hash**: `b9a3c7b` (changelog commit: `f98bfb8`)
- **New Commit Hash**: `9623a5c`
- **Timestamp (IST)**: `2026-12-31 12:06:43 IST`
- **Commit Message**: `feat(resources): add shared team equipment UI and wire to team pages`

### Progression Summary
Added ResourceFormSheet and TeamResourcesSection showing shared items, details, availability badges, and optional notes.
Supported adding items, updating availability (available, in use, needed), and removing items.
Wired ResourcesProvider into TeamDetailPage, DiscoverScreen, TeamsScreen, and TevoraApp.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [b9a3c7b] - 2026-12-31 12:05:55 IST

- **Progression**: `db34bcc` --> `e51bea5` --> `b9a3c7b`
- **Old Commit Hash**: `db34bcc` (changelog commit: `e51bea5`)
- **New Commit Hash**: `b9a3c7b`
- **Timestamp (IST)**: `2026-12-31 12:05:55 IST`
- **Commit Message**: `feat(resources): add TeamResource model and ResourcesProvider`

### Progression Summary
Added TeamResource and ResourceAvailability models (available, in use, needed) with JSON serialization.
Added ResourcesProvider backed by SharedPreferences with seed equipment/supplies across teams.
Supported adding resources, toggling availability, and removing shared items.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [db34bcc] - 2026-12-31 12:05:22 IST

- **Progression**: `a025791` --> `2535d7f` --> `db34bcc`
- **Old Commit Hash**: `a025791` (changelog commit: `2535d7f`)
- **New Commit Hash**: `db34bcc`
- **Timestamp (IST)**: `2026-12-31 12:05:22 IST`
- **Commit Message**: `feat(schedule): wire events, filters, RSVP, and cancellation into app`

### Progression Summary
Upgraded ScheduleScreen with event type filter chips, cancelled toggle, New event action, and live RSVP responses.
Wired organizer edit and cancel-with-confirmation dialogs directly into ScheduleScreen.
Connected EventsProvider persistence inside TevoraApp.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [a025791] - 2026-12-31 12:04:47 IST

- **Progression**: `7cd4ce7` --> `818bf38` --> `a025791`
- **Old Commit Hash**: `7cd4ce7` (changelog commit: `818bf38`)
- **New Commit Hash**: `a025791`
- **Timestamp (IST)**: `2026-12-31 12:04:47 IST`
- **Commit Message**: `feat(schedule): add EventFormScreen with edit and cancel confirmation`

### Progression Summary
Built EventFormScreen allowing organizers to create and edit practices, games, and events with date picker and validation.
Enforced organizer-only access checks for editing and cancelling events.
Added a confirmation dialog before marking an event as Cancelled.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [7cd4ce7] - 2026-12-31 12:04:19 IST

- **Progression**: `2733122` --> `666993e` --> `7cd4ce7`
- **Old Commit Hash**: `2733122` (changelog commit: `666993e`)
- **New Commit Hash**: `7cd4ce7`
- **Timestamp (IST)**: `2026-12-31 12:04:19 IST`
- **Commit Message**: `feat(schedule): add EventCard and AttendanceSummaryBar widgets`

### Progression Summary
Added AttendanceSummaryBar displaying Going, Maybe, and Can't attend counts with a proportional bar.
Built EventCard displaying clear dates, times, venues, event types, cancelled states, and interactive RSVP ChoiceChips.
Included organizer-only Edit event and Cancel event actions.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [2733122] - 2026-12-31 12:03:51 IST

- **Progression**: `a6389df` --> `d8d7668` --> `2733122`
- **Old Commit Hash**: `a6389df` (changelog commit: `d8d7668`)
- **New Commit Hash**: `2733122`
- **Timestamp (IST)**: `2026-12-31 12:03:51 IST`
- **Commit Message**: `feat(schedule): implement EventsProvider with RSVP and organizer guards`

### Progression Summary
Added EventsProvider persisting events and RSVP attendance in SharedPreferences.
Enforced organizer authorization on createEvent, updateEvent, and cancelEvent.
Added respondToEvent and attendanceSummary helpers for Going, Maybe, and Can't attend tracking.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [a6389df] - 2026-12-31 12:03:25 IST

- **Progression**: `6676cd0` --> `e984564` --> `a6389df`
- **Old Commit Hash**: `6676cd0` (changelog commit: `e984564`)
- **New Commit Hash**: `a6389df`
- **Timestamp (IST)**: `2026-12-31 12:03:25 IST`
- **Commit Message**: `feat(schedule): add TeamEvent model, attendance types, and seed data`

### Progression Summary
Added TeamEvent, EventType, EventStatus, AttendanceStatus, and AttendanceSummary models with JSON serialization.
Added storage keys for events, attendance, resources, and community needs in AppConstants.
Added EventSeedData with upcoming practices, games, community events, and sample RSVP counts.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [6676cd0] - 2026-12-31 11:53:40 IST

- **Progression**: `819888d` --> `a6bd2f6` --> `6676cd0`
- **Old Commit Hash**: `819888d` (changelog commit: `a6bd2f6`)
- **New Commit Hash**: `6676cd0`
- **Timestamp (IST)**: `2026-12-31 11:53:40 IST`
- **Commit Message**: `test(teams): add prompts 6-10 tests, fix card overflow, update README`

### Progression Summary
Added team_management_test.dart and widget tests covering clearable filters, TeamDetailPage, create validation, organizer-only edit restriction, and approve/decline requests.
Fixed 8px TeamCard bottom overflow by increasing grid card extent from 256 to 282.
Verified with flutter analyze (0 issues) and flutter test (18/18 passed); updated README.md for Prompts 1-10.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [819888d] - 2026-12-31 11:50:41 IST

- **Progression**: `330497b` --> `990ae4d` --> `819888d`
- **Old Commit Hash**: `330497b` (changelog commit: `990ae4d`)
- **New Commit Hash**: `819888d`
- **Timestamp (IST)**: `2026-12-31 11:50:41 IST`
- **Commit Message**: `feat(requests): wire organizer approve/decline and full team management`

### Progression Summary
Added MembershipRequestsSection allowing organizers to approve or decline resident membership requests.
Wired TeamDetailPage, CreateTeamScreen, and EditTeamScreen into DiscoverScreen, TeamsScreen, and TevoraApp.
Removed superseded TeamDetailSheet and added resident request status tracking inside TeamsScreen.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [330497b] - 2026-12-31 11:49:59 IST

- **Progression**: `200dda4` --> `54e63a1` --> `330497b`
- **Old Commit Hash**: `200dda4` (changelog commit: `54e63a1`)
- **New Commit Hash**: `330497b`
- **Timestamp (IST)**: `2026-12-31 11:49:59 IST`
- **Commit Message**: `feat(teams): add organizer-only EditTeamScreen with access guard`

### Progression Summary
Built EditTeamScreen allowing authorized team organizers to update team details with validation.
Blocked unauthorized viewers from reading or editing team management fields with an explicit access-restricted view.
Enforced organizer checks again on save via TeamsProvider.updateTeam.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [200dda4] - 2026-12-31 11:49:29 IST

- **Progression**: `d896251` --> `6b76e17` --> `200dda4`
- **Old Commit Hash**: `d896251` (changelog commit: `6b76e17`)
- **New Commit Hash**: `200dda4`
- **Timestamp (IST)**: `2026-12-31 11:49:29 IST`
- **Commit Message**: `feat(teams): add CreateTeamScreen with required field validation`

### Progression Summary
Built responsive CreateTeamScreen for name, sport, neighbourhood, venue, schedule, max players, and description.
Pre-filled neighbourhood from the signed-in user and gated team creation behind sign-in.
Validated required fields and persisted newly created teams locally with organizer ownership.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [d896251] - 2026-12-31 11:49:04 IST

- **Progression**: `0db2c44` --> `8ad7154` --> `d896251`
- **Old Commit Hash**: `0db2c44` (changelog commit: `8ad7154`)
- **New Commit Hash**: `d896251`
- **Timestamp (IST)**: `2026-12-31 11:49:04 IST`
- **Commit Message**: `feat(teams): add TeamValidators and reusable TeamFormFields widget`

### Progression Summary
Added TeamValidators for required name, neighbourhood, venue, schedule, description, and max player rules.
Built reusable TeamFormFields widget shared by Create Team and Edit Team screens.
Included sport/skill dropdowns and open-for-new-players toggle.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [0db2c44] - 2026-12-31 11:48:36 IST

- **Progression**: `defbe1e` --> `866be8a` --> `0db2c44`
- **Old Commit Hash**: `defbe1e` (changelog commit: `866be8a`)
- **New Commit Hash**: `0db2c44`
- **Timestamp (IST)**: `2026-12-31 11:48:36 IST`
- **Commit Message**: `feat(discover): create responsive team details page with request flow`

### Progression Summary
Built full TeamDetailPage displaying description, schedule, venue, organizer, squad size, and skill level.
Added clear membership request flow with optional intro message dialog, status states (pending/approved/declined), and withdraw/reapply actions.
Included organizer hooks for editing team details and reviewing incoming requests.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [defbe1e] - 2026-12-31 11:47:58 IST

- **Progression**: `a8245da` --> `3640d51` --> `defbe1e`
- **Old Commit Hash**: `a8245da` (changelog commit: `3640d51`)
- **New Commit Hash**: `defbe1e`
- **Timestamp (IST)**: `2026-12-31 11:47:58 IST`
- **Commit Message**: `feat(requests): persist teams and organizer-guarded membership requests`

### Progression Summary
Added local persistence for custom created teams, edited team overrides, and membership requests.
Added createTeam and organizer-guarded updateTeam methods to TeamsProvider.
Added requestMembership, cancelRequest, approveRequest, and declineRequest with strict organizer authorization checks.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [a8245da] - 2026-12-31 11:47:20 IST

- **Progression**: `e28725c` --> `4d20057` --> `a8245da`
- **Old Commit Hash**: `e28725c` (changelog commit: `4d20057`)
- **New Commit Hash**: `a8245da`
- **Timestamp (IST)**: `2026-12-31 11:47:20 IST`
- **Commit Message**: `feat(requests): add MembershipRequest model and status enum`

### Progression Summary
Added RequestStatus enum (pending, approved, declined) and MembershipRequest model.
Included copyWith, convenience status getters, and JSON serialization for local persistence.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [e28725c] - 2026-12-31 11:46:56 IST

- **Progression**: `af8ccfc` --> `8789e32` --> `e28725c`
- **Old Commit Hash**: `af8ccfc` (changelog commit: `8789e32`)
- **New Commit Hash**: `e28725c`
- **Timestamp (IST)**: `2026-12-31 11:46:56 IST`
- **Commit Message**: `feat(discover): add active filter pills and clear all filters bar`

### Progression Summary
Added ActiveFiltersBar showing dismissible chips for search, sport, neighbourhood, skill level, and open-spots filters.
Added Clear all filters action and active filter count summary in DiscoverScreen.
Renamed location selector label to Neighbourhood for clear alignment with resident browsing.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [af8ccfc] - 2026-12-31 11:46:34 IST

- **Progression**: `245133b` --> `12e6829` --> `af8ccfc`
- **Old Commit Hash**: `245133b` (changelog commit: `12e6829`)
- **New Commit Hash**: `af8ccfc`
- **Timestamp (IST)**: `2026-12-31 11:46:34 IST`
- **Commit Message**: `feat(discover): add organizer fields, serialization, and filter counts`

### Progression Summary
Extended SportTeam with organizerId, organizerEmail, isOrganizedBy(), copyWith, and JSON serialization.
Added storage keys for custom teams, team overrides, and membership requests in AppConstants.
Enhanced TeamsProvider with organizer search matching, teamById(), and activeFilterCount.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [245133b] - 2026-12-31 11:33:32 IST

- **Progression**: `662f454` --> `22ba551` --> `245133b`
- **Old Commit Hash**: `662f454` (changelog commit: `22ba551`)
- **New Commit Hash**: `245133b`
- **Timestamp (IST)**: `2026-12-31 11:33:32 IST`
- **Commit Message**: `test(core): add unit/widget tests and complete tevora README`

### Progression Summary
Added unit tests for Validators, AuthProvider, and TeamsProvider plus phone/desktop widget tests covering navigation, discovery, and sign-in validation.
Verified with flutter analyze (0 issues) and flutter test (11/11 tests passed).
Updated root README.md with complete Tevora overview, features for Prompts 1-5, architecture, setup commands, and Git/changelog workflow.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [662f454] - 2026-12-31 11:31:04 IST

- **Progression**: `b5b4e92` --> `25a6dae` --> `662f454`
- **Old Commit Hash**: `b5b4e92` (changelog commit: `25a6dae`)
- **New Commit Hash**: `662f454`
- **Timestamp (IST)**: `2026-12-31 11:31:04 IST`
- **Commit Message**: `feat(discover): build responsive team discovery page and detail sheet`

### Progression Summary
Created TeamCard displaying sport, location, skill level, schedule, open spots, and join/waitlist actions.
Added TeamDetailSheet and responsive DiscoverScreen with search, location dropdown, sport chips, and skill level filters.
Wired TeamsProvider into TeamsScreen and ProfileScreen so joined teams update live across tabs.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [b5b4e92] - 2026-12-31 11:30:25 IST

- **Progression**: `760db92` --> `bc1af3f` --> `b5b4e92`
- **Old Commit Hash**: `760db92` (changelog commit: `bc1af3f`)
- **New Commit Hash**: `b5b4e92`
- **Timestamp (IST)**: `2026-12-31 11:30:25 IST`
- **Commit Message**: `feat(discover): implement TeamsProvider filtering and local joins`

### Progression Summary
Added TeamsProvider (ChangeNotifier) supporting search, sport, skill level, location, and open-spots filters.
Persisted joined team IDs locally in SharedPreferences so selections survive restarts.
Exposed clearFilters, availableLocations, filteredTeams, and joinedTeams getters.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [760db92] - 2026-12-31 11:29:59 IST

- **Progression**: `8687b98` --> `ab3a033` --> `760db92`
- **Old Commit Hash**: `8687b98` (changelog commit: `ab3a033`)
- **New Commit Hash**: `760db92`
- **Timestamp (IST)**: `2026-12-31 11:29:59 IST`
- **Commit Message**: `feat(discover): add SportTeam model and neighbourhood seed data`

### Progression Summary
Added SportTeam, SkillLevel, and SportCategory models with icons, labels, and spotsLeft helper.
Added TeamSeedData with 10 realistic neighbourhood teams across 8 sports, varied locations, and skill levels.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [8687b98] - 2026-12-31 11:29:36 IST

- **Progression**: `19879f8` --> `214ee61` --> `8687b98`
- **Old Commit Hash**: `19879f8` (changelog commit: `214ee61`)
- **New Commit Hash**: `8687b98`
- **Timestamp (IST)**: `2026-12-31 11:29:36 IST`
- **Commit Message**: `feat(auth): add sign-out screen, profile access, and theme switcher`

### Progression Summary
Added dedicated SignOutScreen confirming session sign-out with clear error handling.
Built ProfileScreen supporting guest access, signed-in resident summary, and System/Light/Dark appearance switcher.
Wired AuthProvider session restore and persistent theme preference into TevoraApp.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [19879f8] - 2026-12-31 11:29:08 IST

- **Progression**: `40a6240` --> `f8ae311` --> `19879f8`
- **Old Commit Hash**: `40a6240` (changelog commit: `f8ae311`)
- **New Commit Hash**: `19879f8`
- **Timestamp (IST)**: `2026-12-31 11:29:08 IST`
- **Commit Message**: `feat(auth): add sign-up screen with field validation and error states`

### Progression Summary
Built responsive SignUpScreen collecting name, email, neighbourhood, password, and confirmation.
Added live inline validation after first submit, password strength hints, and visibility toggles.
Integrated FormErrorBanner for duplicate-email and local storage failure messages.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [40a6240] - 2026-12-31 11:28:46 IST

- **Progression**: `6dc9797` --> `bbe3141` --> `40a6240`
- **Old Commit Hash**: `6dc9797` (changelog commit: `bbe3141`)
- **New Commit Hash**: `40a6240`
- **Timestamp (IST)**: `2026-12-31 11:28:46 IST`
- **Commit Message**: `feat(auth): add sign-in screen with validation and error banner`

### Progression Summary
Added reusable FormErrorBanner widget for clear, dismissible inline error feedback.
Built responsive SignInScreen with email/password validation, visibility toggle, and loading indicator.
Wired clear error handling and navigation to the account sign-up screen.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [6dc9797] - 2026-12-31 11:28:26 IST

- **Progression**: `3ea7b32` --> `6d1a9ea` --> `6dc9797`
- **Old Commit Hash**: `3ea7b32` (changelog commit: `6d1a9ea`)
- **New Commit Hash**: `6dc9797`
- **Timestamp (IST)**: `2026-12-31 11:28:26 IST`
- **Commit Message**: `feat(auth): implement local auth service, hasher, and provider`

### Progression Summary
Added pure-Dart salted SHA-256 PasswordHasher with constant-time verification.
Added offline-first AuthService backed by SharedPreferences for sign-up, sign-in, session restore, and sign-out.
Added AuthProvider (ChangeNotifier) exposing busy state, session state, and friendly error messages.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [3ea7b32] - 2026-12-31 11:27:53 IST

- **Progression**: `49523f9` --> `9c1ea8e` --> `3ea7b32`
- **Old Commit Hash**: `49523f9` (changelog commit: `9c1ea8e`)
- **New Commit Hash**: `3ea7b32`
- **Timestamp (IST)**: `2026-12-31 11:27:53 IST`
- **Commit Message**: `feat(auth): add user account model, validators, and auth exception`

### Progression Summary
Added AuthException for clear, field-aware authentication error messages.
Added UserAccount model with JSON serialization and avatar initials helper.
Added Validators for full name, neighbourhood, email, sign-in password, strong password, and password confirmation.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [49523f9] - 2026-12-31 11:27:25 IST

- **Progression**: `970ceee` --> `d23eb58` --> `49523f9`
- **Old Commit Hash**: `970ceee` (changelog commit: `d23eb58`)
- **New Commit Hash**: `49523f9`
- **Timestamp (IST)**: `2026-12-31 11:27:25 IST`
- **Commit Message**: `feat(nav): wire teams, schedule, and community needs views into shell`

### Progression Summary
Added responsive TeamsScreen, ScheduleScreen, and CommunityNeedsScreen with sample local content.
Wired all five destinations into TevoraApp using AppShell and IndexedStack state preservation.
Updated widget tests to verify phone NavigationBar and desktop extended NavigationRail layouts.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [970ceee] - 2026-12-31 11:26:51 IST

- **Progression**: `defe6ef` --> `cf59725` --> `970ceee`
- **Old Commit Hash**: `defe6ef` (changelog commit: `cf59725`)
- **New Commit Hash**: `970ceee`
- **Timestamp (IST)**: `2026-12-31 11:26:51 IST`
- **Commit Message**: `feat(nav): create responsive AppShell for phone and desktop`

### Progression Summary
Built adaptive AppShell switching between bottom NavigationBar on phones and NavigationRail on tablets/desktops.
Extended desktop rail displays the TevoraLogo header and full destination labels.
Used IndexedStack to preserve scroll and filter state across all five navigation tabs.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [defe6ef] - 2026-12-31 11:26:33 IST

- **Progression**: `815bc7c` --> `a7a864f` --> `defe6ef`
- **Old Commit Hash**: `815bc7c` (changelog commit: `a7a864f`)
- **New Commit Hash**: `defe6ef`
- **Timestamp (IST)**: `2026-12-31 11:26:33 IST`
- **Commit Message**: `feat(nav): define destinations for five tevora tabs`

### Progression Summary
Added TevoraTab enum and AppDestinations metadata for Discover, Teams, Schedule, Community Needs, and Profile.
Included concise phone labels (shortLabel), full desktop labels, outlined/filled icons, and tooltips.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [815bc7c] - 2026-12-31 11:26:13 IST

- **Progression**: `24b474a` --> `44ca5a0` --> `815bc7c`
- **Old Commit Hash**: `24b474a` (changelog commit: `44ca5a0`)
- **New Commit Hash**: `815bc7c`
- **Timestamp (IST)**: `2026-12-31 11:26:13 IST`
- **Commit Message**: `feat(ui): add reusable tevora brand and surface widgets`

### Progression Summary
Created TevoraLogo, SectionHeader, StatusBadge, EmptyStateView, and SurfaceCard widgets.
Built consistent light/dark tone mappings for primary, success, warning, info, error, and neutral badges.
Prepared reusable building blocks for navigation, auth, and team discovery screens.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [24b474a] - 2026-12-31 11:25:47 IST

- **Progression**: `0827169` --> `021e7d2` --> `24b474a`
- **Old Commit Hash**: `0827169` (changelog commit: `021e7d2`)
- **New Commit Hash**: `24b474a`
- **Timestamp (IST)**: `2026-12-31 11:25:47 IST`
- **Commit Message**: `feat(layout): add responsive breakpoints and container helpers`

### Progression Summary
Added Responsive utility with phone (<600px), tablet (600-1023px), and desktop (>=1024px) breakpoints.
Included adaptive grid column and page padding helpers for consistent spacing across screen sizes.
Added ResponsiveContainer to center content cleanly on wider desktop viewports.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [0827169] - 2026-12-31 11:25:18 IST

- **Progression**: `426d6ab` --> `e4f45ef` --> `0827169`
- **Old Commit Hash**: `426d6ab` (changelog commit: `e4f45ef`)
- **New Commit Hash**: `0827169`
- **Timestamp (IST)**: `2026-12-31 11:25:18 IST`
- **Commit Message**: `feat(design): build Material 3 light and dark themes for tevora`

### Progression Summary
Upgraded AppTheme with full Material 3 light and dark theme configurations using Tevora design tokens.
Styled app bars, cards, inputs, buttons, chips, navigation bar/rail, snackbars, and dialogs consistently.
Ensured strong readable contrast and welcoming rounded shapes across phone and desktop surfaces.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [426d6ab] - 2026-12-31 11:24:47 IST

- **Progression**: `2ee17f8` --> `b0c9b44` --> `426d6ab`
- **Old Commit Hash**: `2ee17f8` (changelog commit: `b0c9b44`)
- **New Commit Hash**: `426d6ab`
- **Timestamp (IST)**: `2026-12-31 11:24:47 IST`
- **Commit Message**: `feat(design): add tevora color, spacing, and typography tokens`

### Progression Summary
Added AppColors with welcoming teal, emerald, amber, and neutral light/dark tokens.
Added AppSpacing with consistent radii, page padding presets, and desktop max-width constraints.
Added AppTypography with accessible, clear hierarchy across display, title, body, and label styles.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [2ee17f8] - 2026-12-31 11:24:08 IST

- **Progression**: `527bc0a` --> `744c514` --> `2ee17f8`
- **Old Commit Hash**: `527bc0a` (changelog commit: `744c514`)
- **New Commit Hash**: `2ee17f8`
- **Timestamp (IST)**: `2026-12-31 11:24:08 IST`
- **Commit Message**: `chore(structure): replace legacy screens with tevora architecture skeleton`

### Progression Summary
Removed legacy rainwater calculator screens and created Tevora feature directories under lib/screens/.
Added AppConstants with app metadata and SharedPreferences storage keys.
Updated main.dart, app.dart (TevoraApp), and widget_test.dart; flutter analyze (0 issues) and flutter test (1/1 passed).

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [527bc0a] - 2026-12-31 11:21:10 IST

- **Progression**: `599a255` --> `22fcbec` --> `527bc0a`
- **Old Commit Hash**: `599a255` (changelog commit: `22fcbec`)
- **New Commit Hash**: `527bc0a`
- **Timestamp (IST)**: `2026-12-31 11:21:10 IST`
- **Commit Message**: `chore(flutter): set up tevora package and platform metadata`

### Progression Summary
Copied Flutter project into root Source-Code/ following existing repository conventions.
Rebranded pubspec.yaml, Android Gradle/Manifest/MainActivity, and web manifest/index from rainwater_calculator to tevora.
Resolved dependencies with flutter pub get (material_ui, shared_preferences, flutter_launcher_icons).

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [599a255] - 2026-12-31 11:20:02 IST

- **Progression**: `7e23baa` --> `5392a5b` --> `599a255`
- **Old Commit Hash**: `7e23baa` (changelog commit: `5392a5b`)
- **New Commit Hash**: `599a255`
- **Timestamp (IST)**: `2026-12-31 11:20:02 IST`
- **Commit Message**: `docs(plan): add tevora implementation plan and milestone map`

### Progression Summary
Added IMPLEMENTATION_PLAN.md covering Tevora goals, Flutter/material_ui conventions, responsive breakpoints, 5-tab navigation, and data models.
Mapped all 20 checkpoints across Prompts 1-5 to 40 total two-commit progression entries.
Documented offline-first SharedPreferences persistence and privacy/verification rules.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [7e23baa] - 2026-12-31 11:19:40 IST

- **Progression**: `ae1fe75` --> `7e23baa`
- **Old Commit Hash**: `ae1fe75`
- **New Commit Hash**: `7e23baa`
- **Timestamp (IST)**: `2026-12-31 11:19:40 IST`
- **Commit Message**: `chore(setup): initialize tevora workspace scaffold and ignore rules`

### Progression Summary
Copied project workflow scaffold (.agents, setup, apk, assets, opencode.json, PROMPT.md, CHANGELOG.md) to repository root.
Added root .gitignore excluding build outputs, secrets, binaries, keylogger logs, and the nested greatest/ clone.
Resolved merge conflict markers in setup/AGENTS.md with consistent commit and privacy rules.

### Keylogger Report
Local keylogger log exists in greatest/setup/keylogger/Windows/logs/.
Contents were not read, in accordance with repository privacy policy.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
