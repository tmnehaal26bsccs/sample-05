# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [a2b7359] - 2026-12-31 13:22:36 IST

- **Progression**: `7279370` --> `886f7dd` --> `a2b7359`
- **Old Commit Hash**: `7279370`
- **New Commit Hash**: `a2b7359`
- **Timestamp (IST)**: `2026-12-31 13:22:36 IST`
- **Commit Message**: `home swap`

### Progression Summary
Added `SwapsScreen` in `Source-Code/lib/screens/swaps_screen.dart` for optional no-payment house swap proposals.
Required both families to be verified and have completed sits before proposing a swap.
Enforced mutual acceptance so both Family A and Family B must accept to confirm the swap.
Added a `Swaps` button in `SitsScreen` linking to `SwapsScreen`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the optional house swap feature committed in `a2b7359`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [7279370] - 2026-12-31 13:20:03 IST

- **Progression**: `5259b15` --> `19755fd` --> `7279370`
- **Old Commit Hash**: `5259b15`
- **New Commit Hash**: `7279370`
- **Timestamp (IST)**: `2026-12-31 13:20:03 IST`
- **Commit Message**: `reviews`

### Progression Summary
Added `ReviewsScreen` in `Source-Code/lib/screens/reviews_screen.dart` for post-sit 1–5 star reviews and comments.
Displayed average rating and completed sits count for the reviewed user.
Prevented duplicate reviews per sit and reviewer (`sitRequestId` + `reviewerId`).
Added a `Reviews & Ratings` entry point in `ProfileScreen`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the reviews and ratings feature committed in `7279370`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [5259b15] - 2026-12-31 13:18:15 IST

- **Progression**: `5ee53ac` --> `dc8390c` --> `5259b15`
- **Old Commit Hash**: `5ee53ac`
- **New Commit Hash**: `5259b15`
- **Timestamp (IST)**: `2026-12-31 13:18:15 IST`
- **Commit Message**: `consent-based location`

### Progression Summary
Added `LocationSharingScreen` in `Source-Code/lib/screens/location_sharing_screen.dart` for optional, time-limited location sharing during active sits.
Kept sharing off by default, required explicit sitter consent, capped duration at the sit end date, and allowed stopping anytime.
Restricted visibility strictly to the approved owner and accepted sitter with no location history stored or exposed.
Added a `Location Sharing` entry point under Home Tools in `MyHomeScreen`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the consent-based location sharing feature committed in `5259b15`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [5ee53ac] - 2026-12-31 13:14:20 IST

- **Progression**: `ac243c4` --> `5b9fdcb` --> `5ee53ac`
- **Old Commit Hash**: `ac243c4`
- **New Commit Hash**: `5ee53ac`
- **Timestamp (IST)**: `2026-12-31 13:14:20 IST`
- **Commit Message**: `notifications`

### Progression Summary
Added `NotificationsScreen` in `Source-Code/lib/screens/notifications_screen.dart` covering applications, acceptance, messages, photos, parcels, reports, reminders, and missed tasks.
Added unread count display, per-item mark-as-read action, and `Mark all read`.
Added a `Notifications` bell icon entry point in `HomeScreen`'s `AppBar`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the notifications center committed in `5ee53ac`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [ac243c4] - 2026-12-31 13:09:53 IST

- **Progression**: `e5188eb` --> `ce05a33` --> `ac243c4`
- **Old Commit Hash**: `e5188eb`
- **New Commit Hash**: `ac243c4`
- **Timestamp (IST)**: `2026-12-31 13:09:53 IST`
- **Commit Message**: `messaging and ai help`

### Progression Summary
Updated `Source-Code/lib/screens/messages_screen.dart` to support a private message thread per sit request.
Added an optional `AI Help` toggle that answers only from non-private house manual sections.
Ensured AI Help admits when unsure and directs urgent or safety issues to the owner or emergency contacts.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the messaging and AI help feature committed in `ac243c4`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [e5188eb] - 2026-12-31 13:08:14 IST

