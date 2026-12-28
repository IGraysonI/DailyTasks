# Roadmap

* Custom tasks (next): one-off tasks with categories; the tab itself is done (ADR `2026-12-28-custom-tasks`)
   * Times and reminders: set a time for a task and get a notification at that time, and on the end date of a category
   * Quiet hours, together with the reminders: a period of the day in which no notification is shown

* Desktop
   * Running in the tray
   * Open the Windows application from a notification while it is closed: register the EXE path in the registry (`HKCU\Software\Classes\CLSID\{windowsGuid}\LocalServer32`) and keep the tap until the controller listens

* UI
   * Improved task visualization (e.g., progress bars, color coding)
   * Customizable themes and layouts
   * Responsive design for mobile and desktop
   * Readable developer JSON viewer in dark theme

* Logic
   * Allow more than 3 weights for tasks

* Testing
   * Device tests of release builds: APK on an Android device, EXE on Windows
      * Weekly reminder after a restart without opening the weekly tab, with all weekly tasks completed

* Publishing
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically

* Synchronization
   * Have a single source of truth for the task state, synchronized across devices and platforms

* Cross-platform
   * Current focus: Android and Windows
   * iOS and macOS notifications (Darwin initialization, permission request)
   * Linux notifications (no scheduling support in the plugin)
