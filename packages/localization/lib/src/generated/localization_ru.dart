// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'localization.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LocalizationRu extends Localization {
  LocalizationRu([String locale = 'ru']) : super(locale);

  @override
  String get title => 'Daily Tasks';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonEdit => 'Редактировать';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonDeleteAll => 'Удалить все';

  @override
  String get commonRefresh => 'Обновить';

  @override
  String get tasksEmpty => 'Задачи отсутствуют';

  @override
  String get tasksResetAll => 'Сбросить все';

  @override
  String taskWeightTag(int weight) {
    return 'вес $weight';
  }

  @override
  String get taskComplete => 'Выполнить';

  @override
  String get taskCompleted => 'Выполнено';

  @override
  String get taskDialogAddTitle => 'Добавить задачу';

  @override
  String get taskDialogEditTitle => 'Редактировать задачу';

  @override
  String get taskDialogTitleLabel => 'Название';

  @override
  String get taskDialogTitleRequired => 'Пожалуйста, введите название задачи';

  @override
  String get taskDialogDescriptionLabel => 'Описание';

  @override
  String get taskDialogWeightLabel => 'Вес';

  @override
  String dailyTasksTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Задачи за $dateString';
  }

  @override
  String get dailyTasksDeleteAllTitle => 'Удалить все ежедневные задачи?';

  @override
  String get dailyTasksDeleteAllMessage => 'Все ежедневные задачи будут удалены без возможности восстановления.';

  @override
  String get weeklyTasksTitle => 'Задачи на неделю';

  @override
  String get weeklyTasksDeleteAllTitle => 'Удалить все еженедельные задачи?';

  @override
  String get weeklyTasksDeleteAllMessage => 'Все еженедельные задачи будут удалены без возможности восстановления.';

  @override
  String get rewardsEmpty => 'Награды отсутствуют';

  @override
  String rewardsProgress(int completed, int total) {
    return 'ПРОГРЕСС  $completed / $total';
  }

  @override
  String get rewardsAdd => 'Добавить награду';

  @override
  String get rewardsRefresh => 'Обновить награды';

  @override
  String get rewardsDeleteAll => 'Удалить все награды';

  @override
  String rewardSetLabel(String number) {
    return 'набор наград - $number';
  }

  @override
  String get rewardCompleted => 'Получена';

  @override
  String get rewardUnreachable => 'Недостижима';

  @override
  String get rewardWeightUnit => 'ВЕС';

  @override
  String get rewardDialogAddTitle => 'Добавить награду';

  @override
  String get rewardDialogEditTitle => 'Редактировать награду';

  @override
  String get rewardDialogTitleLabel => 'Название';

  @override
  String get rewardDialogTitleRequired => 'Пожалуйста, введите название награды';

  @override
  String get rewardDialogDescriptionLabel => 'Описание';

  @override
  String get rewardDialogGoalLabel => 'Цель: вес выполненных задач';

  @override
  String get rewardDialogGoalRequired => 'Пожалуйста, введите цель награды';

  @override
  String get rewardDialogGoalInvalid => 'Пожалуйста, введите корректную цель награды';

  @override
  String get dailyRewardsDeleteAllTitle => 'Удалить все ежедневные награды?';

  @override
  String get dailyRewardsDeleteAllMessage => 'Все ежедневные награды будут удалены без возможности восстановления.';

  @override
  String get weeklyRewardsDeleteAllTitle => 'Удалить все еженедельные награды?';

  @override
  String get weeklyRewardsDeleteAllMessage => 'Все еженедельные награды будут удалены без возможности восстановления.';

  @override
  String get homeDailyTab => 'Ежедневные задачи';

  @override
  String get homeWeeklyTab => 'Еженедельные задачи';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsThemeGroup => 'Тема';

  @override
  String get settingsThemeMode => 'Режим темы';

  @override
  String settingsThemeModeCurrent(String brightness) {
    return 'Сейчас: $brightness';
  }

  @override
  String get settingsThemeModeSystem => 'Как в системе';

  @override
  String get settingsThemeModeLight => 'Светлая';

  @override
  String get settingsThemeModeDark => 'Тёмная';

  @override
  String get settingsLanguageGroup => 'Язык';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageDescription => 'Язык интерфейса приложения.';

  @override
  String get settingsLanguageSystem => 'Как на устройстве';

  @override
  String get languageName => 'Русский';

  @override
  String get settingsNotificationsGroup => 'Уведомления';

  @override
  String get settingsDayStart => 'Начало дня';

  @override
  String settingsDayStartDescription(String time) {
    return 'Уведомление в $time, когда начинается новый день.';
  }

  @override
  String get settingsWeekStart => 'Начало недели';

  @override
  String settingsWeekStartDescription(String time) {
    return 'Уведомление в понедельник в $time, когда начинается новая неделя.';
  }

  @override
  String get settingsDailyReminder => 'Напоминание о ежедневных задачах';

  @override
  String get settingsDailyReminderDescription => 'Каждый день, пока ежедневные задачи не выполнены.';

  @override
  String get settingsWeeklyReminder => 'Напоминание о еженедельных задачах';

  @override
  String get settingsWeeklyReminderDescription => 'В воскресенье, пока еженедельные задачи не выполнены.';

  @override
  String get settingsAddReminderTime => 'Добавить время';

  @override
  String get settingsRemoveReminderTime => 'Удалить время';

  @override
  String get settingsResetGroup => 'Сброс задач';

  @override
  String get settingsResetDaily => 'Сбрасывать ежедневные задачи';

  @override
  String get settingsResetDailyDescription => 'Отмечать ежедневные задачи невыполненными в начале нового дня.';

  @override
  String get settingsResetWeekly => 'Сбрасывать еженедельные задачи';

  @override
  String get settingsResetWeeklyDescription => 'Отмечать еженедельные задачи невыполненными в начале новой недели.';

  @override
  String get settingsAboutGroup => 'О приложении';

  @override
  String get settingsLicenses => 'Лицензии';

  @override
  String get settingsLicensesDescription => 'Библиотеки и шрифты, использованные в приложении.';

  @override
  String get notificationRequestTitle => 'Включите уведомления';

  @override
  String get notificationRequestMessage => 'Приложение напомнит о начале дня и недели и о невыполненных задачах.';

  @override
  String get notificationRequestLater => 'Не сейчас';

  @override
  String get notificationRequestAllow => 'Разрешить';

  @override
  String get notificationDayStartTitle => 'Новый день';

  @override
  String get notificationDayStartBody => 'Ежедневные задачи готовы.';

  @override
  String get notificationWeekStartTitle => 'Новая неделя';

  @override
  String get notificationWeekStartBody => 'Еженедельные задачи готовы.';

  @override
  String get notificationDailyReminderTitle => 'Ежедневные задачи';

  @override
  String get notificationDailyReminderBody => 'У вас есть невыполненные ежедневные задачи.';

  @override
  String get notificationWeeklyReminderTitle => 'Еженедельные задачи';

  @override
  String get notificationWeeklyReminderBody => 'У вас есть невыполненные еженедельные задачи.';

  @override
  String get notificationFirstTitle => 'Уведомления включены';

  @override
  String get notificationFirstBody => 'Напоминания о задачах будут появляться здесь.';
}
