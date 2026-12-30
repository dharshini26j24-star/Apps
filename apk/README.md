# LICENSIA Production Android Release APK

| Field | Value |
| :--- | :--- |
| **Artifact** | `licensia-v1.0.0-release.apk` |
| **Application ID** | `com.licensia.app` |
| **Version** | `1.0.0+1` |
| **Minimum Android SDK** | API 23 (Android 6.0 Marshmallow) |
| **File Size** | `55.2 MB` (`57,884,052` bytes) |
| **SHA-256** | `0EB31FE27B0BE2EE2783FB858AF6A3145E99BC34DF28588FAB362B118D6C10F2` |

## Installation

### On Device
1. Transfer `licensia-v1.0.0-release.apk` to your Android phone or tablet.
2. Tap the APK file and enable **Install unknown apps** if requested.
3. Tap **Install**, then open **LICENSIA**.

### Via ADB
```bash
adb install -r apk/licensia-v1.0.0-release.apk
```

## Rebuild Command
```bash
cd Source-Code
flutter build apk --release
```
