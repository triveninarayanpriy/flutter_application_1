# SEJULINK Production Build Guide

## ✅ Configuration Complete

All necessary files have been created and configured for production release:
- ✅ `android/key.properties` - Keystore configuration
- ✅ `android/app/build.gradle.kts` - Signing configuration with minification
- ✅ `android/app/proguard-rules.pro` - Code optimization rules
- ✅ `android/app/google-services.json` - Firebase configuration

## 🔑 Step 1: Generate Upload Keystore

**The keystore does NOT exist yet.** Run this command in PowerShell:

```powershell
keytool -genkey -v -keystore android\app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**When prompted, enter the following:**
- Keystore password: `sejulink2026`
- Re-enter password: `sejulink2026`
- First and last name: `Triveni` (or your name)
- Organizational unit: `Development`
- Organization: `SEJULINK`
- City/Locality: `Patna`
- State/Province: `Bihar`
- Country code: `IN`
- Confirm: `yes`
- Key password: `sejulink2026` (or press Enter to use same as keystore)

**⚠️ CRITICAL:** After generating, back up `android/app/upload-keystore.jks` to a secure location. If you lose this file, you cannot update your app on Play Store!

## 📦 Step 2: Build Production APK

Once the keystore is generated, build the FAT APK (universal, works on all Android devices):

```powershell
flutter build apk --release
```

**Alternative:** To build separate APKs per architecture (smaller downloads):
```powershell
flutter build apk --split-per-abi --release
```

## 📍 Output Location

The APK will be generated at:
```
build\app\outputs\flutter-apk\app-release.apk
```

**Size:** Approximately 20-40 MB (thanks to minification)

## 🚀 Distribution

### Option 1: Direct Share (Campus Testing)
Share `app-release.apk` directly via:
- WhatsApp
- Google Drive
- Telegram
- USB transfer

Users must enable "Install from Unknown Sources" in Android settings.

### Option 2: Google Play Console (Official Release)
1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app or select existing
3. Upload the APK to Internal Testing/Closed Testing first
4. After testing, promote to Production

## 🔒 Security Checklist

✅ **Keystore Protection:**
- `upload-keystore.jks` is in `.gitignore`
- `key.properties` is in `.gitignore`
- Never commit these files to Git
- Store backups in secure cloud storage (Google Drive, OneDrive)

✅ **Build Configuration:**
- `minifyEnabled: true` - Code optimization enabled
- `shrinkResources: true` - Removes unused resources
- ProGuard rules configured for Firebase and Flutter
- Release signing configured

## 📊 Version Management

Current version (from `pubspec.yaml`):
- Version name: `1.0.0+1`

To update version before building:
1. Open `pubspec.yaml`
2. Change `version: 1.0.0+1` to `version: 1.0.1+2` (increment both)
   - First number: User-visible version (1.0.1)
   - After +: Version code for Play Store (2)
3. Run `flutter clean` before building

## 🐛 Troubleshooting

### "keytool is not recognized"
- Ensure Java JDK is installed
- Add Java bin folder to PATH: `C:\Program Files\Java\jdk-XX\bin`

### Build fails with signing error
- Verify `android/app/upload-keystore.jks` exists
- Check passwords in `android/key.properties` match keystore
- Run `flutter clean` then build again

### APK size too large (>50MB)
- Already optimized with minification
- Consider using `--split-per-abi` for smaller per-device APKs
- Check if large assets are being included unnecessarily

## 📱 Testing Before Release

1. Install APK on multiple devices:
   - Different Android versions (8.0+)
   - Different screen sizes
   - Test on friends' phones

2. Critical features to test:
   - Firebase Authentication (Google Sign-In)
   - Marketplace listing creation
   - Chat functionality
   - Push notifications
   - Image uploads (ID verification, marketplace)
   - Location-based filtering

3. Performance check:
   - App launch time
   - Scroll smoothness
   - Image loading speed
   - Network error handling

## 🎯 Campus Launch Strategy

1. **Alpha Testing** (Week 1)
   - Share with 10-20 close friends
   - Gather initial feedback
   - Fix critical bugs

2. **Beta Testing** (Week 2)
   - Share in hostel WhatsApp groups
   - Target 100+ users
   - Monitor Firebase Crashlytics

3. **Official Launch** (Week 3+)
   - Announce on NIT Patna social media
   - Create promotional posters
   - Offer launch incentives (verified badges, etc.)

## 🔐 Important Credentials to Save

**Keystore:**
- File: `android/app/upload-keystore.jks`
- Password: `sejulink2026`
- Alias: `upload`
- Key password: `sejulink2026`

**Firebase:**
- Project ID: (check Firebase Console)
- Admin email: `ambitiousengineers@gmail.com`

Store these in a password manager (Bitwarden, 1Password) or encrypted document.

---

**Ready to build?** Run the keytool command above to generate the keystore, then execute `flutter build apk --release`!
