# Firebase Setup Instructions

## Current Configuration
- **Project ID**: `split-expense-2c469`
- **Android Package Name**: `com.splitter.split`
- **iOS Bundle ID**: `com.splitter.split`

## Important: Package Name Mismatch Fix

The `google-services.json` file has been updated to use package name `com.splitter.split`, but you need to ensure your Firebase project has an Android app registered with this package name.

### Steps to Fix:

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Select your project**: `split-expense-2c469`
3. **Go to Project Settings** (gear icon)
4. **Under "Your apps" section**:
   - Check if there's an Android app with package name `com.splitter.split`
   - If not, click "Add app" → Android
   - Enter package name: `com.splitter.split`
   - Download the new `google-services.json`
   - Replace the file at `android/app/google-services.json`

5. **For iOS** (if needed):
   - Add an iOS app with bundle ID: `com.splitter.split`
   - Download `GoogleService-Info.plist`
   - Place it at `ios/Runner/GoogleService-Info.plist`

## Alternative: Use FlutterFire CLI

If you have FlutterFire CLI installed:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=split-expense-2c469
```

This will automatically generate the correct `firebase_options.dart` file.

## Current Status

✅ Firebase options file updated with correct API key
✅ Package name in google-services.json updated
⚠️ Need to verify/register app in Firebase Console with package name `com.splitter.split`

