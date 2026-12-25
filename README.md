# Walls

A modern dark-mode Flutter wallpaper app powered by the **Pexels API**, built with **GetX** and local **SQLite** favorites.

## Preview

<p align="center">
  <img src="docs/screenshots/home-dark.png" alt="Walls home screen — Dark category" width="280" />
</p>

## Download APK

Download the latest Android release APK directly (no login or unzipping needed):

- **Direct APK:** https://github.com/kundanm881/wallpaper_app/releases/download/latest/app-release.apk
- **Release page:** https://github.com/kundanm881/wallpaper_app/releases/tag/latest

The APK is built and published automatically on every push via [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml).

## Features

- **Obsidian Dark UI:** Edge-to-edge Material 3 dark theme (`#0B0C0F` background, `#14161C` cards, `#7C9CFF` accent, `#FF4D6D` favorites) designed to make wallpapers pop.
- **Curated Feed & Infinite Scroll:** 2-column portrait gallery (`0.62` aspect ratio) with `avgColor` gradient placeholders, 1-day image caching, press feedback, pull-to-refresh, and pagination.
- **Search & Category Chips:** Filter by **Curated**, **Nature**, **Minimal**, **Abstract**, **Dark**, **City**, **Space**, and **Ocean**, or search any keyword via the Pexels API.
- **Favorites (Offline Metadata):** Save/remove wallpapers locally in SQLite (`fav.db`) with live favorite badges in the header and navigation drawer.
- **Immersive Wallpaper Viewer:**
  - Full-bleed preview with tap-to-hide/show controls.
  - Frosted glass bottom dock showing caption, photographer credit, and resolution.
  - **Details** bottom sheet with photographer, dimensions, color tone swatch, and caption.
  - **Download** button that saves images to the app's external storage `wallpapers/` folder.
  - **Apply Wallpaper** sheet to set the **Home screen**, **Lock screen**, or **Both screens** via a native Android `WallpaperManager` `MethodChannel` (no legacy third-party plugin required).

## Project Structure

```text
lib/
├── controllers/          # GetX bindings & FavController (SQLite favorites state)
├── database/
│   ├── model/            # Photos & FavImageModel JSON models
│   ├── network/          # Pexels API URLs, HTTP/Dio clients, API key config
│   └── sqlite/           # AppDb (fav.db) & image cache manager
├── repo/                 # WallPaperRepository (curated, search, photo by ID)
├── style/                # AppColors, AppTheme (dark/light), AppStyle
├── ui/
│   ├── home_page/        # Home feed, search, categories, drawer, ImageCardTile
│   ├── my_favs/          # Saved favorites grid & empty state
│   └── wallpaper_view/   # Full-screen preview, download, details & apply sheets
├── utils/                # Floating snackbar helper & native WallpaperService
└── widgets/btns/         # Frosted glass KFavBtn
```

## Tech Stack

- **Flutter** `3.50.0` (Android Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, Java `17`)
- **State & Navigation:** `get`
- **Networking:** `http`, `dio` (Pexels API v1)
- **Images & Caching:** `cached_network_image`, `flutter_cache_manager`
- **Local Storage:** `sqflite`, `path_provider`, `path`
- **Android Integration:** Native `MethodChannel` (`com.example.wallpaper/wallpaper`) calling `android.app.WallpaperManager` with `SET_WALLPAPER` permission in `MainActivity.kt`

## Getting Started (Local Development)

### Prerequisites

- Flutter `3.50.0` (or compatible stable SDK)
- Java `17` and Android SDK (`compileSdk 36`, `minSdk 24`)
- A Pexels API key configured in `lib/database/network/api/secretes.dart`

### Run on a Device

```bash
flutter pub get
flutter run --release
```

### Build APK Locally

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

To install directly over USB (with USB Debugging enabled):

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## CI / Automated Builds

Every push to any branch (and manual `workflow_dispatch` runs) executes **Build Android APK**:

1. Sets up Java `17` and Flutter `3.50.0`.
2. Runs `flutter pub get` and `flutter build apk --release`.
3. Uploads `walls-app-release-apk` as a workflow artifact (30-day retention).
4. Updates the public **`latest`** GitHub Release with `app-release.apk` (skipped on pull requests).
