# Personal Finance - Mobile-Web Integrated Personal Finance Management System

A mobile-web integrated personal finance management application with live camera barcode scanning, receipt OCR, chart-based analytics, ML expense predictions, AI financial chatbot, and real-time Socket.IO synchronization.

## 🚀 Tech Stack

- **Framework**: Flutter & Dart (Cross-platform Android & Web)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Routing**: GoRouter (`go_router`)
- **Networking**: Dio (`dio`)
- **Real-Time Sockets**: Socket.IO Client (`socket_io_client`)
- **Charts**: FL Chart (`fl_chart`)
- **Barcode Scanning**: Mobile Scanner (`mobile_scanner`)
- **Document & Image Pickers**: File Picker (`file_picker`), Image Picker (`image_picker`), Camera (`camera`)
- **Secure Storage**: Flutter Secure Storage (`flutter_secure_storage`)
- **Date & Formatting**: Intl (`intl`)
- **Typography**: Google Fonts (`google_fonts`)

## 📁 Project Structure

```text
Finance_Frontend/
├── assets/
│   ├── images/
│   ├── icons/
│   └── illustrations/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── config/ (app_config.dart, api_endpoints.dart, environment.dart)
│   ├── core/ (constants, network, storage, utils)
│   ├── theme/ (app_theme.dart, light_theme.dart, app_typography.dart, component_theme.dart)
│   ├── routes/ (app_router.dart, route_names.dart, auth_guard.dart)
│   ├── models/ (13 typed data models)
│   ├── services/ (15 API & Socket services)
│   ├── repositories/ (5 repositories)
│   ├── providers/ (11 Riverpod state providers)
│   ├── layouts/ (responsive_layout.dart, mobile_layout.dart, tablet_layout.dart, web_layout.dart)
│   ├── widgets/ (common, navigation, cards, charts)
│   └── screens/ (splash, authentication, dashboard, transactions, scanner, documents, analytics, budgets, predictions, chatbot, reports, notifications, profile)
```

## 🛠️ Development & Running Commands

Initialize & Get Dependencies:
```bash
flutter pub get
```

Code Analysis:
```bash
flutter analyze
```

Run Automated Tests:
```bash
flutter test
```

Run Web Application:
```bash
flutter run -d chrome --web-port=3000
```

Run Mobile Application (Android):
```bash
flutter run
```

Build Release Versions:
```bash
flutter build web --release
flutter build apk --release
```
