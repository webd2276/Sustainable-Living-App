# Sustainable Living App

A Flutter-based mobile application designed to help users adopt sustainable habits, track environmental impact, and discover eco-friendly products.

## Overview

This project is a complete Flutter app built with a modern architecture and Firebase integration. It focuses on sustainability and personal climate action by giving users tools for:

- Carbon footprint tracking
- Waste management
- Energy monitoring
- Sustainable shopping
- Eco-friendly challenges
- Educational content
- Community and galleries
- Personal profile and settings

## Key Features

- **Home dashboard** with a sustainability score, streak tracking, progress metrics, weekly analytics, and AI-style recommendations.
- **Carbon Tracker** to log activities, visualize monthly CO2 emissions, and monitor reduction progress.
- **Eco Products** marketplace with search, category filtering, sorting, and affiliate links.
- **Challenges** to encourage sustainable habits and track progress.
- **Certifications** and sustainability labels to help users learn about trusted eco standards.
- **Waste Tracker** for better waste management and zero-waste habits.
- **Energy** section to monitor energy use and efficiency tips.
- **Travel** guidance for lower-impact transportation choices.
- **Recipes** for eco-friendly meal ideas.
- **Education** content to grow user awareness on sustainability topics.
- **Community** module for social inspiration and shared insights.
- **Profile, Contact, About, and Settings** screens for personalization, app preferences, and support.

## Architecture

- Built with **Flutter** and **Dart**.
- State management using **Riverpod**.
- Navigation handled by **go_router** with shell routing and authentication-aware redirects.
- Theme switching with light, dark, and system modes.
- Responsive UI components using custom widgets like `GlassCard`, `SectionHeader`, and `AdaptiveShell`.

## Firebase and Persistence

- Firebase services included:
  - `firebase_core`
  - `firebase_auth`
  - `cloud_firestore`
  - `firebase_storage`
  - `firebase_analytics`
  - `firebase_crashlytics`
  - `firebase_messaging`
  - `firebase_remote_config`
  - `firebase_app_check`
- Local caching and settings persistence with **Hive** and **flutter_secure_storage**.
- App bootstrap handles Firebase initialization, App Check activation, and Hive box setup.

## Important Packages

- `flutter_riverpod`
- `go_router`
- `cached_network_image`
- `dio`
- `fl_chart`
- `lottie`
- `url_launcher`
- `google_sign_in`
- `sign_in_with_apple`
- `connectivity_plus`

## Project Structure

- `lib/main.dart` - App entry point with error handling and Crashlytics integration.
- `lib/app/sustainable_living_app.dart` - Main app widget with router and theming.
- `lib/app/app_router.dart` - Route definitions and auth redirects.
- `lib/core/services/app_bootstrap.dart` - Startup services, Firebase, and Hive initialization.
- `lib/features/` - Feature modules for home, auth, carbon tracker, products, settings, and more.
- `lib/shared/` - Shared widgets and utilities used across the app.

## Getting Started

1. Install Flutter SDK and configure your environment.
2. Run `flutter pub get`.
3. Configure Firebase options under `lib/config/firebase_environment.dart` and platform-specific files.
4. Launch the app with `flutter run`.

## Notes

This repository appears to be an early-stage or prototype app with strong sustainability focus and a feature-rich dashboard. The current `README.md` has been expanded to document the app's purpose, dependencies, architecture, and major modules.
