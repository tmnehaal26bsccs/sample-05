# HomeSitter — Product & Implementation Plan

## 1. Overview

**HomeSitter** is a home-sitting exchange built for trusted neighbours and sitters to look after each other's homes while owners are away. It keeps the existing Flutter repository structure (`Source-Code/`) and Material 3 + `shared_preferences` tech stack for offline-first local persistence.

## 2. Core Capabilities

1. **Plant & Pet Care**
   - Care schedules for watering plants, feeding pets, medication, and walks.
   - Notes for dietary needs, plant light/water preferences, and emergency vet contacts.
2. **Parcel Receiving**
   - Log expected and received deliveries (carrier, description, timestamp, storage location).
   - Mark parcels as received and notify the homeowner via an update entry.
3. **Checklists**
   - Reusable and per-sit task checklists grouped by routine (daily, weekly, arrival, departure).
   - Completion tracking with timestamps so sitters and owners share a clear status view.
4. **Updates**
   - Chronological activity feed where sitters share short notes, care confirmations, and status updates.
   - Quick filter by sit, category (plants, pets, parcels, general), or date.
5. **Issue Reporting**
   - Report urgent or non-urgent household issues (e.g., leaks, power trips, missing items) with severity level, description, and resolution status.
   - Track issue state from `Open` → `In Progress` → `Resolved`.
6. **Optional House Swap**
   - Flag a sitting request as either **One-Way Sit** or **House Swap**.
   - Store matching dates, reciprocal responsibilities, and swap agreement notes between trusted neighbours.

## 3. Data Models (Local Persistence via `shared_preferences`)

All models live under `Source-Code/lib/models/` and serialize cleanly to JSON:

- **`UserProfile`**: id, name, contact note, neighbourhood label, trusted status.
- **`SittingRequest`**: id, homeownerId, sitterId, title, addressNote, startDate, endDate, mode (`oneWay` | `houseSwap`), swapDetails, status (`open` | `active` | `completed`).
- **`CareItem`**: id, requestId, type (`plant` | `pet`), name, schedule, instructions, lastCompletedAt.
- **`ParcelRecord`**: id, requestId, carrier, description, expectedDate, receivedAt, status (`expected` | `received` | `collected`).
- **`ChecklistTask`**: id, requestId, category (`daily` | `weekly` | `arrival` | `departure`), title, isDone, completedAt.
- **`SitUpdate`**: id, requestId, authorName, category, message, createdAt.
- **`IssueReport`**: id, requestId, title, description, severity (`low` | `medium` | `high`), status (`open` | `inProgress` | `resolved`), createdAt.

## 4. App Architecture (Existing `Source-Code/lib/` Layout)

- `lib/models/` — Immutable data classes with `toJson` / `fromJson`.
- `lib/services/` — `StorageService` wrapping `shared_preferences` for loading and saving HomeSitter state with seeded demo data.
- `lib/providers/` — `ChangeNotifier` state controller managing sits, care items, parcels, checklists, updates, issues, and house swaps.
- `lib/theme/` — Material 3 light/dark theme tokens.
- `lib/routes/` — Named route definitions.
- `lib/screens/`:
  - **Home / Dashboard:** Active sits, upcoming tasks, expected parcels, open issues.
  - **Sit Detail:** Tabs for Checklists, Plants & Pets, Parcels, Updates, and Issues.
  - **New Sit / House Swap Form:** Create a one-way sit or optional reciprocal house swap.
  - **Issue Reporter:** Create and update issue status and severity.
  - **Updates Feed:** Browse and post timestamped updates.
- `lib/widgets/` — Reusable cards, status chips, empty states, and checklist tiles.

## 5. Implementation Phases

### Phase 1: Foundation & Models
- Replace starter template naming/branding inside `Source-Code/` as needed while keeping the existing structure.
- Add data models (`SittingRequest`, `CareItem`, `ParcelRecord`, `ChecklistTask`, `SitUpdate`, `IssueReport`).
- Implement `StorageService` with `shared_preferences` and realistic local seed data.

### Phase 2: Core Workflows
- Build dashboard and Sit Detail navigation.
- Implement Checklists and Plant & Pet care tracking.
- Implement Parcel logging and status transitions.

### Phase 3: Communication & House Swap
- Implement Updates feed with category filters.
- Implement Issue Reporting with severity and resolution workflow.
- Add optional House Swap mode and reciprocal details form.

### Phase 4: Verification
- Run `flutter analyze` and `flutter test` in `Source-Code/` before each commit.
- Verify light/dark Material 3 rendering, form validation, and offline persistence across app restarts.
