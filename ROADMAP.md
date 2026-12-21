# Roadmap

* Desktop
   * Running in the tray

* Notifications
   * Several reminders per cycle
   * Quiet hours

* UI
   * Improved task visualization (e.g., progress bars, color coding)
   * Customizable themes and layouts
   * Responsive design for mobile and desktop
   * Arknights-style task and reward dialogs
   * Bundle Arknights-style fonts
   * Readable developer JSON viewer in dark theme

* Logic
   * Allow more than 3 weights for tasks

* Localization
   * Move hard-coded UI strings to the localization package

* Documentation
   * Update vision.md and domain_structure.md for the UI layer and theme changes
   * Record the Arknights theme decision in documentation/adr/
   * Describe config_example.dart setup in HOWTO.md

* Testing
   * Device tests of release builds: APK on an Android device, EXE on Windows
      * Scheduled notifications and reminders, including a completed cycle and a restart without opening the weekly tab
      * Windows toasts while the application is closed (not MSIX-packaged)
      * Notification taps opening the tab of their cycle, also when the tap launches the application
      * Task resets at midnight while the application stays open or in the background

* Publishing
   * Change applicationId in build.gradle.kts and the Windows notification app identity (`Com.DailyTasks.App`); changing the latter resets the Windows notification preferences of the app
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically

* Cross-platform
   * Current focus: Android and Windows
   * iOS and macOS notifications (Darwin initialization, permission request)
   * Linux notifications (no scheduling support in the plugin)