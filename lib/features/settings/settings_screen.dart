import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/sample_loader.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/settings.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(currentSettingsProvider);
    final store = ref.read(storeProvider);
    final reminders = ref.watch(remindersProvider);
    final hasWidget = ref.watch(hostBridgeProvider).hasHomeWidget;
    final android = theme.platform == TargetPlatform.android;

    Future<void> update(AppSettings changed) => store.saveSettings(changed);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          header(l10n.themeLabel),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: SegmentedButton<ThemePreference>(
              segments: [
                ButtonSegment(value: ThemePreference.system, label: Text(l10n.themeSystem)),
                ButtonSegment(value: ThemePreference.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: ThemePreference.dark, label: Text(l10n.themeDark)),
              ],
              selected: {settings.theme},
              onSelectionChanged: (theme) => update(settings.copyWith(theme: theme.single)),
            ),
          ),
          if (android)
            SwitchListTile(
              title: Text(l10n.dynamicColorLabel),
              subtitle: Text(l10n.dynamicColorHint),
              value: settings.dynamicColor,
              onChanged: (on) => update(settings.copyWith(dynamicColor: on)),
            ),
          header(l10n.navToday),
          ListTile(
            title: Text(l10n.firstWeekdayLabel),
            trailing: DropdownButton<int>(
              value: settings.firstWeekday,
              underline: const SizedBox.shrink(),
              items: [
                for (final weekday in const [DateTime.monday, DateTime.saturday, DateTime.sunday])
                  DropdownMenuItem(value: weekday, child: Text(l10n.weekdayShort(weekday))),
              ],
              onChanged: (weekday) => update(settings.copyWith(firstWeekday: weekday)),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.remindersLabel),
            subtitle: Text(reminders.supported ? l10n.remindersHint : l10n.remindersOnlyAndroid),
            value: reminders.supported && settings.remindersOn,
            onChanged: reminders.supported
                ? (on) async {
                    if (on) await reminders.requestPermission();
                    ref.invalidate(notificationsAllowedProvider);
                    await update(settings.copyWith(remindersOn: on));
                  }
                : null,
          ),
          if (reminders.supported &&
              settings.remindersOn &&
              ref.watch(notificationsAllowedProvider).value == false)
            ListTile(
              leading: Icon(Icons.notifications_off_outlined, color: theme.colorScheme.error),
              title: Text(l10n.remindersBlocked),
              trailing: TextButton(
                onPressed: () async {
                  await reminders.requestPermission();
                  ref.invalidate(notificationsAllowedProvider);
                },
                child: Text(l10n.allowNotifications),
              ),
            ),
          if (reminders.supported &&
              settings.remindersOn &&
              ref.watch(onTimeRemindersProvider).value == false)
            ListTile(
              leading: const Icon(Icons.alarm_outlined),
              title: Text(l10n.onTimeLabel),
              subtitle: Text(l10n.onTimeHint),
              trailing: TextButton(
                onPressed: reminders.requestOnTime,
                child: Text(l10n.allowNotifications),
              ),
            ),
          if (hasWidget)
            ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: Text(l10n.widgetLabel),
              subtitle: Text(l10n.widgetHint),
            ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l10n.archivedHabits),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/archived'),
          ),
          header(l10n.navWorkouts),
          ListTile(
            title: Text(l10n.weightLabel),
            subtitle: Text(l10n.weightHint),
            trailing: Text(switch (settings.weightKg) {
              final kg? => l10n.weightValue(kg.toStringAsFixed(kg % 1 == 0 ? 0 : 1)),
              null => l10n.weightUnset,
            }, style: theme.textTheme.titleMedium),
            onTap: () async {
              final kg = await _askWeight(context, settings.weightKg);
              if (kg != null) await update(settings.copyWith(weightKg: () => kg.isNaN ? null : kg));
            },
          ),
          header(l10n.aboutLabel),
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(l10n.sampleDataLabel),
            subtitle: Text(l10n.sampleDataHint),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  content: Text(l10n.sampleDataConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.replace),
                    ),
                  ],
                ),
              );
              if (confirmed ?? false) await loadSampleData(ref);
            },
          ),
          AboutListTile(
            icon: const Icon(Icons.info_outline),
            applicationName: l10n.appTitle,
            applicationVersion: '1.0.0',
            applicationIcon: const CircleAvatar(backgroundColor: seedColor, child: Text('🌱')),
            aboutBoxChildren: [Text(l10n.aboutBody)],
          ),
        ],
      ),
    );
  }

  /// The weight in kg; NaN to clear it; null when cancelled.
  static Future<double?> _askWeight(BuildContext context, double? current) {
    final l10n = context.l10n;
    final controller = TextEditingController(text: current?.toString() ?? '');
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.weightLabel),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.weightDialogLabel, suffixText: 'kg'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, double.nan), child: Text(l10n.clear)),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              final kg = double.tryParse(controller.text.replaceAll(',', '.'));
              Navigator.pop(context, kg != null && kg > 20 && kg < 400 ? kg : null);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

class ArchivedHabitsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final archived = [...?ref.watch(habitsProvider).value?.where((h) => h.archived)];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.archivedHabits)),
      body: archived.isEmpty
          ? Center(child: Text(l10n.noArchived))
          : ListView(
              children: [
                for (final habit in archived)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: HabitColors.of(context, habit.color).container,
                      child: Text(habit.emoji),
                    ),
                    title: Text(habit.name),
                    onTap: () => context.go('/today/habit/${habit.id}'),
                    trailing: TextButton(
                      onPressed: () =>
                          ref.read(storeProvider).setArchived(habit.id, archived: false),
                      child: Text(l10n.unarchive),
                    ),
                  ),
              ],
            ),
    );
  }
}
