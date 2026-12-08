# Roadmap

* Desktop
   * Running in the tray

* Notifications
   * Ability to receive reminders
   * Notification for start of the new day/week
   * Check for notification permissions when notifications are turned on
   * Ask for notification permissions on app first launch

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

* Testing
   * Unit tests for all features
   * Unit tests for task weight sums and reward statuses (completed / unreachable / active)
   * Integration tests for critical user flows

* Documentation
   * Update vision.md and domain_structure.md for the UI layer and theme changes
   * Record the Arknights theme decision in documentation/adr/
   * Describe config_example.dart setup in HOWTO.md

* Publishing
   * Change applicationId in build.gradle.kts
   * Support for publishing to app stores (e.g., Google Play, Microsoft Store)
   * Generate release notes automatically
