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

## Create config.dart

`packages/ui/lib/src/constant/config.dart` is ignored by git, and the project does not build without it. Create it once after cloning, from the template next to it (from the repository root, PowerShell):

```powershell
Copy-Item packages/ui/lib/src/constant/config_example.dart packages/ui/lib/src/constant/config.dart
[guid]::NewGuid()
```

Replace the zeros in the default value of `windowsGuid` with the generated GUID and keep it from then on: Windows uses it to open the application from a notification. The other defaults are enough to build and run.

Single values can be changed for one build without editing the file:

```bash
flutter run --dart-define=WINDOWS_GUID=<guid>
```

When a new value is added to `config.dart`, add it to `config_example.dart` in the same commit: CI builds from the template.

## Build release versions

The application id is `com.grayson.dailytasks` on Android and the notification app id on Windows. Changing either makes a different application for the system: on Android the installed data and the notification permission stay with the old id, on Windows the notification preferences are reset.

### Android (APK)

Create the release key once and keep it outside the repository; losing it means updates can no longer be installed over the existing application. `keytool` comes with the JDK bundled in Android Studio and is not on `PATH`; it does not create the target folder (PowerShell):

```powershell
New-Item -ItemType Directory -Force C:\Users\<user>\keys
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore C:/Users/<user>/keys/dailytasks-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias dailytasks
```

It asks for the store password, the owner details and the key password; Enter at the key password prompt reuses the store password.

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

The build runs on the JDK bundled with Android Studio (Java 25) with Gradle 9.5.0, Android Gradle plugin 9.3.1 and Kotlin 2.4.20, the versions of the Flutter templates. Plugins that apply the Kotlin Gradle plugin themselves are reported as a warning during the build; future Flutter versions will reject them, so update such plugins when the warning appears.

### Windows (EXE)

```bash
cd app
flutter build windows --release
# build/windows/x64/runner/Release/daily_tasks.exe
```

The whole `Release` folder is the application: copy it entirely, the EXE does not run alone.

### Prepare the release files

The process is in `documentation/workflow.md`, "Releases". On main, at the tag of the release (PowerShell, from the repository root; replace the version):

```powershell
$version = '0.1.0'
cd app
dart run build_runner build   # the version shown in the application comes from generated code
flutter build apk --release
flutter build windows --release
New-Item -ItemType Directory -Force build\release
Copy-Item build\app\outputs\flutter-apk\app-release.apk "build\release\DailyTasks-$version.apk"
Compress-Archive -Force build\windows\x64\runner\Release\* "build\release\DailyTasks-$version-windows.zip"
```

`flutter clean` deletes `app/build` with these files.
