# How to...

## Initialize the Firebase

```bash
npm install -g firebase-tools
firebase login
firebase init
dart pub global activate flutterfire_cli
flutterfire configure \
	-i tld.domain.app \
	-m tld.domain.app \
	-a tld.domain.app \
	-p project \
	-e email@gmail.com \
	-o lib/src/common/constant/firebase_options.g.dart
```

## Drop the Flutter cache

Clear the dart cache and flutter cache.

```bash
nohup bash -c 'rm -rf ~/.pub-cache $PUB_CACHE \
  && cd $(dirname -- $(which flutter)) \
  && git clean -fdx' > /dev/null 2>&1 &
```

macOS:

```zsh
rm -rf ~/.pub-cache ~/.dart ~/.dartServer $PUB_CACHE
```

Windows:

```cmd
del C:\Users\<user>\AppData\Local\.dartServer
```

And set up it again.

```bash
yes | flutter doctor --android-licenses
```

## Update platform code

```bash
flutter create -t app --project-name "flutter_template_name" --org "dev.flutter.template" --description "flutter_template_description" --platform=android,ios,macos,windows,linux,web --overwrite .
```

## Build release versions

The application id is `com.grayson.dailytasks` on Android and the notification app id on Windows. Changing either makes a different application for the system: on Android the installed data and the notification permission stay with the old id, on Windows the notification preferences are reset.

### Android (APK)

Create the release key once and keep it outside the repository; losing it means updates can no longer be installed over the existing application:

```bash
keytool -genkey -v -keystore C:/Users/<user>/keys/dailytasks-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias dailytasks
```

Create `app/android/key.properties` (ignored by git):

```properties
storePassword=<store password>
keyPassword=<key password>
keyAlias=dailytasks
storeFile=C:/Users/<user>/keys/dailytasks-release.jks
```

A relative `storeFile` is resolved from `app/android/app`. Without `key.properties` the release build is signed with the debug key; such a build cannot be updated by a properly signed one without uninstalling it first.

```bash
cd app
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

Gradle 8.13 does not run on Java 25, which the latest Android Studio bundles. Point Flutter to a JDK 17 or 21: `flutter config --jdk-dir="<path to JDK>"`.

### Windows (EXE)

```bash
cd app
flutter build windows --release
# build/windows/x64/runner/Release/daily_tasks.exe
```

The whole `Release` folder is the application: copy it entirely, the EXE does not run alone.
