# Roadmap

* Notifications (next)
   * Several reminders per cycle: more than one reminder time for the daily and the weekly tasks, each skipped once all tasks of the cycle are completed
   * Quiet hours: a period of the day in which no notification is shown

* Custom tasks: one-off tasks next to the daily and weekly ones, e.g. "Buy groceries" or "Call mom". They do not repeat and have no cycle, weight or rewards
   * Step 1, tasks: a third tab to create, edit, complete and delete them. A task stays until it is deleted; completed tasks move to a separate "Completed" list
   * Step 2, categories: create, rename and delete categories, e.g. "Work" or "Personal", assign one to a task and filter the list by it
   * Step 3, times and reminders: set a time for a task or for a whole category and get a notification at that time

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
