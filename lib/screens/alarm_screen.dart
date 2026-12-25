import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/alarm_item.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key, required this.controller});

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final alarms = controller.alarms;
    final nextDur = controller.nextAlarmDuration();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.alarmsTitle,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                    letterSpacing: s.isFa ? 0 : -0.8,
                    color: palette.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _openEditor(context, null);
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.activeSurface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: palette.shadowColor,
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: palette.onActive,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              nextDur != null ? s.nextAlarmIn(nextDur) : s.noActiveAlarm,
              style: TextStyle(
                fontSize: 13,
                color: nextDur != null
                    ? palette.textSecondary
                    : palette.textTertiary,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: alarms.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.alarm_off_rounded,
                            size: 46,
                            color: palette.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.noAlarms,
                            style: TextStyle(
                              fontSize: 15,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context)
                          .copyWith(scrollbars: false),
                      child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 120),
                        itemCount: alarms.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final alarm = alarms[index];
                          return Dismissible(
                            key: ValueKey(alarm.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: AlignmentDirectional.centerEnd,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              decoration: BoxDecoration(
                                color: palette.meridianAccent
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: palette.meridianAccent,
                              ),
                            ),
                            onDismissed: (_) {
                              HapticFeedback.mediumImpact();
                              controller.deleteAlarm(alarm.id);
                            },
                            child: _AlarmCard(
                              alarm: alarm,
                              strings: s,
                              use24Hour: controller.use24Hour,
                              palette: palette,
                              onTap: () => _openEditor(context, alarm),
                              onToggle: (v) {
                                HapticFeedback.selectionClick();
                                controller.toggleAlarm(alarm.id, v);
                              },
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, AlarmItem? existing) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(
        textDirection: controller.strings.textDirection,
        child: _AlarmEditorSheet(
          controller: controller,
          existing: existing,
        ),
      ),
    );
  }
}

class _AlarmCard extends StatelessWidget {
  const _AlarmCard({
    required this.alarm,
    required this.strings,
    required this.use24Hour,
    required this.palette,
    required this.onTap,
    required this.onToggle,
  });

  final AlarmItem alarm;
  final AppStrings strings;
  final bool use24Hour;
  final AppPalette palette;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  String _formatTime() {
    if (use24Hour) {
      return '${alarm.hour.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}';
    }
    final h12 = alarm.hour % 12 == 0 ? 12 : alarm.hour % 12;
    return '${h12.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}';
  }

