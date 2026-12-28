import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'localization_en.dart';
import 'localization_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Localization
/// returned by `Localization.of(context)`.
///
/// Applications need to include `Localization.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/localization.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Localization.localizationsDelegates,
///   supportedLocales: Localization.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Localization.supportedLocales
/// property.
abstract class Localization {
  Localization(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Localization of(BuildContext context) {
    return Localizations.of<Localization>(context, Localization)!;
  }

  static const LocalizationsDelegate<Localization> delegate = _LocalizationDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ru'), Locale('en')];

  /// Application name in the window title and the task switcher
  ///
  /// In ru, this message translates to:
  /// **'Daily Tasks'**
  String get title;

  /// Button that creates an item: dialog confirmation and toolbar action
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get commonAdd;

  /// Dialog confirmation that saves an edited item
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// Button that closes a dialog without changes
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// Item menu entry that opens the edit dialog
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get commonEdit;

  /// Item menu entry that deletes the item
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get commonDelete;

  /// Toolbar action and confirmation button that delete every item of a list
  ///
  /// In ru, this message translates to:
  /// **'Удалить все'**
  String get commonDeleteAll;

  /// Toolbar action that loads a list again
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get commonRefresh;

  /// Placeholder of an empty task list
  ///
  /// In ru, this message translates to:
  /// **'Задачи отсутствуют'**
  String get tasksEmpty;

  /// Toolbar action that marks every task of the list as not completed
  ///
  /// In ru, this message translates to:
  /// **'Сбросить все'**
  String get tasksResetAll;

  /// Tag of a task card with the task weight
  ///
  /// In ru, this message translates to:
  /// **'вес {weight}'**
  String taskWeightTag(int weight);

  /// Button of an incomplete task card that completes it
  ///
  /// In ru, this message translates to:
  /// **'Выполнить'**
  String get taskComplete;

  /// Button of a completed task card; a tap makes it incomplete again
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get taskCompleted;

  /// Title of the dialog that creates a task
  ///
  /// In ru, this message translates to:
  /// **'Добавить задачу'**
  String get taskDialogAddTitle;

  /// Title of the dialog that edits a task
  ///
  /// In ru, this message translates to:
  /// **'Редактировать задачу'**
  String get taskDialogEditTitle;

  /// Label of the task title field
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get taskDialogTitleLabel;

  /// Error of an empty task title
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название задачи'**
  String get taskDialogTitleRequired;

  /// Label of the optional task description field
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get taskDialogDescriptionLabel;

  /// Label of the task weight selector
  ///
  /// In ru, this message translates to:
  /// **'Вес'**
  String get taskDialogWeightLabel;

  /// Heading of the daily task list with today's date
  ///
  /// In ru, this message translates to:
  /// **'Задачи за {date}'**
  String dailyTasksTitle(DateTime date);

  /// Title of the confirmation before deleting every daily task
  ///
  /// In ru, this message translates to:
  /// **'Удалить все ежедневные задачи?'**
  String get dailyTasksDeleteAllTitle;

  /// Message of the confirmation before deleting every daily task
  ///
  /// In ru, this message translates to:
  /// **'Все ежедневные задачи будут удалены без возможности восстановления.'**
  String get dailyTasksDeleteAllMessage;

  /// Heading of the weekly task list
  ///
  /// In ru, this message translates to:
  /// **'Задачи на неделю'**
  String get weeklyTasksTitle;

  /// Title of the confirmation before deleting every weekly task
  ///
  /// In ru, this message translates to:
  /// **'Удалить все еженедельные задачи?'**
  String get weeklyTasksDeleteAllTitle;

  /// Message of the confirmation before deleting every weekly task
  ///
  /// In ru, this message translates to:
  /// **'Все еженедельные задачи будут удалены без возможности восстановления.'**
  String get weeklyTasksDeleteAllMessage;

  /// Placeholder of an empty reward list
  ///
  /// In ru, this message translates to:
  /// **'Награды отсутствуют'**
  String get rewardsEmpty;

  /// Heading of the reward panel: completed task weight of the total weight
  ///
  /// In ru, this message translates to:
  /// **'ПРОГРЕСС  {completed} / {total}'**
  String rewardsProgress(int completed, int total);

  /// Toolbar action that opens the dialog creating a reward
  ///
  /// In ru, this message translates to:
  /// **'Добавить награду'**
  String get rewardsAdd;

  /// Toolbar action that loads the rewards again
  ///
  /// In ru, this message translates to:
  /// **'Обновить награды'**
  String get rewardsRefresh;

  /// Toolbar action that deletes every reward of the panel
  ///
  /// In ru, this message translates to:
  /// **'Удалить все награды'**
  String get rewardsDeleteAll;

  /// Decorative label above a reward card with its position, padded to three digits
  ///
  /// In ru, this message translates to:
  /// **'набор наград - {number}'**
  String rewardSetLabel(String number);

  /// Stamp of a reward whose goal is reached
  ///
  /// In ru, this message translates to:
  /// **'Получена'**
  String get rewardCompleted;

  /// Stamp of a reward whose goal exceeds the total task weight
  ///
  /// In ru, this message translates to:
  /// **'Недостижима'**
  String get rewardUnreachable;

  /// Short unit under the goal weight of a reward card
  ///
  /// In ru, this message translates to:
  /// **'ВЕС'**
  String get rewardWeightUnit;

  /// Title of the dialog that creates a reward
  ///
  /// In ru, this message translates to:
  /// **'Добавить награду'**
  String get rewardDialogAddTitle;

  /// Title of the dialog that edits a reward
  ///
  /// In ru, this message translates to:
  /// **'Редактировать награду'**
  String get rewardDialogEditTitle;

  /// Label of the reward title field
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get rewardDialogTitleLabel;

  /// Error of an empty reward title
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите название награды'**
  String get rewardDialogTitleRequired;

  /// Label of the optional reward description field
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get rewardDialogDescriptionLabel;

  /// Label of the reward goal weight field
  ///
  /// In ru, this message translates to:
  /// **'Цель: вес выполненных задач'**
  String get rewardDialogGoalLabel;

  /// Error of an empty reward goal
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите цель награды'**
  String get rewardDialogGoalRequired;

  /// Error of a reward goal that is not a positive whole number
  ///
  /// In ru, this message translates to:
  /// **'Пожалуйста, введите корректную цель награды'**
  String get rewardDialogGoalInvalid;

  /// Title of the confirmation before deleting every daily reward
  ///
  /// In ru, this message translates to:
  /// **'Удалить все ежедневные награды?'**
  String get dailyRewardsDeleteAllTitle;

  /// Message of the confirmation before deleting every daily reward
  ///
  /// In ru, this message translates to:
  /// **'Все ежедневные награды будут удалены без возможности восстановления.'**
  String get dailyRewardsDeleteAllMessage;

  /// Title of the confirmation before deleting every weekly reward
  ///
  /// In ru, this message translates to:
  /// **'Удалить все еженедельные награды?'**
  String get weeklyRewardsDeleteAllTitle;

  /// Message of the confirmation before deleting every weekly reward
  ///
  /// In ru, this message translates to:
  /// **'Все еженедельные награды будут удалены без возможности восстановления.'**
  String get weeklyRewardsDeleteAllMessage;

  /// Home tab with the daily tasks and rewards
  ///
  /// In ru, this message translates to:
  /// **'Ежедневные задачи'**
  String get homeDailyTab;

  /// Home tab with the weekly tasks and rewards
  ///
  /// In ru, this message translates to:
  /// **'Еженедельные задачи'**
  String get homeWeeklyTab;

  /// Title of the settings screen and tooltip of the settings button
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// Settings group heading of the theme
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsThemeGroup;

  /// Title of the theme mode setting
  ///
  /// In ru, this message translates to:
  /// **'Режим темы'**
  String get settingsThemeMode;

  /// Subtitle of the theme mode setting with the brightness in use
  ///
  /// In ru, this message translates to:
  /// **'Сейчас: {brightness}'**
  String settingsThemeModeCurrent(String brightness);

  /// Theme mode that follows the system
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get settingsThemeModeSystem;

  /// Light theme mode and brightness
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get settingsThemeModeLight;

  /// Dark theme mode and brightness
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get settingsThemeModeDark;

  /// Settings group heading of the language
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguageGroup;

  /// Title of the language setting
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguage;

  /// Subtitle of the language setting
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса приложения.'**
  String get settingsLanguageDescription;

  /// Language selector entry that follows the device language
  ///
  /// In ru, this message translates to:
  /// **'Как на устройстве'**
  String get settingsLanguageSystem;

  /// Name of this file's language in that language, shown in the language selector
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageName;

  /// Settings group heading of the notifications
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get settingsNotificationsGroup;

  /// Title of the start of day notification setting
  ///
  /// In ru, this message translates to:
  /// **'Начало дня'**
  String get settingsDayStart;

  /// Subtitle of the start of day notification setting
  ///
  /// In ru, this message translates to:
  /// **'Уведомление в {time}, когда начинается новый день.'**
  String settingsDayStartDescription(String time);

  /// Title of the start of week notification setting
  ///
  /// In ru, this message translates to:
  /// **'Начало недели'**
  String get settingsWeekStart;

  /// Subtitle of the start of week notification setting
  ///
  /// In ru, this message translates to:
  /// **'Уведомление в понедельник в {time}, когда начинается новая неделя.'**
  String settingsWeekStartDescription(String time);

  /// Title of the daily reminder setting
  ///
  /// In ru, this message translates to:
  /// **'Напоминание о ежедневных задачах'**
  String get settingsDailyReminder;

  /// Subtitle of the daily reminder setting; the reminder times follow it
  ///
  /// In ru, this message translates to:
  /// **'Каждый день, пока ежедневные задачи не выполнены.'**
  String get settingsDailyReminderDescription;

  /// Title of the weekly reminder setting
  ///
  /// In ru, this message translates to:
  /// **'Напоминание о еженедельных задачах'**
  String get settingsWeeklyReminder;

  /// Subtitle of the weekly reminder setting; the reminder times follow it
  ///
  /// In ru, this message translates to:
  /// **'В воскресенье, пока еженедельные задачи не выполнены.'**
  String get settingsWeeklyReminderDescription;

  /// Button that adds one more reminder time
  ///
  /// In ru, this message translates to:
  /// **'Добавить время'**
  String get settingsAddReminderTime;

  /// Tooltip of the button that removes a reminder time
  ///
  /// In ru, this message translates to:
  /// **'Удалить время'**
  String get settingsRemoveReminderTime;

  /// Settings group heading of the task resets
  ///
  /// In ru, this message translates to:
  /// **'Сброс задач'**
  String get settingsResetGroup;

  /// Title of the daily reset setting
  ///
  /// In ru, this message translates to:
  /// **'Сбрасывать ежедневные задачи'**
  String get settingsResetDaily;

  /// Subtitle of the daily reset setting
  ///
  /// In ru, this message translates to:
  /// **'Отмечать ежедневные задачи невыполненными в начале нового дня.'**
  String get settingsResetDailyDescription;

  /// Title of the weekly reset setting
  ///
  /// In ru, this message translates to:
  /// **'Сбрасывать еженедельные задачи'**
  String get settingsResetWeekly;

  /// Subtitle of the weekly reset setting
  ///
  /// In ru, this message translates to:
  /// **'Отмечать еженедельные задачи невыполненными в начале новой недели.'**
  String get settingsResetWeeklyDescription;

  /// Settings group heading of the information about the application
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get settingsAboutGroup;

  /// Title of the row that opens the license page
  ///
  /// In ru, this message translates to:
  /// **'Лицензии'**
  String get settingsLicenses;

  /// Subtitle of the row that opens the license page
  ///
  /// In ru, this message translates to:
  /// **'Библиотеки и шрифты, использованные в приложении.'**
  String get settingsLicensesDescription;

  /// Title of the dialog asking for the notification permission
  ///
  /// In ru, this message translates to:
  /// **'Включите уведомления'**
  String get notificationRequestTitle;

  /// Explanation in the dialog asking for the notification permission
  ///
  /// In ru, this message translates to:
  /// **'Приложение напомнит о начале дня и недели и о невыполненных задачах.'**
  String get notificationRequestMessage;

  /// Button that closes the permission dialog without asking
  ///
  /// In ru, this message translates to:
  /// **'Не сейчас'**
  String get notificationRequestLater;

  /// Button that asks the system for the notification permission
  ///
  /// In ru, this message translates to:
  /// **'Разрешить'**
  String get notificationRequestAllow;

  /// Title of the scheduled start of day notification
  ///
  /// In ru, this message translates to:
  /// **'Новый день'**
  String get notificationDayStartTitle;

  /// Text of the scheduled start of day notification
  ///
  /// In ru, this message translates to:
  /// **'Ежедневные задачи готовы.'**
  String get notificationDayStartBody;

  /// Title of the scheduled start of week notification
  ///
  /// In ru, this message translates to:
  /// **'Новая неделя'**
  String get notificationWeekStartTitle;

  /// Text of the scheduled start of week notification
  ///
  /// In ru, this message translates to:
  /// **'Еженедельные задачи готовы.'**
  String get notificationWeekStartBody;

  /// Title of the scheduled reminder about unfinished daily tasks
  ///
  /// In ru, this message translates to:
  /// **'Ежедневные задачи'**
  String get notificationDailyReminderTitle;

  /// Text of the reminder; scheduled ahead, so it cannot name the tasks
  ///
  /// In ru, this message translates to:
  /// **'У вас есть невыполненные ежедневные задачи.'**
  String get notificationDailyReminderBody;

  /// Title of the scheduled reminder about unfinished weekly tasks
  ///
  /// In ru, this message translates to:
  /// **'Еженедельные задачи'**
  String get notificationWeeklyReminderTitle;

  /// Text of the reminder; scheduled ahead, so it cannot name the tasks
  ///
  /// In ru, this message translates to:
  /// **'У вас есть невыполненные еженедельные задачи.'**
  String get notificationWeeklyReminderBody;

  /// Title of the notification shown once on the first start on Windows
  ///
  /// In ru, this message translates to:
  /// **'Уведомления включены'**
  String get notificationFirstTitle;

  /// Text of the notification shown once on the first start on Windows
  ///
  /// In ru, this message translates to:
  /// **'Напоминания о задачах будут появляться здесь.'**
  String get notificationFirstBody;
}

class _LocalizationDelegate extends LocalizationsDelegate<Localization> {
  const _LocalizationDelegate();

  @override
  Future<Localization> load(Locale locale) {
    return SynchronousFuture<Localization>(lookupLocalization(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_LocalizationDelegate old) => false;
}

Localization lookupLocalization(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LocalizationEn();
    case 'ru':
      return LocalizationRu();
  }

  throw FlutterError(
    'Localization.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