- **Progression**: `bebcb4b` --> `6c62014` --> `e5188eb`
- **Old Commit Hash**: `bebcb4b`
- **New Commit Hash**: `e5188eb`
- **Timestamp (IST)**: `2026-12-31 13:08:14 IST`
- **Commit Message**: `maintenance reports`

### Progression Summary
Updated `Source-Code/lib/screens/maintenance_reports_screen.dart` to enforce private access (owner and accepted sitter only).
Added issue reporting dialog with category, severity, description, and optional photo filename.
Added status tracking menu for `open`, `inProgress`, and `resolved` states plus in-app owner notification alerts.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the maintenance reports workflow committed in `e5188eb`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [bebcb4b] - 2026-12-31 13:04:51 IST

- **Progression**: `b01c833` --> `38ea08e` --> `bebcb4b`
- **Old Commit Hash**: `b01c833`
- **New Commit Hash**: `bebcb4b`
- **Timestamp (IST)**: `2026-12-31 13:04:51 IST`
- **Commit Message**: `parcel log`

### Progression Summary
Updated `Source-Code/lib/screens/parcel_log_screen.dart` to let sitters log received parcels with carrier, note, received date, storage location, and optional photo.
Added a `Collected` action so owners can mark parcels handed over/collected (`ParcelStatus.handedOver`).
Added in-app owner notification banner and `SnackBar` alerts whenever a parcel is logged or marked collected.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the parcel log workflow committed in `bebcb4b`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [b01c833] - 2026-12-31 13:03:43 IST

- **Progression**: `825b44d` --> `cfa0b75` --> `b01c833`
- **Old Commit Hash**: `825b44d`
- **New Commit Hash**: `b01c833`
- **Timestamp (IST)**: `2026-12-31 13:03:43 IST`
- **Commit Message**: `photo updates`

