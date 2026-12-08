# Percelo Merchant

Flutter merchant app for Parcelo Courier (backend: https://parcelobd.com).
Flutter 3.35.3, Dart ^3.9.2.

## Run
    flutter pub get
    flutter run

## Structure
- `lib/design/`     theme tokens and shared widgets (change the look here)
- `lib/Merchant/Shell/`  4-tab home shell + drawer
- `lib/Merchant/{Home,Deliveries,Invoices,Requests}/`  tab screens
- `lib/Merchant/{Orders,Stores,Mission}/`  create order, stores, missions
- `lib/Network/`    API calls (unchanged endpoints)
- `lib/core/secure_store.dart`  API token in the platform keystore

## Demo data
Requests and Stores have no backend API yet. They run on in-memory demo data
(`requests_repo.dart`, `stores_repo.dart`). Implement the abstract repo with
real HTTP calls and set `Repo.instance` to switch.

## Release signing
Create `android/key.properties` (git-ignored) with keyAlias, keyPassword,
storeFile, storePassword. Without it, release builds are debug-signed.
