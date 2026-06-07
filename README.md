# VeriPharma

A Flutter mobile app that lets patients and pharmacists scan a medicine's QR code to verify its authenticity against a Solana blockchain registry — instantly flagging counterfeits before they cause harm.

## Features

- **QR scan** — point the camera at any medicine pack to verify in one tap
- **Batch number lookup** — manual entry fallback when the QR is unreadable
- **Genuine / counterfeit result** — clear pass/warning screen with blockchain proof details
- **Scan history** — browse past verifications
- **Alerts** — notifications for reported counterfeits in your area
- **Settings** — app preferences

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Flutter 3.41 / Dart 3.11 |
| State management | Provider |
| Navigation | GoRouter |
| HTTP client | Dio |
| QR / barcode scanning | mobile_scanner |
| Value equality | equatable |

## Architecture

Clean Architecture with a feature-first folder layout.

```
lib/
├── core/
│   ├── constants/       # AppColors, AppStrings, AppDimensions, AppAssets, AppTextStyles
│   ├── errors/          # Failure types
│   ├── network/         # ApiClient (Dio), ApiEndpoints
│   ├── router/          # GoRouter config — AppRoutes constants
│   ├── theme/           # AppTheme
│   └── utils/           # Result<T> sealed type (Ok / Err)
├── features/
│   ├── verification/    # Main feature
│   │   ├── domain/      # Entities, repository interface, use cases
│   │   ├── data/        # Models, remote data source, repository impl
│   │   └── presentation/# Pages, VerificationProvider, widgets
│   ├── history/
│   ├── alerts/
│   └── settings/
├── shared/widgets/      # AppLogo, AppPrimaryButton, AppOutlinedButton, AppBottomNavBar
├── injection_container.dart
└── main.dart
```

Dependencies are wired manually in `InjectionContainer.init()` — no external DI library.

## Screens

```
Landing → Scan (camera) ──► Result   (genuine)
                        └──► Warning  (counterfeit)

Bottom nav: History · Alerts · Settings
```

## API

Base URL: `https://api.pharmverified.com/v1`

| Method | Path | Use case |
|---|---|---|
| `POST` | `/verify/qr` | Verify by QR payload |
| `GET` | `/verify/batch/{id}` | Verify by batch number |
| `POST` | `/report` | Report a suspect product |
| `GET` | `/history` | Fetch scan history |

All repository calls return `Result<T>` (`Ok<T>` or `Err<T>`), never throw.

## Getting started

### Prerequisites

- Flutter SDK `>=3.4.0 <4.0.0`
- Android SDK or Xcode (for iOS)
- Camera permission granted at runtime (handled by `mobile_scanner`)

### Run

```bash
flutter pub get
flutter run
```

### Build

```bash
# Android
flutter build apk --release

# iOS
flutter build ipa --release
```

## Design tokens

All colours are defined in `lib/core/constants/app_colors.dart` and must never be hard-coded elsewhere.

| Token | Hex |
|---|---|
| Primary | `#0F6E56` |
| Secondary | `#1D9E75` |
| Tertiary (warning) | `#F5A623` |
| Neutral | `#607D8B` |
