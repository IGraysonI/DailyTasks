# Roadmap

* Desktop
   * Running in the tray

* Notifications
   * Separate runtime permission status from stored settings; stop the permission dialog from reopening
   * Treat the notification permission as granted on Windows (no permission API)
   * Check for notification permissions when notifications are turned on
   * Stop the droppable handler from silently dropping notification operations
   * OS-scheduled notifications (`zonedSchedule`, time zone setup, inexact scheduling; drop `USE_EXACT_ALARM`)
   * Notification for start of the new day/week
   * Reminders: scope decision in documentation/adr/, then implementation
   * Open the relevant screen on notification tap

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
   * Change applicationId in build.gradle.kts
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically

* Cross-platform
   * Current focus: Android and Windows
   * iOS and macOS notifications (Darwin initialization, permission request)
   * Linux notifications (no scheduling support in the plugin)