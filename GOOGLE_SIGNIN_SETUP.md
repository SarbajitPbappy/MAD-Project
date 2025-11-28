# Google Sign-In Setup Guide

## Error Code 10 (DEVELOPER_ERROR) Fix

If you're getting error code 10 when trying to sign in with Google, it means the OAuth client is not properly configured in Firebase Console.

## Step-by-Step Fix

### 1. Get Your SHA-1 Fingerprint

**For Debug Build:**
```bash
# On macOS/Linux
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1

# Your SHA-1: 5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55
```5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55

**For Release Build:**
```bash
keytool -list -v -keystore /path/to/your/keystore.jks -alias your-key-alias
```

### 2. Add SHA-1 to Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **split-expense-2c469**
3. Click the **Settings (gear icon)** → **Project settings**
4. Scroll down to **Your apps** section
5. Find your Android app (package: `com.splitter.split`)
6. Click **Add fingerprint**
7. Add your SHA-1 fingerprint:
   ```
   5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55
   ```
8. Click **Save**

### 3. Enable Google Sign-In in Firebase

1. In Firebase Console, go to **Authentication**
2. Click **Sign-in method** tab
3. Find **Google** in the list
4. Click on it and **Enable** it
5. Enter your **Support email** (your email address)
6. Click **Save**

### 4. Download Updated google-services.json

1. In Firebase Console → Project Settings
2. Under **Your apps**, find your Android app
3. Click **Download google-services.json**
4. Replace the file at: `android/app/google-services.json`

### 5. Verify OAuth Client Configuration

After adding SHA-1, Firebase automatically creates an OAuth client. The `google-services.json` should now have an `oauth_client` entry.

**Expected structure:**
```json
{
  "oauth_client": [
    {
      "client_id": "YOUR_CLIENT_ID.apps.googleusercontent.com",
      "client_type": 1,
      "android_info": {
        "package_name": "com.splitter.split",
        "certificate_hash": "YOUR_SHA1_HASH"
      }
    }
  ]
}
```

### 6. Rebuild the App

```bash
flutter clean
flutter pub get
flutter run
```

## Alternative: Use FlutterFire CLI

1. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. Configure Firebase:
   ```bash
   cd split
   flutterfire configure
   ```

3. Select your project and platforms
4. The CLI will automatically:
   - Add SHA-1 fingerprints
   - Configure OAuth clients
   - Update configuration files

## Troubleshooting

### Still Getting Error 10?

1. **Verify SHA-1 is added:**
   - Check Firebase Console → Project Settings → Your apps
   - Ensure SHA-1 fingerprint is listed

2. **Check Package Name:**
   - Must match exactly: `com.splitter.split`
   - Check in `android/app/build.gradle.kts`

3. **Wait a few minutes:**
   - Firebase changes can take 2-5 minutes to propagate

4. **Clear app data:**
   ```bash
   adb shell pm clear com.splitter.split
   ```

5. **Rebuild completely:**
   ```bash
   flutter clean
   cd android
   ./gradlew clean
   cd ..
   flutter pub get
   flutter run
   ```

### For Release Builds

When building for release, you need to add your **release keystore SHA-1** to Firebase Console as well.

## Current Configuration

- **Package Name:** `com.splitter.split`
- **Debug SHA-1:** `5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55`
- **Project ID:** `split-expense-2c469`

## Quick Checklist

- [ ] SHA-1 fingerprint added to Firebase Console
- [ ] Google Sign-In enabled in Firebase Authentication
- [ ] Support email set in Google Sign-In settings
- [ ] Updated `google-services.json` downloaded
- [ ] App rebuilt after changes
- [ ] Package name matches: `com.splitter.split`

