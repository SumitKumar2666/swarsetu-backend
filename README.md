# SwarSetu App

A real-time voice translation Flutter application that bridges communication gaps across different languages.

## Features

- User authentication (signup/login)
- Language preference selection
- Real-time voice calls with translation
- WebRTC-based peer-to-peer communication
- Support for 7 languages (English, Spanish, French, German, Hindi, Portuguese, Chinese)
- User presence and call status

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Chrome (for web development)

### Installation

1. Clone the repository:
```bash
git clone <your-repo-url>
cd swarsetu-app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure backend URL:
   - Edit `lib/config/app_config.dart`
   - Set `API_BASE_URL` and `SOCKET_URL` to your backend server

4. Run the app:
```bash
# For web
flutter run -d chrome

# For Android
flutter run -d android

# For iOS
flutter run -d ios
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── config/
│   └── app_config.dart       # Configuration constants
├── models/
│   ├── user.dart            # User model
│   └── call_session.dart    # Call session model
├── services/
│   ├── api_service.dart     # HTTP API service
│   ├── auth_service.dart    # Authentication service
│   ├── socket_service.dart  # WebSocket service
│   └── webrtc_service.dart  # WebRTC service
├── providers/
│   ├── auth_provider.dart   # Auth state management
│   └── call_provider.dart   # Call state management
├── screens/
│   ├── login_screen.dart    # Login page
│   ├── signup_screen.dart   # Signup page
│   ├── home_screen.dart     # Home/dashboard page
│   └── call_screen.dart     # Active call page
└── widgets/
    └── language_selector.dart # Language selection widget
```

## Configuration

### Backend Connection

Update `lib/config/app_config.dart`:

```dart
static const String API_BASE_URL = 'http://your-backend-url:3000';
static const String SOCKET_URL = 'http://your-backend-url:3000';
```

### Permissions

The app requires the following permissions:
- Microphone access (for voice calls)
- Internet access (for communication)

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## License

This project is licensed under the MIT License.
