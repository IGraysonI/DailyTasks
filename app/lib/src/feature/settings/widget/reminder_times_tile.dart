import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// {@template reminder_times_tile}
/// Switch of a reminder with its times: a tap on a time changes it, and times can be added and removed.
/// {@endtemplate}
class ReminderTimesTile extends StatelessWidget {
  /// {@macro reminder_times_tile}
  const ReminderTimesTile({
    required this.title,
    required this.description,
    required this.times,
    required this.maxTimes,
    required this.isEnabled,
    required this.onEnabledChanged,
    required this.onTimesChanged,
    super.key,
  });

  final String title;
  final String description;
  final List<NotificationTime> times;

  /// Number of times after which no more can be added.
  final int maxTimes;
  final bool isEnabled;
  final ValueChanged<bool> onEnabledChanged;

  /// Reports a time to remove, a time to add, or both when a time is moved.
  final void Function({NotificationTime? remove, NotificationTime? add}) onTimesChanged;

  Future<void> _pickTime(BuildContext context, {NotificationTime? replaced}) async {
    final picked = await showTimePicker(context: context, initialTime: _timeOfDay(replaced ?? times.last));
    if (picked != null) onTimesChanged(remove: replaced, add: NotificationTime(picked.hour, picked.minute));
  }

  static TimeOfDay _timeOfDay(NotificationTime time) => TimeOfDay(hour: time.hour, minute: time.minute);

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(description),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final time in times)
              InputChip(
                label: Text(_timeOfDay(time).format(context)),
                isEnabled: isEnabled,
                onPressed: () => _pickTime(context, replaced: time).ignore(),
                // The last time stays: the switch turns the reminder off.
                onDeleted: times.length > 1 ? () => onTimesChanged(remove: time) : null,
                deleteButtonTooltipMessage: Localization.of(context).settingsRemoveReminderTime,
              ),
            if (times.length < maxTimes)
              ActionChip(
                avatar: const Icon(Icons.add),
                label: Text(Localization.of(context).settingsAddReminderTime),
                onPressed: isEnabled ? () => _pickTime(context).ignore() : null,
              ),
          ],
        ),
      ],
    ),
    trailing: Switch(value: isEnabled, onChanged: onEnabledChanged),
  );
}
