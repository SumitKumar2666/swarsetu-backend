# SwarSetu Complete Setup Guide

This guide will help you set up and run both the backend and frontend of the SwarSetu real-time voice translation platform.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Backend Setup](#backend-setup)
3. [Frontend Setup](#frontend-setup)
4. [API Keys Configuration](#api-keys-configuration)
5. [Running the Application](#running-the-application)
6. [Testing the Application](#testing-the-application)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

### System Requirements

- **Node.js**: v16 or higher
- **npm**: v8 or higher
- **MongoDB**: v5 or higher
- **Redis**: v6 or higher (for WebSocket scaling)
- **Flutter**: v3.0 or higher (for mobile/web development)
- **Dart**: v3.0 or higher

### API Keys Required

You'll need API keys from the following services:

1. **Google Cloud Platform** - For Speech-to-Text
2. **OpenAI** - For text translation
3. **Cartesia.ai** - For Text-to-Speech

## Backend Setup

### 1. Clone the Repository

```bash
cd /home/user
git clone <your-backend-repo-url> swarsetu-backend
cd swarsetu-backend
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure Environment Variables

Create a `.env` file in the backend root directory:

```bash
cp .env.example .env
```

Edit the `.env` file with your configuration:

```env
# Database Configuration
MONGO_URL=mongodb://localhost:27017
DB_NAME=swarsetu

# JWT Configuration
JWT_SECRET=your_secure_random_jwt_secret_key_here

# Google Speech-to-Text API
GOOGLE_API_KEY=your_google_cloud_api_key
GOOGLE_API_URL=https://speech.googleapis.com/v1/speech:recognize

# OpenAI Translation API
OPENAI_API_KEY=your_openai_api_key
OPENAI_API_URL=https://api.openai.com/v1

# Cartesia.ai Text-to-Speech API
CARTESIA_API_KEY=your_cartesia_api_key
CARTESIA_API_URL=https://api.cartesia.ai

# Redis Configuration
REDIS_ENDPOINT=redis://localhost:6379
REDIS_PASSWORD=
RedisDbName=0

# Application Configuration
PORT=3000
NODE_ENV=development

# Frontend URL for CORS (comma-separated for multiple origins)
FRONTEND_URL=http://localhost:8080,http://localhost:3000
```

### 4. Start MongoDB

```bash
# On macOS with Homebrew
brew services start mongodb-community

# On Linux with systemd
sudo systemctl start mongod

# Or using Docker
docker run -d -p 27017:27017 --name mongodb mongo:latest
```

### 5. Start Redis

```bash
# On macOS with Homebrew
brew services start redis

# On Linux with systemd
sudo systemctl start redis

# Or using Docker
docker run -d -p 6379:6379 --name redis redis:latest
```

### 6. Build and Run the Backend

```bash
# Development mode
npm run start:dev

# Production mode
npm run build
npm run start:prod
```

The backend should now be running on `http://localhost:3000`

## Frontend Setup

### 1. Navigate to Frontend Directory

```bash
cd /home/user/swarsetu-app
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure Backend URL

Edit `lib/config/app_config.dart` and update the backend URLs:

```dart
class AppConfig {
  static const String API_BASE_URL = 'http://localhost:3000';  // Change to your backend URL
  static const String SOCKET_URL = 'http://localhost:3000';     // Change to your backend URL
  // ... rest of the file
}
```

For production, use your actual backend URL:

```dart
static const String API_BASE_URL = 'https://your-backend-domain.com';
static const String SOCKET_URL = 'https://your-backend-domain.com';
```

### 4. Platform-Specific Setup

#### For Web

```bash
flutter run -d chrome
```

#### For Android

1. Connect an Android device or start an emulator
2. Run:

```bash
flutter run -d android
```

#### For iOS

1. Open the iOS project in Xcode:

```bash
open ios/Runner.xcworkspace
```

2. Configure signing and run:

```bash
flutter run -d ios
```

## API Keys Configuration

### 1. Google Cloud Speech-to-Text

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create a new project or select an existing one
3. Enable the **Cloud Speech-to-Text API**
4. Create credentials (API Key)
5. Copy the API key to `.env` as `GOOGLE_API_KEY`

### 2. OpenAI API

1. Go to [OpenAI Platform](https://platform.openai.com)
2. Sign up or log in
3. Navigate to API Keys section
4. Create a new API key
5. Copy the API key to `.env` as `OPENAI_API_KEY`

### 3. Cartesia.ai API

1. Go to [Cartesia.ai](https://cartesia.ai)
2. Sign up for an account
3. Navigate to API Keys section
4. Create a new API key
5. Copy the API key to `.env` as `CARTESIA_API_KEY`

## Running the Application

### Step 1: Start the Backend

```bash
cd /home/user/swarsetu-backend
npm run start:dev
```

Verify the backend is running by visiting: `http://localhost:3000`

### Step 2: Start the Frontend

#### For Web Development:

```bash
cd /home/user/swarsetu-app
flutter run -d chrome --web-port 8080
```

#### For Mobile Development:

```bash
cd /home/user/swarsetu-app
flutter run
```

## Testing the Application

### 1. Create Test Users

Using the web app or a REST client, create two test users:

**User 1:**
```json
POST http://localhost:3000/user/signup
{
  "name": "Alice",
  "username": "alice",
  "email": "alice@example.com",
  "password": "password123",
  "preferredLanguage": "en"
}
```

**User 2:**
```json
POST http://localhost:3000/user/signup
{
  "name": "Bob",
  "username": "bob",
  "email": "bob@example.com",
  "password": "password123",
  "preferredLanguage": "es"
}
```

### 2. Test the Call Flow

1. Open two browser windows (or two mobile devices)
2. Log in as Alice in one window
3. Log in as Bob in the other window
4. In Alice's window, enter "bob" as the username and click "Call"
5. Bob should receive an incoming call notification
6. Bob clicks "Answer"
7. Both users should now be in an active call

### 3. Test Language Translation

1. While in a call, speak in your language
2. The other person should hear the translated audio in their preferred language

## Troubleshooting

### Backend Issues

#### MongoDB Connection Error

```bash
Error: connect ECONNREFUSED 127.0.0.1:27017
```

**Solution:** Make sure MongoDB is running:

```bash
# Check MongoDB status
brew services list | grep mongodb
# Or
sudo systemctl status mongod
```

#### Redis Connection Error

```bash
Error: Redis connection to localhost:6379 failed
```

**Solution:** Make sure Redis is running:

```bash
# Check Redis status
brew services list | grep redis
# Or
sudo systemctl status redis
```

#### CORS Error

```bash
Access to XMLHttpRequest has been blocked by CORS policy
```

**Solution:** Add your frontend URL to `FRONTEND_URL` in `.env`:

```env
FRONTEND_URL=http://localhost:8080,http://localhost:3000
```

### Frontend Issues

#### Package Not Found Error

```bash
Error: Could not find a file named "pubspec.yaml"
```

**Solution:** Make sure you're in the correct directory:

```bash
cd /home/user/swarsetu-app
flutter pub get
```

#### WebRTC Permission Error

```bash
NotAllowedError: Permission denied
```

**Solution:** Grant microphone permissions in your browser/device settings.

#### Socket Connection Failed

```bash
Socket connection failed: WebSocket error
```

**Solution:**
1. Verify backend is running
2. Check `API_BASE_URL` and `SOCKET_URL` in `lib/config/app_config.dart`
3. Ensure firewall allows WebSocket connections

### API Issues

#### Google Speech-to-Text Error

```bash
Error: Invalid API key
```

**Solution:**
1. Verify your Google API key is correct
2. Ensure Cloud Speech-to-Text API is enabled in Google Cloud Console
3. Check API quotas and billing

#### OpenAI Translation Error

```bash
Error: Rate limit exceeded
```

**Solution:**
1. Check your OpenAI usage limits
2. Consider upgrading your OpenAI plan
3. Implement rate limiting on the backend

#### Cartesia.ai TTS Error

```bash
Error: Voice not found
```

**Solution:**
1. Verify your Cartesia API key
2. Check available voices in your Cartesia account
3. Update voice IDs in `src/translation/translation.service.ts` if needed

## Production Deployment

### Backend Deployment

1. Set `NODE_ENV=production` in `.env`
2. Use a process manager like PM2:

```bash
npm install -g pm2
pm2 start dist/main.js --name swarsetu-backend
```

3. Use NGINX as a reverse proxy
4. Enable HTTPS with Let's Encrypt

### Frontend Deployment

#### Web Deployment

```bash
flutter build web --release
```

Deploy the `build/web` directory to your hosting service (Netlify, Vercel, Firebase Hosting, etc.)

#### Mobile App Deployment

**Android:**
```bash
flutter build apk --release
# Or for app bundle
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Support

For issues and questions:
- Backend GitHub Issues: `<your-backend-repo-url>/issues`
- Frontend GitHub Issues: `<your-frontend-repo-url>/issues`

## License

MIT License - See LICENSE file for details
