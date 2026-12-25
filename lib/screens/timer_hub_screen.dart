import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../state/world_time_controller.dart';
import '../theme/app_theme.dart';

/// Unified minimal monochrome Timer Hub supporting:
/// 1) Stopwatch (`کرنومتر`) with centiseconds & fastest/slowest laps
/// 2) Count-Up Session Timer (`تایم‌شمار`) with editable title, optional goal & checkpoints
/// 3) Countdown Timer (`تایم‌شمار معکوس`) with wheel picker, presets, +1m & radial progress
class TimerHubScreen extends StatelessWidget {
  const TimerHubScreen({super.key, required this.controller});

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final mode = controller.timerMode;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // 3-mode minimal pill switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: palette.surfaceButton,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _modeTab(
                    label: s.modeStopwatch,
                    active: mode == TimerMode.stopwatch,
                    palette: palette,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setTimerMode(TimerMode.stopwatch);
                    },
                  ),
                  _modeTab(
                    label: s.modeCountUp,
                    active: mode == TimerMode.countUp,
                    palette: palette,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setTimerMode(TimerMode.countUp);
                    },
                  ),
                  _modeTab(
                    label: s.modeCountdown,
                    active: mode == TimerMode.countdown,
                    palette: palette,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setTimerMode(TimerMode.countdown);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: switch (mode) {
                  TimerMode.stopwatch => _StopwatchView(
                      key: const ValueKey('sw'),
                      controller: controller,
                    ),
                  TimerMode.countUp => _CountUpView(
                      key: const ValueKey('cu'),
                      controller: controller,
                    ),
                  TimerMode.countdown => _CountdownView(
                      key: const ValueKey('cd'),
                      controller: controller,
                    ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab({
    required String label,
    required bool active,
    required AppPalette palette,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? palette.activeSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? palette.onActive : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

String _formatCentis(Duration d) {
  final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  final centis =
      (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
  if (d.inHours > 0) {
    final hrs = d.inHours.toString().padLeft(2, '0');
    return '$hrs:$mins:$secs';
  }
  return '$mins:$secs.$centis';
}

String _formatHMS(Duration d) {
  final hrs = d.inHours.toString().padLeft(2, '0');
  final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hrs:$mins:$secs';
}

class _StopwatchView extends StatelessWidget {
  const _StopwatchView({super.key, required this.controller});

  final WorldTimeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final elapsed = controller.stopwatchElapsed;
    final running = controller.stopwatchRunning;
    final laps = controller.laps;

    Duration? fastest;
    Duration? slowest;
    if (laps.length >= 2) {
      fastest = laps.map((l) => l.lapDuration).reduce((a, b) => a < b ? a : b);
      slowest = laps.map((l) => l.lapDuration).reduce((a, b) => a > b ? a : b);
    }

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          width: 248,
          height: 248,
          child: CustomPaint(
            painter: _RadialDialProgressPainter(
              progress: (elapsed.inMilliseconds % 60000) / 60000.0,
              trackColor: palette.divider,
              progressColor: palette.activeSurface,
              accentColor: palette.meridianAccent,
              tickCount: 60,
            ),
            child: Center(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  _formatCentis(elapsed),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: elapsed.inHours > 0 ? 34 : 38,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -1.6,
                    color: palette.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SecondaryCircleBtn(
              label: running ? s.lap : s.reset,
              palette: palette,
              enabled: running || elapsed > Duration.zero,
              onTap: running
                  ? controller.recordLap
                  : controller.resetStopwatch,
            ),
            const SizedBox(width: 20),
            _PrimaryPillBtn(
              label: running
                  ? s.pause
                  : (elapsed > Duration.zero ? s.resume : s.start),
              palette: palette,
              onTap: () {
                HapticFeedback.mediumImpact();
                controller.toggleStopwatch();
              },
            ),
          ],
        ),
        const SizedBox(height: 22),
        Expanded(
          child: laps.isEmpty
              ? const SizedBox.shrink()
              : ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: laps.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: palette.divider),
                    itemBuilder: (context, idx) {
                      final entry = laps[idx];
                      final isFast =
                          fastest != null && entry.lapDuration == fastest;
                      final isSlow =
                          slowest != null && entry.lapDuration == slowest;
                      final dotColor = isFast
                          ? palette.sunColor
                          : (isSlow ? palette.meridianAccent : null);
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 6,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${s.lapPrefix} ${entry.index.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                if (dotColor != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: dotColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                children: [
                                  Text(
                                    _formatCentis(entry.lapDuration),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    _formatCentis(entry.totalDuration),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: palette.textTertiary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _CountUpView extends StatelessWidget {
  const _CountUpView({super.key, required this.controller});

  final WorldTimeController controller;

  static const _goals = <Duration?>[
    null,
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(minutes: 45),
    Duration(minutes: 60),
    Duration(minutes: 90),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final elapsed = controller.countUpElapsed;
    final running = controller.countUpRunning;
    final goal = controller.countUpGoal;
    final goalReached = controller.countUpGoalReached;
    final progress = goal != null
        ? (elapsed.inMilliseconds / goal.inMilliseconds).clamp(0.0, 1.0)
        : (elapsed.inSeconds % 60) / 60.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 6),
          // Session title input
          Container(
            decoration: BoxDecoration(
              color: palette.surfaceButton,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TextField(
              textAlign: TextAlign.center,
              onChanged: controller.setCountUpTitle,
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: s.countUpTitleHint,
                hintStyle: TextStyle(color: palette.textTertiary),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 244,
            height: 244,
            child: CustomPaint(
              painter: _RadialDialProgressPainter(
                progress: progress,
                trackColor: palette.divider,
                progressColor: goalReached
                    ? palette.sunColor
                    : palette.activeSurface,
                accentColor: palette.meridianAccent,
                tickCount: 48,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _formatHMS(elapsed),
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1.6,
                          color: palette.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (goal != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        goalReached
                            ? s.goalReached
                            : '/ ${_formatHMS(goal)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: goalReached
                              ? palette.sunColor
                              : palette.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Target goal chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _goals.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final g = _goals[i];
                final active = goal == g;
                final label = g == null ? s.noTarget : '${g.inMinutes}m';
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller.setCountUpGoal(g);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? palette.activeSurface
                          : palette.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: active
                          ? null
                          : Border.all(
                              color: palette.surfaceCardBorder,
                              width: 1,
                            ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color:
                            active ? palette.onActive : palette.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SecondaryCircleBtn(
                label: running ? s.markCheckpoint : s.reset,
                palette: palette,
                enabled: running || elapsed > Duration.zero,
                onTap: running
                    ? controller.markCountUpCheckpoint
                    : controller.resetCountUp,
              ),
              const SizedBox(width: 20),
              _PrimaryPillBtn(
                label: running
                    ? s.pause
                    : (elapsed > Duration.zero ? s.resume : s.start),
                palette: palette,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  controller.toggleCountUp();
                },
              ),
            ],
          ),
          if (controller.countUpCheckpoints.isNotEmpty) ...[
            const SizedBox(height: 24),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                s.checkpointsLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...controller.countUpCheckpoints.asMap().entries.map((e) {
              final num = controller.countUpCheckpoints.length - e.key;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.surfaceCardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '#$num',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        _formatHMS(e.value),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _CountdownView extends StatelessWidget {
  const _CountdownView({super.key, required this.controller});

  final WorldTimeController controller;

  static const _presets = [
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 10),
    Duration(minutes: 15),
    Duration(minutes: 25),
    Duration(minutes: 45),
    Duration(hours: 1),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final s = controller.strings;
    final rem = controller.countdownRemaining;
    final total = controller.countdownInitial;
    final running = controller.countdownRunning;
    final finished = controller.countdownFinished;
    final isIdle = !running && !finished && rem == total;
    final progress = total.inMilliseconds > 0
        ? (rem.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    final end = controller.countdownEndTime;
    final endsText = end != null
        ? '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}'
        : null;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 8),
          if (finished)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: palette.activeSurface,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    size: 46,
                    color: palette.meridianAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.timesUp,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: palette.onActive,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: controller.dismissCountdownFinished,
                        child: Text(
                          s.done,
                          style: TextStyle(color: palette.onActiveMuted),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.onActive,
                          foregroundColor: palette.activeSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        onPressed: controller.restartCountdown,
                        child: Text(s.restart),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else if (isIdle)
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 210,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _pickerWheel(
                      count: 24,
                      initial: total.inHours,
                      label: s.hoursShort,
                      palette: palette,
                      onChanged: (h) => controller.setCountdownDuration(
                        Duration(
                          hours: h,
                          minutes: total.inMinutes.remainder(60),
                          seconds: total.inSeconds.remainder(60),
                        ),
                      ),
                    ),
                    _colon(palette),
                    _pickerWheel(
                      count: 60,
                      initial: total.inMinutes.remainder(60),
                      label: s.minutesShort,
                      palette: palette,
                      onChanged: (m) => controller.setCountdownDuration(
                        Duration(
                          hours: total.inHours,
                          minutes: m,
                          seconds: total.inSeconds.remainder(60),
                        ),
                      ),
                    ),
                    _colon(palette),
                    _pickerWheel(
                      count: 60,
                      initial: total.inSeconds.remainder(60),
                      label: s.secondsShort,
                      palette: palette,
                      onChanged: (sec) => controller.setCountdownDuration(
                        Duration(
                          hours: total.inHours,
                          minutes: total.inMinutes.remainder(60),
                          seconds: sec,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              width: 248,
              height: 248,
              child: CustomPaint(
                painter: _RadialDialProgressPainter(
                  progress: progress,
                  trackColor: palette.divider,
                  progressColor: palette.activeSurface,
                  accentColor: palette.meridianAccent,
                  tickCount: 60,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _formatHMS(rem),
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -1.8,
                            color: palette.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (endsText != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 14,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${s.endsAtPrefix} $endsText',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          // Quick presets
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _presets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final p = _presets[i];
                final active = total == p && isIdle;
                final label =
                    p.inHours >= 1 ? '${p.inHours}h' : '${p.inMinutes}m';
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller.setCountdownDuration(p);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? palette.activeSurface
                          : palette.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: active
                          ? null
                          : Border.all(color: palette.surfaceCardBorder),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color:
                            active ? palette.onActive : palette.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          if (!finished)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SecondaryCircleBtn(
                  label: isIdle ? s.addOneMin : s.reset,
                  palette: palette,
                  enabled: true,
                  onTap: isIdle
                      ? controller.addOneMinuteCountdown
                      : controller.resetCountdown,
                ),
                const SizedBox(width: 20),
                _PrimaryPillBtn(
                  label: running ? s.pause : (isIdle ? s.start : s.resume),
                  palette: palette,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    controller.toggleCountdown();
                  },
                ),
                if (!isIdle) ...[
                  const SizedBox(width: 12),
                  _SecondaryCircleBtn(
                    label: s.addOneMin,
                    palette: palette,
                    enabled: true,
                    onTap: controller.addOneMinuteCountdown,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _pickerWheel({
    required int count,
    required int initial,
    required String label,
    required AppPalette palette,
    required ValueChanged<int> onChanged,
  }) {
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: palette.surfaceButton.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  key: ValueKey('$label-$initial'),
                  controller: FixedExtentScrollController(
                    initialItem: initial.clamp(0, count - 1),
                  ),
                  itemExtent: 46,
                  perspective: 0.004,
                  diameterRatio: 1.5,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (i) {
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: count,
                    builder: (_, v) => Center(
                      child: Text(
                        v.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 30,
                          fontWeight: v == initial
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: v == initial
                              ? palette.textPrimary
                              : palette.textTertiary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _colon(AppPalette palette) => Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 4, right: 4),
        child: Text(
          ':',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w500,
            color: palette.textTertiary,
          ),
        ),
      );
}

class _PrimaryPillBtn extends StatelessWidget {
  const _PrimaryPillBtn({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 36),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.activeSurface,
          borderRadius: BorderRadius.circular(29),
          boxShadow: [
            BoxShadow(
              color: palette.shadowColor,
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: palette.onActive,
          ),
        ),
      ),
    );
  }
}

class _SecondaryCircleBtn extends StatelessWidget {
  const _SecondaryCircleBtn({
    required this.label,
    required this.palette,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final AppPalette palette;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          height: 58,
          constraints: const BoxConstraints(minWidth: 74),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.surfaceButton,
            borderRadius: BorderRadius.circular(29),
            boxShadow: [
              BoxShadow(
                color: palette.shadowColor,
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialDialProgressPainter extends CustomPainter {
  _RadialDialProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.accentColor,
    required this.tickCount,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color accentColor;
  final int tickCount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Subtle radial dial ticks echoing the brand mark
    for (var i = 0; i < tickCount; i++) {
      final a = (i / tickCount) * 2 * math.pi - math.pi / 2;
      final isMajor = i % 5 == 0;
      final inner = radius - (isMajor ? 10 : 5);
      canvas.drawLine(
        Offset(center.dx + math.cos(a) * inner, center.dy + math.sin(a) * inner),
        Offset(
          center.dx + math.cos(a) * (radius - 1),
          center.dy + math.sin(a) * (radius - 1),
        ),
        Paint()
          ..color = trackColor.withValues(alpha: isMajor ? 0.9 : 0.45)
          ..strokeWidth = isMajor ? 1.6 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Track arc
    canvas.drawCircle(
      center,
      radius + 4,
      Paint()
        ..color = trackColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    // Active progress arc
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep > 0.005) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 4),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = progressColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round,
      );

      // Leading coral-red marker dot
      final headAngle = -math.pi / 2 + sweep;
      final head = Offset(
        center.dx + math.cos(headAngle) * (radius + 4),
        center.dy + math.sin(headAngle) * (radius + 4),
      );
      canvas.drawCircle(head, 4.5, Paint()..color = accentColor);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialDialProgressPainter old) =>
      old.progress != progress ||
      old.progressColor != progressColor ||
      old.trackColor != trackColor;
}
