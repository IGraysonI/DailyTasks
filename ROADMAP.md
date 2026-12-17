# Roadmap

* Desktop
   * Running in the tray

* Notifications
   * Verify scheduled toasts on Windows when the application is closed (not MSIX-packaged)
   * Configurable notification times (start of day/week at 09:00, reminders at 20:00 and Sunday 18:00)

* UI
   * Improved task visualization (e.g., progress bars, color coding)
   * Customizable themes and layouts
   * Responsive design for mobile and desktop
   * Progress bar support for total task weight above 15
   * Confirmation dialog for "Delete all" actions
   * Fix goal weight input in reward dialogs (controller recreated on rebuild)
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

* Publishing
   * Change applicationId in build.gradle.kts and the Windows notification app identity (`Com.DailyTasks.App`); changing the latter resets the Windows notification preferences of the app
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically

* Cross-platform
   * Current focus: Android and Windows
   * iOS and macOS notifications (Darwin initialization, permission request)
   * Linux notifications (no scheduling support in the plugin)