  String _repeatSummary() {
    if (alarm.repeatDays.isEmpty) return strings.onceLabel;
    if (alarm.repeatDays.length == 7) return strings.everyDayLabel;
    final sorted = [...alarm.repeatDays]..sort();
    return sorted.map((d) => strings.weekdayShorts[d - 1]).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final active = alarm.enabled;
    final bg = active ? palette.activeSurface : palette.surfaceCard;
    final fg = active ? palette.onActive : palette.textPrimary;
    final sub = active ? palette.onActiveMuted : palette.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: active
              ? null
              : Border.all(color: palette.surfaceCardBorder, width: 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _formatTime(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -1.6,
                            height: 1.0,
                            color: fg,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (!use24Hour) ...[
                        const SizedBox(width: 6),
                        Text(
                          alarm.hour < 12 ? strings.am : strings.pm,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sub,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${alarm.label.isNotEmpty ? alarm.label : strings.defaultAlarmLabel}  ·  ${_repeatSummary()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: sub),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _MonochromeSwitch(
              value: active,
              palette: palette,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonochromeSwitch extends StatelessWidget {
  const _MonochromeSwitch({
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final bool value;
  final AppPalette palette;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: value
              ? palette.onActive.withValues(alpha: 0.24)
              : palette.divider,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? palette.onActive : palette.surfaceButton,
            ),
          ),
        ),
      ),
    );
  }
}

class _AlarmEditorSheet extends StatefulWidget {
  const _AlarmEditorSheet({
    required this.controller,
    this.existing,
  });

  final WorldTimeController controller;
  final AlarmItem? existing;

  @override
  State<_AlarmEditorSheet> createState() => _AlarmEditorSheetState();
}

class _AlarmEditorSheetState extends State<_AlarmEditorSheet> {
  late int _hour;
  late int _minute;
  late TextEditingController _labelCtrl;
  late Set<int> _days;
  late bool _vibrate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().add(const Duration(minutes: 5));
    _hour = widget.existing?.hour ?? now.hour;
    _minute = widget.existing?.minute ?? now.minute;
    _labelCtrl = TextEditingController(text: widget.existing?.label ?? '');
    _days = (widget.existing?.repeatDays ?? const []).toSet();
    _vibrate = widget.existing?.vibrate ?? true;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = widget.controller.strings;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomInset),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 30,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    s.cancel,
                    style: TextStyle(color: palette.textSecondary),
                  ),
                ),
                Text(
                  widget.existing == null ? s.newAlarm : s.editAlarm,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    final item = AlarmItem(
                      id: widget.existing?.id ??
                          'alarm_${DateTime.now().millisecondsSinceEpoch}',
                      hour: _hour,
                      minute: _minute,
                      label: _labelCtrl.text.trim(),
                      enabled: true,
                      repeatDays: _days.toList()..sort(),
                      vibrate: _vibrate,
                    );
                    if (widget.existing == null) {
                      widget.controller.addAlarm(item);
                    } else {
                      widget.controller.updateAlarm(item);
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    s.save,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Wheel Hour / Minute picker
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 156,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: palette.surfaceButton
                                  .withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          ListWheelScrollView.useDelegate(
                            controller:
                                FixedExtentScrollController(initialItem: _hour),
                            itemExtent: 46,
                            perspective: 0.004,
                            diameterRatio: 1.5,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (i) {
                              HapticFeedback.selectionClick();
                              setState(() => _hour = i);
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: 24,
                              builder: (_, h) => Center(
                                child: Text(
                                  h.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 30,
                                    fontWeight: h == _hour
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: h == _hour
                                        ? palette.textPrimary
                                        : palette.textTertiary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        ':',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w500,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: palette.surfaceButton
                                  .withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          ListWheelScrollView.useDelegate(
                            controller: FixedExtentScrollController(
                              initialItem: _minute,
                            ),
                            itemExtent: 46,
                            perspective: 0.004,
                            diameterRatio: 1.5,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (i) {
                              HapticFeedback.selectionClick();
                              setState(() => _minute = i);
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: 60,
                              builder: (_, m) => Center(
                                child: Text(
                                  m.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 30,
                                    fontWeight: m == _minute
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: m == _minute
                                        ? palette.textPrimary
                                        : palette.textTertiary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: palette.surfaceButton,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: _labelCtrl,
                style: TextStyle(color: palette.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: s.alarmLabelHint,
                  hintStyle: TextStyle(color: palette.textTertiary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              s.repeatLabel,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (idx) {
                final weekday = idx + 1;
                final active = _days.contains(weekday);
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (active) {
                        _days.remove(weekday);
                      } else {
                        _days.add(weekday);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? palette.activeSurface
                          : palette.surfaceButton,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      s.weekdayShorts[idx],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active ? palette.onActive : palette.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.vibrateLabel,
                  style: TextStyle(
                    fontSize: 14,
                    color: palette.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _vibrate = !_vibrate),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 28,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: _vibrate
                          ? palette.activeSurface
                          : palette.divider,
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: _vibrate
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _vibrate
                              ? palette.onActive
                              : palette.surfaceButton,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  widget.controller.deleteAlarm(widget.existing!.id);
                  Navigator.of(context).pop();
                },
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: palette.meridianAccent,
                  size: 18,
                ),
                label: Text(
                  s.delete,
                  style: TextStyle(color: palette.meridianAccent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full-screen monochrome alarm ringing overlay.
class AlarmRingingOverlay extends StatelessWidget {
  const AlarmRingingOverlay({
    super.key,
    required this.alarm,
    required this.controller,
  });

  final AlarmItem alarm;
  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final timeStr =
        '${alarm.hour.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}';

    return Positioned.fill(
      child: Material(
        color: palette.activeSurface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.alarm_on_rounded,
                  size: 56,
                  color: palette.meridianAccent,
                ),
                const SizedBox(height: 24),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    timeStr,
                    style: TextStyle(
                      fontSize: 88,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -4,
                      color: palette.onActive,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  alarm.label.isNotEmpty ? alarm.label : s.alarmRinging,
                  style: TextStyle(
                    fontSize: 20,
                    color: palette.onActiveMuted,
                  ),
                ),
                const SizedBox(height: 60),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    controller.snoozeRingingAlarm();
                  },
                  child: Container(
                    height: 58,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(29),
                      border: Border.all(
                        color: palette.onActive.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      s.snooze,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: palette.onActive,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.heavyImpact();
                    controller.dismissRingingAlarm();
                  },
                  child: Container(
                    height: 58,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.onActive,
                      borderRadius: BorderRadius.circular(29),
                    ),
                    child: Text(
                      s.dismiss,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: palette.activeSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
