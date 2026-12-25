import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/time_service.dart';
import '../theme/app_theme.dart';

/// Interactive horizontal UTC offset ruler (`UTC -12` … `UTC +14`) shown along
/// the bottom edge of the World Map view. Dragging smoothly scrubs time zones.
class UtcRulerScrubber extends StatefulWidget {
  const UtcRulerScrubber({
    super.key,
    required this.selectedHour,
    required this.onHourChanged,
  });

  final int selectedHour;
  final ValueChanged<int> onHourChanged;

  @override
  State<UtcRulerScrubber> createState() => _UtcRulerScrubberState();
}

class _UtcRulerScrubberState extends State<UtcRulerScrubber> {
  static const int minHour = -12;
  static const int maxHour = 14;
  static const double itemWidth = 74.0;

  late final ScrollController _scrollController;
  bool _isDragging = false;
  bool _isSnapping = false;
  int _lastEmittedHour = 0;

  @override
  void initState() {
    super.initState();
    _lastEmittedHour = widget.selectedHour;
    _scrollController = ScrollController(
      initialScrollOffset: _offsetForHour(widget.selectedHour),
    );
  }

  double _offsetForHour(int hour) {
    return (hour - minHour) * itemWidth;
  }

  int _hourForOffset(double offset) {
    final idx = (offset / itemWidth).round();
    return (minHour + idx).clamp(minHour, maxHour);
  }

  void _animateToHour(int hour) {
    if (!_scrollController.hasClients) return;
    final target = _offsetForHour(hour);
    if ((_scrollController.offset - target).abs() < 0.5) return;
    _isSnapping = true;
    _scrollController
        .animateTo(
          target,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
      _isSnapping = false;
    });
  }

  @override
  void didUpdateWidget(covariant UtcRulerScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.selectedHour != widget.selectedHour) {
      _lastEmittedHour = widget.selectedHour;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDragging) {
          _animateToHour(widget.selectedHour);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _snapToNearest() {
    if (!_scrollController.hasClients || _isSnapping) return;
    final h = _hourForOffset(_scrollController.offset);
    _animateToHour(h);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.paletteOf(context);
    final totalCount = maxHour - minHour + 1;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
      builder: (context, constraints) {
        final sidePadding = (constraints.maxWidth - itemWidth) / 2;
        return SizedBox(
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle top hairline across the ruler
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 0.8,
                  color: palette.divider,
                ),
              ),
              // Subtle edge fade
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.14, 0.86, 1.0],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification) {
                      if (notification.dragDetails != null) {
                        _isDragging = true;
                      }
                    } else if (notification is ScrollUpdateNotification) {
                      if (_isDragging && !_isSnapping) {
                        final h = _hourForOffset(_scrollController.offset);
                        if (h != _lastEmittedHour) {
                          _lastEmittedHour = h;
                          HapticFeedback.selectionClick();
                          widget.onHourChanged(h);
                        }
                      }
                    } else if (notification is ScrollEndNotification) {
                      if (_isDragging) {
                        _isDragging = false;
                        _snapToNearest();
                      }
                    }
                    return false;
                  },
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      itemCount: totalCount,
                      itemBuilder: (context, index) {
                        final hour = minHour + index;
                        final isSelected = hour == widget.selectedHour;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _lastEmittedHour = hour;
                            widget.onHourChanged(hour);
                            _animateToHour(hour);
                          },
                        child: SizedBox(
                          width: itemWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: isSelected ? 1.5 : 0.8,
                                height: isSelected ? 7 : 4,
                                color: isSelected
                                    ? palette.meridianAccent
                                    : palette.textTertiary.withValues(alpha: 0.45),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                TimeService.formatUtcHour(hour),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? palette.textPrimary
                                      : palette.textTertiary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      ),
    );
  }
}
