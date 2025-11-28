# Quick Fix: Google Sign-In Error

## ⚠️ Current Error
You're seeing: "Google Sign-In Configuration Error"

## ✅ Quick Fix (5 minutes)

### Step 1: Add SHA-1 to Firebase (2 min)
1. Open: https://console.firebase.google.com/
2. Select project: **split-expense-2c469**
3. Click **⚙️ Settings** → **Project settings**
4. Scroll to **Your apps** → Find **Android app** (`com.splitter.split`)
5. Click **"Add fingerprint"**
6. Paste this SHA-1:
   ```
   5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55
   ```
7. Click **Save**

### Step 2: Enable Google Sign-In (1 min)
1. In Firebase Console, go to **Authentication**
2. Click **Sign-in method** tab
3. Find **Google** → Click it
4. Toggle **Enable**
5. Enter your **Support email**
6. Click **Save**

### Step 3: Download & Update (1 min)
1. Go back to **Project Settings**
2. Under **Your apps** → Android app
3. Click **"Download google-services.json"**
4. Replace the file at: `android/app/google-services.json`

### Step 4: Rebuild (1 min)
```bash
cd split
flutter clean
flutter run
```

## ⏱️ Important
- Wait **2-5 minutes** after making changes in Firebase Console
- Changes need time to propagate to Google's servers

## ✅ Verification Checklist
- [ ] SHA-1 fingerprint added to Firebase Console
- [ ] Google Sign-In enabled in Authentication
- [ ] Support email entered
- [ ] Updated `google-services.json` downloaded
- [ ] App rebuilt with `flutter clean && flutter run`
- [ ] Waited 2-5 minutes after Firebase changes

## 🔍 Current Configuration
- **Project ID:** `split-expense-2c469`
- **Package Name:** `com.splitter.split`
- **SHA-1 (Debug):** `5F:2B:10:91:73:ED:D6:D3:14:4B:FC:76:2F:6B:05:75:57:74:67:55`

## ❓ Still Not Working?
1. **Verify project ID matches:** Check that Firebase Console shows `split-expense-2c469`
2. **Check package name:** Must be exactly `com.splitter.split`
3. **Clear app data:** `adb shell pm clear com.splitter.split`
4. **Check GOOGLE_SIGNIN_SETUP.md** for detailed troubleshooting

