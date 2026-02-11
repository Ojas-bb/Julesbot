# Jules Command Center

The **Jules Command Center** is a Cyberpunk-themed Flutter application designed for secure management of your tasks and sessions. It features a dark neon interface and integrates with Google's Gemini AI to analyze your directives.

## Features

- **Cyberpunk UI**: A sleek, dark interface with neon blue accents (`#0D1117`).
- **Secure Settings**: Safely store your `Jules API Key` and `Gemini API Key` using encrypted storage.
- **Session Monitoring**: View active sessions fetched from the Jules network.
- **AI Task Analysis**: Input new tasks and receive instant priority analysis powered by Gemini AI.
- **Automated Builds**: The app is automatically built into an APK and Windows executable on every push to the `Main` branch.

## Getting Started

### Prerequisites

- Flutter SDK
- Android Studio or VS Code with Flutter extensions
- A Google Gemini API Key

### Installation

1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run` to launch the app on your connected device or emulator.

## How to Download the App

This project uses **GitHub Actions** to automatically build the Android APK and Windows application. You do not need to build it manually if you just want to install it.

### Android
1. Go to the **Actions** tab in this GitHub repository.
2. Click on the latest workflow run titled **"Build APK"**.
3. Scroll down to the **Artifacts** section at the bottom of the page.
4. Click on **`jules-command-center-apk`** to download the zip file.
5. Extract the zip file to find `app-release.apk`.
6. Transfer the APK to your Android device and install it.

### Windows
1. Go to the **Actions** tab in this GitHub repository.
2. Click on the latest workflow run titled **"Build Windows App"**.
3. Scroll down to the **Artifacts** section at the bottom of the page.
4. Click on **`jules-command-center-windows`** to download the zip file.
5. Extract the zip file.
6. Run the executable (e.g., `jules_command_center.exe`) found inside the extracted folder.

## Configuration

To use the AI features, you must enter your API keys in the app:

1. Tap the **Secure Settings** icon (shield) in the top right corner.
2. Enter your **Jules API Key** and **Gemini API Key**.
3. Tap **SAVE ENCRYPTED**.
