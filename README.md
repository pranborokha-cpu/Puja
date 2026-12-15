# All Tools - Utility App Starter (Flutter + AdMob + GitHub Actions)

An All-in-One Utility App starter template featuring:
- **Terms & Conditions** onboarding modal on first launch
- **Home Screen** with Search, Shortcuts, Categories sidebar + Grid, Dark Mode, and "Get 2 Days of Premium" card
- **Rewarded Ads -> Temporary Ad-Free** logic (watch 3 rewarded ads to unlock 2 Days Ad-Free)
- **Ads Free Screen** with 1-Year & Lifetime upgrade cards
- **Working Starter Tools** (Random Picker, Word & Character Counter)
- **GitHub Actions Workflow** (`.github/workflows/build-apk.yml`) to automatically build a release APK on every push

## How to Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit: All Tools utility app starter"
git branch -M main
git remote add origin https://github.com/<YOUR_USERNAME>/<YOUR_REPO>.git
git push -u origin main
```

## Setup Notes
1. Replace the Google Test AdMob IDs in `lib/services/ad_free_service.dart` and `android/app/src/main/AndroidManifest.xml` with your real AdMob IDs before publishing to Google Play.
2. Run `flutter create --platforms=android .` locally if you want to test on a device, or push to GitHub so GitHub Actions generates the Android platform files and builds `app-release.apk` automatically.
