// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'localization.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LocalizationEn extends Localization {
  LocalizationEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Daily Tasks';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDeleteAll => 'Delete all';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get errorLoad => 'Couldn\'t load the data';

  @override
  String get errorSave => 'Couldn\'t save the changes';

  @override
  String get errorDelete => 'Couldn\'t delete';

  @override
  String get tasksEmpty => 'No tasks';

  @override
  String get tasksResetAll => 'Reset all';

  @override
  String taskWeightTag(int weight) {
    return 'weight $weight';
  }

  @override
  String get taskComplete => 'Complete';

  @override
  String get taskCompleted => 'Completed';

  @override
  String get taskDialogAddTitle => 'Add task';

  @override
  String get taskDialogEditTitle => 'Edit task';

  @override
  String get taskDialogTitleLabel => 'Title';

  @override
  String get taskDialogTitleRequired => 'Please enter the task title';

  @override
  String get taskDialogDescriptionLabel => 'Description';

  @override
  String get taskDialogWeightLabel => 'Weight';

  @override
  String dailyTasksTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Tasks for $dateString';
  }

  @override
  String get dailyTasksDeleteAllTitle => 'Delete all daily tasks?';

  @override
  String get dailyTasksDeleteAllMessage => 'All daily tasks will be permanently deleted. This cannot be undone.';

  @override
  String get weeklyTasksTitle => 'Tasks for the week';

  @override
  String get weeklyTasksDeleteAllTitle => 'Delete all weekly tasks?';

  @override
  String get weeklyTasksDeleteAllMessage => 'All weekly tasks will be permanently deleted. This cannot be undone.';

  @override
  String get rewardsEmpty => 'No rewards';

  @override
  String rewardsProgress(int completed, int total) {
    return 'PROGRESS  $completed / $total';
  }

  @override
  String get rewardsAdd => 'Add reward';

  @override
  String get rewardsRefresh => 'Refresh rewards';

  @override
  String get rewardsDeleteAll => 'Delete all rewards';

  @override
  String rewardSetLabel(String number) {
    return 'reward set - $number';
  }

  @override
  String get rewardCompleted => 'Completed';

  @override
  String get rewardUnreachable => 'Unreachable';

  @override
  String get rewardWeightUnit => 'WT';

  @override
  String get rewardDialogAddTitle => 'Add reward';

  @override
  String get rewardDialogEditTitle => 'Edit reward';

  @override
  String get rewardDialogTitleLabel => 'Title';

  @override
  String get rewardDialogTitleRequired => 'Please enter the reward title';

  @override
  String get rewardDialogDescriptionLabel => 'Description';

  @override
  String get rewardDialogGoalLabel => 'Goal: weight of completed tasks';

  @override
  String get rewardDialogGoalRequired => 'Please enter the reward goal';

  @override
  String get rewardDialogGoalInvalid => 'Please enter a valid reward goal';

  @override
  String rewardDialogTotalWeight(int weight) {
    return 'Weight of all tasks: $weight';
  }

  @override
  String rewardDialogTotalWeightBelowGoal(int weight) {
    return 'Weight of all tasks: $weight. Not reachable yet';
  }

  @override
  String get dailyRewardsDeleteAllTitle => 'Delete all daily rewards?';

  @override
  String get dailyRewardsDeleteAllMessage => 'All daily rewards will be permanently deleted. This cannot be undone.';

  @override
  String get weeklyRewardsDeleteAllTitle => 'Delete all weekly rewards?';

  @override
  String get weeklyRewardsDeleteAllMessage => 'All weekly rewards will be permanently deleted. This cannot be undone.';

  @override
  String get homeDailyTab => 'Daily';

  @override
  String get homeWeeklyTab => 'Weekly';

  @override
  String get homeCustomTab => 'Custom';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsThemeGroup => 'Theme';

  @override
  String get settingsThemeMode => 'Theme mode';

  @override
  String settingsThemeModeCurrent(String brightness) {
    return 'In use: $brightness';
  }

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsLanguageGroup => 'Language';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDescription => 'Language of the application.';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get languageName => 'English';

  @override
  String get settingsNotificationsGroup => 'Notifications';

  @override
  String get settingsDayStart => 'Start of day';

  @override
  String settingsDayStartDescription(String time) {
    return 'A notification at $time when a new day starts.';
  }

  @override
  String get settingsWeekStart => 'Start of week';

  @override
  String settingsWeekStartDescription(String time) {
    return 'A notification on Monday at $time when a new week starts.';
  }

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String get settingsDailyReminderDescription => 'Every day while daily tasks are unfinished.';

  @override
  String get settingsWeeklyReminder => 'Weekly reminder';

  @override
  String get settingsWeeklyReminderDescription => 'On Sunday while weekly tasks are unfinished.';

  @override
  String get settingsCustomReminders => 'Custom task reminders';

  @override
  String get settingsCustomRemindersDescription => 'At the time set in a task and on the last day of a category.';

  @override
  String get settingsAddReminderTime => 'Add time';

  @override
  String get settingsRemoveReminderTime => 'Remove time';

  @override
  String get settingsResetGroup => 'Task reset';

  @override
  String get settingsResetDaily => 'Reset daily tasks';

  @override
  String get settingsResetDailyDescription => 'Mark daily tasks as not completed when a new day starts.';

  @override
  String get settingsResetWeekly => 'Reset weekly tasks';

  @override
  String get settingsResetWeeklyDescription => 'Mark weekly tasks as not completed when a new week starts.';

  @override
  String get settingsAboutGroup => 'About';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get settingsLicensesDescription => 'Libraries and fonts used in the application.';

  @override
  String get notificationRequestTitle => 'Enable notifications';

  @override
  String get notificationRequestMessage =>
      'The application reminds you of the start of the day and the week and of unfinished tasks.';

  @override
  String get notificationRequestLater => 'Not now';

  @override
  String get notificationRequestAllow => 'Allow';

  @override
  String get notificationDayStartTitle => 'New day';

  @override
  String get notificationDayStartBody => 'Your daily tasks are ready.';

  @override
  String get notificationWeekStartTitle => 'New week';

  @override
  String get notificationWeekStartBody => 'Your weekly tasks are ready.';

  @override
  String get notificationDailyReminderTitle => 'Daily tasks';

  @override
  String get notificationDailyReminderBody => 'You have unfinished daily tasks.';

  @override
  String get notificationWeeklyReminderTitle => 'Weekly tasks';

  @override
  String get notificationWeeklyReminderBody => 'You have unfinished weekly tasks.';

  @override
  String get notificationTaskBody => 'It is time for this task.';

  @override
  String get notificationCategoryEndBody => 'Today is the last day of this category.';

  @override
  String get notificationFirstTitle => 'Notifications are on';

  @override
  String get notificationFirstBody => 'Task reminders will appear here.';

  @override
  String get customTasksAddTask => 'Add task';

  @override
  String get customTasksAddCategory => 'Add category';

  @override
  String get customTasksAll => 'All';

  @override
  String get customTasksAllTitle => 'All tasks';

  @override
  String get customTasksNoCategory => 'No category';

  @override
  String get customTasksCategories => 'Categories';

  @override
  String customTasksCompleted(int count) {
    return 'Completed ($count)';
  }

  @override
  String get customTasksDeleteCompleted => 'Delete completed';

  @override
  String customTasksDeleteCompletedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed tasks will be deleted.',
      one: '$count completed task will be deleted.',
    );
    return '$_temp0';
  }

  @override
  String customTasksShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String customTasksCompletedCategories(int count) {
    return 'Completed categories ($count)';
  }

  @override
  String get customTasksReopen => 'Reopen';

  @override
  String customTasksNext(String title) {
    return 'Next: $title';
  }

  @override
  String get customTasksNothingToDo => 'No unfinished tasks';

  @override
  String customTasksUntil(String date) {
    return 'until $date';
  }

  @override
  String get customTasksToday => 'Today';

  @override
  String get customTasksOverdue => 'Overdue';

  @override
  String customTasksEndsToday(String title) {
    return '\"$title\" ends today';
  }

  @override
  String customTasksEnded(String title, String date) {
    return '\"$title\" ended on $date';
  }

  @override
  String get customTasksCompleteCategory => 'Complete';

  @override
  String get customTasksChangeDate => 'Change date';

  @override
  String get customTaskDialogTimeLabel => 'When';

  @override
  String get customTaskDialogTimeNone => 'No time';

  @override
  String get customTaskDialogTimeRemove => 'Remove the time';

  @override
  String get customTaskDialogCategoryLabel => 'Category';

  @override
  String get customTaskDialogNewCategory => '+ New category';

  @override
  String get customTaskDialogNewCategoryLabel => 'New category name';

  @override
  String get categoryDialogAddTitle => 'New category';

  @override
  String get categoryDialogEditTitle => 'Edit category';

  @override
  String get categoryDialogNameLabel => 'Name';

  @override
  String get categoryDialogNameRequired => 'Please enter the category name';

  @override
  String get categoryDialogEndDateLabel => 'End date';

  @override
  String get categoryDialogEndDateNone => 'Not set';

  @override
  String get categoryDialogEndDateRemove => 'Remove date';

  @override
  String get categoryDeleteTitle => 'Delete category?';

  @override
  String categoryDeleteMessage(String title, int count) {
    return 'Tasks in \"$title\": $count. Delete them with the category, or keep them without one.';
  }

  @override
  String get categoryDeleteKeepTasks => 'Keep tasks';

  @override
  String get categoryDeleteWithTasks => 'Delete with tasks';
}
