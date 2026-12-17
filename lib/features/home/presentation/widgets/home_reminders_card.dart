import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

import '../association_links.dart';
import 'home_reminders.dart';

class HomeRemindersCard extends StatefulWidget {
  const HomeRemindersCard({super.key});

  @override
  State<HomeRemindersCard> createState() => _HomeRemindersCardState();
}

class _HomeRemindersCardState extends State<HomeRemindersCard>
    with WidgetsBindingObserver {
  Timer? _timer;
  ScrollPosition? _scrollPosition;
  bool _visible = false;
  bool _routeIsCurrent = true;
  bool _manualOnly = false;
  bool _paused = false;
  bool _visibilityCheckPending = false;
  bool _appIsActive = true;
  int _index = 0;

  HomeReminder get _reminder => homeReminders[_index];

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    final lifecycle = binding.lifecycleState;
    _appIsActive = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _manualOnly =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position != _scrollPosition) {
      _scrollPosition?.removeListener(_scheduleVisibilityCheck);
      _scrollPosition = position;
      position?.addListener(_scheduleVisibilityCheck);
    }
    _syncTimer();
    _scheduleVisibilityCheck();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appIsActive = state == AppLifecycleState.resumed;
    _syncTimer();
  }

  void _scheduleVisibilityCheck() {
    if (_visibilityCheckPending) return;
    _visibilityCheckPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _visibilityCheckPending = false;
      final box = context.findRenderObject();
      final position = _scrollPosition;
      final viewport = RenderAbstractViewport.maybeOf(box);
      var visible = position == null;
      if (box is RenderBox &&
          box.hasSize &&
          viewport != null &&
          position != null &&
          position.hasContentDimensions &&
          position.hasViewportDimension) {
        final start = viewport.getOffsetToReveal(box, 0).offset;
        final visibleHeight =
            math.min(
              start + box.size.height,
              position.pixels + position.viewportDimension,
            ) -
            math.max(start, position.pixels);
        visible = visibleHeight >= box.size.height / 2;
      }
      if (_visible == visible) return;
      _visible = visible;
      _syncTimer();
    });
  }

  void _syncTimer({bool restart = false}) {
    final canPlay =
        _visible && _appIsActive && _routeIsCurrent && !_paused && !_manualOnly;
    if (restart || !canPlay) {
      _timer?.cancel();
      _timer = null;
    }
    if (canPlay && _timer == null) {
      _timer = Timer(_reminder.readingTime, () => _move(1));
    }
  }

  void _move(int by) {
    setState(() => _index = (_index + by) % homeReminders.length);
    _syncTimer(restart: true);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollPosition?.removeListener(_scheduleVisibilityCheck);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    final reminder = _reminder;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: KhademColors.outline),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Colors.white, KhademColors.tint],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'تذكير وعناية',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: KhademColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: KhademColors.accentSurface,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 2,
                        ),
                        child: Text(
                          reminder.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: KhademColors.ink,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity.abs() < 70) return;
                  final rtl = Directionality.of(context) == TextDirection.rtl;
                  _move((velocity > 0) == rtl ? 1 : -1);
                },
                child: _ReminderText(
                  reminder: reminder,
                  manualOnly: _manualOnly,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: reminder.sourceUrl != null
                        ? TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: AlignmentDirectional.centerStart,
                            ),
                            onPressed: () => AssociationLinks.open(
                              context,
                              Uri.parse(reminder.sourceUrl!),
                            ),
                            child: Text(
                              reminder.source!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                          )
                        : Text(
                            '${_index + 1} من ${homeReminders.length}',
                            style: const TextStyle(
                              color: KhademColors.muted,
                              fontSize: 11,
                            ),
                          ),
                  ),
                  IconButton(
                    tooltip: 'التذكير السابق',
                    onPressed: () => _move(-1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  if (!_manualOnly)
                    IconButton(
                      tooltip: _paused ? 'تشغيل التذكيرات' : 'إيقاف التذكيرات',
                      onPressed: _togglePause,
                      icon: Icon(
                        _paused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                      ),
                    ),
                  IconButton(
                    tooltip: 'التذكير التالي',
                    onPressed: () => _move(1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderText extends StatelessWidget {
  const _ReminderText({required this.reminder, required this.manualOnly});

  final HomeReminder reminder;
  final bool manualOnly;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(
      const TextStyle(
        color: KhademColors.ink,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.45,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Reserve space for the longest item at the current width and text size.
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        var height = 0.0;
        for (final item in homeReminders) {
          painter.text = TextSpan(text: item.text, style: style);
          painter.layout(maxWidth: constraints.maxWidth);
          height = math.max(height, painter.height);
        }
        painter.dispose();
        return SizedBox(
          height: height,
          child: AnimatedSwitcher(
            duration: manualOnly
                ? Duration.zero
                : const Duration(milliseconds: 230),
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                for (final outgoing in previous)
                  ExcludeSemantics(child: outgoing),
                ?current,
              ],
            ),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .08),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              reminder.text,
              key: ValueKey(reminder.text),
              style: style,
            ),
          ),
        );
      },
    );
  }
}
