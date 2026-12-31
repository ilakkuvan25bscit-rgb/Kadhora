# KADHORA

> **Application ID:** `com.kadhora.folkstories`  
> **Platform:** Android & Web (Flutter)  
> **Version:** `v1.0.0`  
> **Status:** Production-verified (Web Release Built, 29/29 Tests Passed)

---

## Description

**KADHORA** is an offline-first Indian Folk Stories & Cultural Heritage mobile and web application featuring **30 unique Indian folk stories** across **8 Indian languages** (English, Tamil, Hindi, Telugu, Kannada, Malayalam, Bengali, and Marathi).

Designed with a warm heritage editorial identity (`#FFF9ED`, `#F7EBD8`, `#E8B437`, `#8F3026`, `#B76B38`, `#302820`, `#81766A`, `#FFFFFF`, `#E9DFCF`), KADHORA combines classic storytelling with modern discovery, comfortable serif typography, drop-cap openings, cultural notes, bookmarks, reading progress tracking, and interactive multiple-choice quizzes.

---

## Key Features

- **Cinematic Night-Festival Splash Screen:** Animated banyan tree, marigold garlands, swaying lanterns, folk performers, traditional houses, and flickering brass lamps with glowing golden `K` crest.
- **Local Offline-First Authentication:** Sign In, Create Account, Password Visibility, Remember Session, Forgot Password reset, Editable Profile (name & email with salt preservation), and safe Logout stack reset.
- **Editorial Home Screen:** Branded masthead, personalized welcome, search bar, Illustrated Hero Story, Daily Folk Story, Continue Reading, 8-language selector, Collections shelf, Popular Stories, Daily Spotlight, and Recently Added.
- **Explore & Multi-Token Search:** Relevance-ranked search across titles, native scripts, regions, categories, morals, and languages, plus 8 discovery themes, regional filters, tradition filters, removable active filter chips, and responsive mobile list / wide-screen 2-column grid.
- **30 Unique Indian Folk Stories & 6 Collections:** Panchatantra, Tenali Rama, Akbar & Birbal, Vikram & Betaal, Jataka Tales, and Regional Folklore partitioned cleanly with zero duplicates or missing entries.
- **Enhanced Story Reader:** Drop-cap serif typography, `A−/A+` font controls, native-script language toggle, live reading progress bar, smooth Scroll-to-Top button, bookmark/completion feedback, offline availability badge, and Related Stories navigation.
- **Bookmarks, Quizzes & Learning Progress:** Persistent save/unsave with Undo, 3-question story-based quizzes with answer validation, instant feedback, circular score ring, Answer Review breakdown, Retry, and persistent Quiz History.
- **Hardened Offline Data & Sync:** `StorageService` schema versioning, JSON corruption recovery, stale-ID sanitization, `OfflineSnapshotSummary`, JSON backup export, and conflict-safe `SyncMergeService`.
- **Responsive UI & Accessibility:** Adaptive bottom `NavigationBar` (`< 840px`) and side `NavigationRail` (`>= 840px`), semantic labels, larger touch targets, `PressableScale` feedback respecting system reduced-motion preferences, and Light/Dark/System themes.

---

## Bundled Illustrations

- **13 unique hand-painted `960×540` (`16:9`) Indian storybook illustrations** (`137.5–168.6 KB` each) bundled locally in `Source-Code/assets/images/stories/` with resolution-aware `cacheWidth` decoding and warm precaching.
- Remaining 17 stories render the framed heritage architectural mandala artwork (image generation quota hit `HTTP 429` during generation; no unrelated or duplicate images were substituted).

---

## Technology Used

| Category | Technology |
|---|---|
| **Framework & Language** | Flutter, Dart (`^3.13.5`) |
| **UI & Design** | Material 3 (`material_ui`), custom KADHORA heritage palette |
| **State Management** | `ChangeNotifier` (`AppState`) + `InheritedNotifier` (`AppStateScope`) |
| **Local Storage** | `shared_preferences` (schema v1, offline-first, corruption recovery) |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |

---

## Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** — No issues found (`2.7s`) |
| Unit & Widget Tests | `flutter test` | **PASS** — `29 / 29` tests passed (`14s`) |
| Web Production Build | `flutter build web --release` | **PASS** — `Built build\web` (`86.6s`, Wasm dry run succeeded) |
| Asset Integrity | JPEG header, uniqueness, `<250 KB` | **PASS** — `13 / 13` optimized assets verified |

---

## Project Structure

```text
Source-Code/
├── assets/images/stories/   # 13 optimized 960x540 offline storybook illustrations
├── lib/
│   ├── core/                # Constants & 8-language AppStrings
│   ├── data/                # 30 folk stories & quiz question generator
│   ├── models/              # Story, Collection, Language, AuthUser, Progress, Quiz
│   ├── providers/           # AppState (ChangeNotifier)
│   ├── routes/              # Centralized AppRoutes with smooth transitions
│   ├── screens/             # Splash, Auth, Home, Explore, Collections, Reader, Saved, Quiz, Profile
│   ├── services/            # AuthService, StorageService, SyncMergeService
│   ├── theme/               # KADHORA Material 3 light & dark themes
│   ├── utils/               # Formatters & StoryImagePrecacher
│   └── widgets/             # Reusable cards, ornaments, motion, festival scene
└── test/widget_test.dart    # 29 comprehensive unit & widget tests
```

---

## Getting Started

```bash
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```
