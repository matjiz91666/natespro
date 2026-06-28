# Nate's Production Pro

A Nate's Fine Foods branded Flutter Android app for blancher production calculations.

## Included features

- Navy/gold premium theme
- Nate's Fine Foods logo integrated
- Simplified blancher calculator
- Saved product library
- Product edit/delete/favorite
- Start production timer
- Production history
- Reports/settings screen
- Local offline storage using SharedPreferences
- GitHub Actions APK builder

## Calculator inputs

- Dry weight per feed
- Seconds per feed
- Growth rate / yield
- Finished cases needed
- Case weight
- Blancher cook duration

## Calculator result

Main result:

STOP FEEDING WHEN PACKED CASES REACH

Also shows:

- Remaining cases in blancher
- Cooked pounds per minute
- Dry pounds per minute
- Time from start to stop
- Total dry pounds fed
- Total cooked pounds

## Build from GitHub on your phone

1. Create a GitHub repository.
2. Upload these files and folders:

```text
lib/main.dart
assets/nates_logo.png
pubspec.yaml
README.md
.github/workflows/flutter_android.yml
```

3. Go to the Actions tab.
4. Tap `Build Flutter Android APK`.
5. Tap `Run workflow`.
6. Wait for the build.
7. Download the artifact named `Nates-Production-Pro-APK`.

## Important phone upload note

GitHub does not extract ZIP files automatically. You must upload the files/folders themselves.

If the `.github` folder does not upload because it is hidden, manually create this file in GitHub:

```text
.github/workflows/flutter_android.yml
```

Then paste the workflow code from this project.

## Install on Android

After downloading the APK:

1. Tap the APK.
2. Allow install from unknown sources if Android asks.
3. Install.

## Notes

This is Version 1.0. Future upgrades can add:

- PDF reports
- Excel/CSV export
- real notification alarms
- vibration
- multiple blanchers
- operator logins
- backup/restore
