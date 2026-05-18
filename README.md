# Local Vyapari Customer App

Production-oriented Flutter customer application scaffold for the Local Vyapari hyperlocal commerce ecosystem.

## Stack

- Flutter
- Riverpod
- GoRouter
- Firebase Auth
- Firebase Realtime Database
- Firebase Messaging
- Firebase Analytics
- Firebase Crashlytics
- Cloudinary CDN

## Current scope

This repository implements the customer-app scaffold from `LOCAL_VYAPARI_CUSTOMER_APP_ARCHITECTURE.md`:

- feature-first clean architecture
- Firebase service bootstrap with safe fallback when native config is missing
- RTDB repository boundaries for feeds, discovery, product detail, favorites, notifications, and search fallback
- geo-aware discovery foundations
- Cloudinary URL transformation helpers
- reusable premium UI components
- offline-aware local cache interfaces

## Setup

1. Install Flutter and Dart SDK.
2. Run `flutter pub get`.
3. Add Firebase config files for Android/iOS.
4. Set up Realtime Database paths described in the architecture document.
5. Optionally wire external search and Cloud Functions endpoints.
6. Run `flutter run`.

## Notes

- The app will boot even if Firebase native configuration is missing, but backend-powered features will return empty states.
- Search is wired as an RTDB fallback boundary and should be upgraded to Algolia or Typesense for production-scale catalogs.
- Cloudinary upload signing is assumed to be served by backend functions; the customer app only consumes optimized URLs.

