# Roadmap

* Desktop
   * Running in the tray

* UI
   * Improved task visualization (e.g., progress bars, color coding)
   * Customizable themes and layouts
   * Responsive design for mobile and desktop
   * Readable developer JSON viewer in dark theme

* Logic
   * Allow more than 3 weights for tasks
   * During creation of new reward show total weight of all tasks

* Testing
   * Device tests of release builds: APK on an Android device, EXE on Windows
      * Weekly reminder after a restart without opening the weekly tab, with all weekly tasks completed
      * Windows: a tap on a notification with the application closed, minimized and behind another window

* Publishing
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically

* Synchronization
   * Have a single source of truth for the task state, synchronized across devices and platforms

* Cross-platform
   * Current focus: Android and Windows
   * iOS and macOS notifications (Darwin initialization, permission request)
   * Linux notifications (no scheduling support in the plugin)