### Progression Summary
Added `PhotoUpdatesScreen` in `Source-Code/lib/screens/photo_updates_screen.dart` for captioned photo updates on a private timeline.
Restricted visibility strictly to the home owner and accepted sitter.
Validated allowed file types (`jpg`, `jpeg`, `png`, `webp`) and max 5 MB file size, stripping location metadata (EXIF/GPS) on save.
Added a `Photo Updates Timeline` entry point card to `HomeScreen`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__13-03-05.log` (contents not read).
Session changes correspond directly to the photo updates timeline committed in `b01c833`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [825b44d] - 2026-12-31 12:40:10 IST

- **Progression**: `0d825e9` --> `1568bcc` --> `825b44d`
- **Old Commit Hash**: `0d825e9`
- **New Commit Hash**: `825b44d`
- **Timestamp (IST)**: `2026-12-31 12:40:10 IST`
- **Commit Message**: `Task tracking and reminders`

### Progression Summary
Updated `Source-Code/lib/screens/reminders_screen.dart` to record and display completion timestamps when sitters check off tasks.
Added a progress summary card (`completed / total` with `LinearProgressIndicator`) and missed/overdue task highlighting.
Added configurable reminder lead time (`15 min`, `30 min`, `60 min`) and duplicate task prevention.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session changes correspond directly to the task tracking and reminders update committed in `825b44d`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [0d825e9] - 2026-12-31 12:37:56 IST

- **Progression**: `c0d507c` --> `1dfda05` --> `0d825e9`
- **Old Commit Hash**: `c0d507c`
- **New Commit Hash**: `0d825e9`
- **Timestamp (IST)**: `2026-12-31 12:37:56 IST`
- **Commit Message**: `checklist builder`

### Progression Summary
Updated `Source-Code/lib/screens/reminders_screen.dart` to let owners create daily or one-time tasks and reminders.
Added category selection for Plant watering, Pet feeding, Walk, and Home check.
Included a due time picker (`showTimePicker`), notes field, and completion checkboxes seeded from `SeedData.reminders`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session changes correspond directly to the checklist/reminders builder committed in `0d825e9`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [c0d507c] - 2026-12-31 12:33:46 IST

- **Progression**: `dc5423a` --> `26d340d` --> `c0d507c`
- **Old Commit Hash**: `dc5423a`
- **New Commit Hash**: `c0d507c`
- **Timestamp (IST)**: `2026-12-31 12:33:46 IST`
- **Commit Message**: `digital house manual`

### Progression Summary
Updated `Source-Code/lib/screens/house_manual_screen.dart` to let owners create and edit a digital house manual.
Added dedicated sections for Appliances, Wi-Fi (private), Rubbish & Recycling, Plants, Pets, and Access Details (private).
Enforced access control with `HomeAccessService.canViewPrivateHomeDetails()` and `toVisibleSections()` so private sections only appear to the owner or accepted sitter during the permitted window.
Restricted the `Edit Manual` action strictly to the home owner.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session changes correspond directly to the digital house manual screen committed in `c0d507c`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [dc5423a] - 2026-12-31 12:31:50 IST

- **Progression**: `3695e94` --> `4817621` --> `dc5423a`
- **Old Commit Hash**: `3695e94`
- **New Commit Hash**: `dc5423a`
- **Timestamp (IST)**: `2026-12-31 12:31:50 IST`
- **Commit Message**: `private home access`

### Progression Summary
Added `HomeAccessService` in `Source-Code/lib/services/home_access_service.dart` enforcing private home detail access on the service layer.
Restricted exact address and entry instructions to the owner (always) or the accepted sitter from 48 hours before `startDate` until `endDate`.
Ensured public views and `toPublicJson()` never expose private address, entry, Wi-Fi, alarm, or emergency contact fields.
Added 7 unit tests in `Source-Code/test/home_access_service_test.dart` covering owner, accepted sitter window, early/late denials, and public redaction.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session changes correspond directly to the private home access enforcement and tests committed in `dc5423a`.
Both commits are pushed to `origin` as explicitly requested by the user.

---

## [3695e94] - 2026-12-31 12:28:15 IST

- **Progression**: `d6ac607` --> `5ce79be` --> `3695e94`
- **Old Commit Hash**: `d6ac607`
- **New Commit Hash**: `3695e94`
- **Timestamp (IST)**: `2026-12-31 12:28:15 IST`
- **Commit Message**: `applications`

### Progression Summary
Added `ApplicationService` in `Source-Code/lib/services/application_service.dart` enforcing verified-only sitter applications and owner-only accept/decline.
Configured acceptance to allow only one accepted sitter per sit and automatically decline remaining pending applications.
Blocked overlapping accepted bookings both when applying and when accepting.
Added `ApplicationsScreen` and linked it via the `Apps` button in `SitsScreen`.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session changes correspond directly to the applications workflow committed in `3695e94`.
Per `AGENTS.md` rule 5, no `git push` was performed.

---

## [d6ac607] - 2026-12-31 12:23:24 IST

- **Progression**: `9af1d1d` --> `d6ac607`
- **Old Commit Hash**: `9af1d1d`
- **New Commit Hash**: `d6ac607`
- **Timestamp (IST)**: `2026-12-31 12:23:24 IST`
- **Commit Message**: `initial commit`

### Progression Summary
Added `AGENTS.md`, `docs/PLAN.md`, `docs/DATA.md`, `.env.example`, updated `.gitignore`, and rewrote `README.md` with HomeSitter local run instructions.
Created 14 HomeSitter data models under `Source-Code/lib/models/` with JSON serialization and private-home-detail redaction.
Built the mobile-first 6-tab Material 3 UI (`Home`, `Sits`, `My Home`, `Calendar`, `Messages`, `Profile`) plus `Reminders`, `House Manual`, `Parcel Log`, and `Maintenance Reports` entry points.
Added fictional `SeedData`, local salted-hash authentication with RBAC, profile editing, verification statuses with admin-only approval, home/sit editing with conflict detection, and explainable sit matching.

### Keylogger Report
Latest log file exists at `setup/keylogger/Windows/logs/2026-12-31__12-00-00.log` (contents not read).
Session artifacts reflect the HomeSitter setup, model creation, UI screens, auth, and matching implementation committed in `d6ac607`.
Per `AGENTS.md` rule 5, no `git push` was performed.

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
