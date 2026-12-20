# Noor Time (নূর টাইম) v1.1

## 1. Create project and copy files
    flutter create noor_time
Replace its `lib/` and `pubspec.yaml`, and copy `assets/` from this zip. Then `flutter pub get`.

## 2. Adhan audio (put these two files in `android/app/src/main/res/raw/`, create the folder)
- https://archive.org/download/adhan.notifications/Ahmed_al_Imadi_Adhan.mp3  -> save as `adhan.mp3`
- https://archive.org/download/adhan.notifications/Mishary_Rashid_al_Afasy_Fajr_Adhan.mp3 -> save as `adhan_fajr.mp3`
(Internet Archive item "adhan.notifications", Public Domain Mark. Check the licence page yourself before release.)

## 3. android/app/src/main/AndroidManifest.xml
Above `<application>`:
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
Inside `<application>`:
    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
      <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
      </intent-filter>
    </receiver>

## 4. android/app/build.gradle (needed by the notification plugin)
In `android { compileOptions { ... isCoreLibraryDesugaringEnabled true } }` and
`dependencies { coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4' }`

## Run / release
`flutter run`   |   `flutter build appbundle` (Play Store)   |   `flutter build apk --release` (Amazon, Aptoide)
