# 🛍️ Spotted Merchant App

A modern Flutter merchant dashboard application for managing WhatsApp messaging, templates, and business analytics.

![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

- **📊 Dashboard** - Beautiful analytics dashboard with stats cards, weekly metrics, and business overview
- **💬 Message Logs** - View and manage WhatsApp message history with filtering and search
- **📝 Templates** - Create, edit, and manage message templates with approval workflow
- **📤 Send Messages** - Send WhatsApp messages using approved templates
- **⚙️ Settings** - Theme customization (Light/Dark/System mode) and app preferences

## 📱 Screenshots

| Dashboard | Settings |
|-----------|----------|
| Warm cream UI with stat cards | Theme mode toggle |

## 🛠️ Tech Stack

### Core
- **Flutter** ^3.10.4 - UI framework
- **Dart** ^3.10.4 - Programming language

### State Management
- **flutter_riverpod** ^2.4.9 - Reactive state management

### UI & Design
- **google_fonts** ^6.1.0 - Premium typography (Inter, Outfit)
- **cupertino_icons** ^1.0.8 - iOS-style icons
- **fl_chart** ^0.66.0 - Beautiful charts for analytics

### Utilities
- **intl** ^0.19.0 - Date/time formatting and internationalization

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point & navigation
├── data/
│   └── mock_data.dart        # Sample data for development
├── models/
│   ├── message_log.dart      # Message log model
│   └── template.dart         # Template model
├── providers/
│   ├── providers.dart        # Riverpod providers
│   └── theme_provider.dart   # Theme state management
├── screens/
│   ├── dashboard_screen.dart     # Analytics dashboard
│   ├── message_logs_screen.dart  # Message history
│   ├── templates_screen.dart     # Template management
│   ├── template_form_screen.dart # Create/edit templates
│   ├── send_message_screen.dart  # Send messages
│   └── settings_screen.dart      # App settings
├── theme/
│   └── app_theme.dart        # Light & dark themes
└── widgets/
    ├── message_tile.dart     # Message list item
    ├── stat_card.dart        # Statistics card
    ├── status_badge.dart     # Status indicator
    └── template_card.dart    # Template list item
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ^3.10.4
- Dart SDK ^3.10.4
- iOS Simulator / Android Emulator / Physical Device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd merchant_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Build for Production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## 🎨 Design System

### Colors
- **Primary Green**: `#25D366` (WhatsApp-inspired)
- **Purple Accent**: `#8B7CF5` (Featured cards)
- **Background Light**: `#FAF8F3` (Warm cream)
- **Background Dark**: `#121212`

### Typography
- **Headlines**: Outfit (bold, modern)
- **Body Text**: Inter (clean, readable)

### Theme Support
- ☀️ Light Mode
- 🌙 Dark Mode
- 🔄 System Mode (follows device settings)

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | ^2.4.9 | State management |
| google_fonts | ^6.1.0 | Typography |
| cupertino_icons | ^1.0.8 | Icons |
| fl_chart | ^0.66.0 | Charts |
| intl | ^0.19.0 | Formatting |

## 🧪 Development

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

### Format Code
```bash
dart format lib/
```

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

Made with ❤️ using Flutter
