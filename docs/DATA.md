# HomeSitter — Data Models & Privacy Guide

## Storage Approach

HomeSitter follows the template's local-first database approach using `shared_preferences` inside `Source-Code/`. Every model lives in `Source-Code/lib/models/` (re-exported via `models.dart`) and implements immutable fields plus `toJson()` / `fromJson()` for JSON list persistence.

## Models

| Model | File | Purpose |
|---|---|---|
| `User` | `user.dart` | Neighbour/sitter profile, trust flag, rating, completed sits, optional contact fields |
| `Home` | `home.dart` | Home listing (public neighbourhood & care summary + redacted private home details) |
| `SitRequest` | `sit_request.dart` | One-way sit or house swap request with dates, status, and `canViewPrivateHome()` helper |
| `SitApplication` | `application.dart` | Sitter application for a `SitRequest`, with optional reciprocal house swap offer |
| `Checklist` / `ChecklistItem` | `checklist.dart` | Categorised task lists (`daily`, `weekly`, `plants`, `pets`, `parcels`, `arrival`, `departure`) |
| `Reminder` | `reminder.dart` | One-off or recurring reminders for plants, pets, parcels, maintenance, or general tasks |
| `PhotoUpdate` | `photo_update.dart` | Timestamped caption + optional local image path updates for a sit |
| `Parcel` | `parcel.dart` | Expected, received, stored, and handed-over delivery tracking |
| `MaintenanceReport` | `maintenance_report.dart` | Household issue report with severity (`low`–`urgent`) and resolution lifecycle |
| `HouseManual` / `HouseManualSection` | `house_manual.dart` | Structured home instructions with per-section `isPrivate` gating |
| `Message` | `message.dart` | Direct owner↔sitter messages scoped to a `SitRequest` |
| `Review` | `review.dart` | 1–5 star post-sit review between owner and sitter |
| `HouseSwap` | `swap.dart` | Reciprocal swap linking two homes, owners, dates, and agreement notes |
| `LocationSharingSession` | `location_sharing_session.dart` | Time-boxed location sharing session with expiry and `isActiveAt()` check |

## Protecting Private Home Details

- **`Home`:** `fullAddress`, `entryInstructions`, `wifiDetails`, `alarmNote`, and `emergencyContact` are **omitted** by default in `toJson()` (`includePrivate: false`) and stripped in `toPublicView()`.
- **`SitRequest.canViewPrivateHome(userId)`:** Only returns `true` for the home owner or the accepted sitter while the sit is `accepted` or `active`.
- **`HouseManual`:** Sections marked `isPrivate: true` are excluded by `toVisibleSections(includePrivate: false)` and `toJson(includePrivate: false)`.
- **`User`:** `toPublicView()` removes `contactEmail` and `contactPhone`.
- **`LocationSharingSession`:** Coordinates are omitted in `toJson()` unless `includeCoordinates: true` is explicitly passed, and sessions expire automatically via `expiresAt` / `isActiveAt()`.
- **Rule of thumb:** Never store passwords, real door codes, API keys, or raw private addresses in public listings or logs.
