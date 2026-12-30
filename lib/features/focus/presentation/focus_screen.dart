import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_elevation.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../domain/focus_math.dart';

enum _FocusPhase { ready, running, paused, breakTime, completed }

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  final TextEditingController _activity = TextEditingController();
  final ScrollController _scroll = ScrollController();
  _FocusPhase _phase = _FocusPhase.ready;
  int _durationMinutes = focusPresetMinutes.first;
  int _elapsedSeconds = 0;
  int _breakRemaining = 5 * 60;
  int _cycles = 0;
  DateTime? _startedAt;
  Timer? _timer;
  bool _activityError = false;
  bool _finishing = false;
  bool _endedEarly = false;
  int _lastSeconds = 0;
  int _lastMinutes = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _activity.dispose();
    _scroll.dispose();
    super.dispose();
  }

  static String _formatClock(int totalSeconds) {
    final int safe = totalSeconds < 0 ? 0 : totalSeconds;
    final int minutes = safe ~/ 60;
    final int seconds = safe % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) return;
      if (_phase == _FocusPhase.running) {
        final int total = _durationMinutes * 60;
        if (_elapsedSeconds + 1 >= total) {
          timer.cancel();
          unawaited(_finishSession(early: false));
        } else {
          setState(() => _elapsedSeconds += 1);
        }
      } else if (_phase == _FocusPhase.breakTime) {
        if (_breakRemaining <= 1) {
          timer.cancel();
          setState(() {
            _breakRemaining = 0;
            _endedEarly = false;
            _lastMinutes = _durationMinutes;
            _lastSeconds = _durationMinutes * 60;
            _phase = _FocusPhase.completed;
          });
        } else {
          setState(() => _breakRemaining -= 1);
        }
      }
    });
  }

  void _scrollToTop() {
    if (!_scroll.hasClients) return;
    final double target = _scroll.position.minScrollExtent;
    if (OrreryMotion.reduced(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: OrreryMotion.fast,
        curve: OrreryMotion.standardCurve,
      );
    }
  }

  void _startSession() {
    if (_finishing) return;
    final String title = _activity.text.trim();
    if (title.isEmpty) {
      setState(() => _activityError = true);
      _scrollToTop();
      return;
    }
    setState(() {
      _activityError = false;
      _startedAt = ref.read(clockProvider)();
      _elapsedSeconds = 0;
      _endedEarly = false;
      _lastSeconds = 0;
      _lastMinutes = 0;
      _phase = _FocusPhase.running;
    });
    _startTimer();
  }

  void _pause() {
    if (_phase != _FocusPhase.running) return;
    _timer?.cancel();
    setState(() => _phase = _FocusPhase.paused);
  }

  void _resume() {
    if (_phase != _FocusPhase.paused) return;
    setState(() => _phase = _FocusPhase.running);
    _startTimer();
  }

  Future<void> _finishSession({required bool early}) async {
    if (_finishing) return;
    _timer?.cancel();
    final DateTime started = _startedAt ?? ref.read(clockProvider)();
    final int totalSeconds = _durationMinutes * 60;
    final int focused = early
        ? (_elapsedSeconds > totalSeconds ? totalSeconds : _elapsedSeconds)
        : totalSeconds;
    if (early && focused <= 0) {
      if (!mounted) return;
      setState(() {
        _phase = _FocusPhase.ready;
        _elapsedSeconds = 0;
        _startedAt = null;
      });
      return;
    }
    setState(() => _finishing = true);
    final String title = _activity.text.trim().isEmpty
        ? AppLocalizations.of(context).focusNoActivity
        : _activity.text.trim();
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .addFocusSession(
            title: title,
            plannedMinutes: _durationMinutes,
            focusedSeconds: focused,
            status: early ? focusStatusEndedEarly : focusStatusCompleted,
            startedAt: started,
            endedAt: started.add(Duration(seconds: focused)),
            iconKey: 'timer',
          );
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _endedEarly = early;
        _lastSeconds = focused;
        _lastMinutes = early
            ? (focused >= 60 ? focused ~/ 60 : 1)
            : _durationMinutes;
        _cycles += 1;
        _elapsedSeconds = 0;
        _breakRemaining = 5 * 60;
        _phase = early ? _FocusPhase.completed : _FocusPhase.breakTime;
      });
      if (!early) _startTimer();
    } on Object catch (error) {
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      setState(() {
        _finishing = false;
        _phase = _FocusPhase.paused;
      });
      showOrrerySnackBar(context, ledgerErrorText(l10n, error));
    }
  }

  Future<void> _confirmFinishEarly() async {
    if (_finishing) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) {
        final AppLocalizations l10n = AppLocalizations.of(dialogContext);
        return OrreryDialog(
          title: l10n.focusFinishEarlyTitle,
          icon: OrrerySymbols.timer_off_rounded,
          actions: <Widget>[
            OrreryGhostButton(
              label: l10n.focusKeepGoing,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            OrreryPrimaryButton(
              key: const Key('focus-end-confirm'),
              label: l10n.focusFinishEarlyConfirm,
              expanded: false,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
          child: Text(
            l10n.focusFinishEarlyBody,
            style: OrreryTypography.body(dialogContext.colors.muted),
          ),
        );
      },
    );
    if (confirmed == true) {
      await _finishSession(early: true);
    }
  }

  void _resetToReady() {
    _timer?.cancel();
    setState(() {
      _phase = _FocusPhase.ready;
      _elapsedSeconds = 0;
      _startedAt = null;
      _breakRemaining = 5 * 60;
      _endedEarly = false;
      _lastSeconds = 0;
      _lastMinutes = 0;
      _finishing = false;
    });
  }

  void _handleBack() {
    if (_phase == _FocusPhase.running || _phase == _FocusPhase.paused) {
      unawaited(_confirmFinishEarly());
      return;
    }
    if (_phase == _FocusPhase.breakTime) {
      _timer?.cancel();
      setState(() {
        _endedEarly = false;
        _lastMinutes = _durationMinutes;
        _lastSeconds = _durationMinutes * 60;
        _phase = _FocusPhase.completed;
      });
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  String _headerTitle(AppLocalizations l10n) {
    switch (_phase) {
      case _FocusPhase.ready:
        return l10n.focusReadyTitle;
      case _FocusPhase.running:
        return l10n.focusRunningTitle;
      case _FocusPhase.paused:
        return l10n.focusPausedTitle;
      case _FocusPhase.breakTime:
        return l10n.focusBreakHeader;
      case _FocusPhase.completed:
        return _endedEarly
            ? l10n.focusInterruptedTitle
            : l10n.focusSessionClearedTitle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final List<FocusSession> recent =
        ref.watch(ledgerProvider).value?.focusSessions ??
        const <FocusSession>[];

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: <Widget>[
                      OrreryIconButton(
                        key: const Key('focus-back'),
                        icon: OrrerySymbols.arrow_back_rounded,
                        label: l10n.focusBack,
                        background: colors.surface,
                        onTap: _handleBack,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            _headerTitle(l10n),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: OrreryTypography.screenTitle(colors.ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
                    children: _phase == _FocusPhase.ready
                        ? _buildReady(context, l10n, colors, recent)
                        : _buildActive(context, l10n, colors),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildReady(
    BuildContext context,
    AppLocalizations l10n,
    OrreryColors colors,
    List<FocusSession> recent,
  ) {
    final List<String> suggestions = <String>[];
    for (final FocusSession session in recent) {
      final String title = localizedSeedText(l10n, session.title).trim();
      if (title.isNotEmpty && !suggestions.contains(title)) {
        suggestions.add(title);
      }
      if (suggestions.length >= 4) break;
    }
    final int totalSeconds = _durationMinutes * 60;
    return <Widget>[
      OrreryCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            OrreryTextField(
              controller: _activity,
              fieldKey: const Key('focus-activity-field'),
              label: l10n.focusSelectActivity,
              hint: l10n.focusActivityHint,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _startSession(),
              errorText: _activityError ? l10n.focusActivityRequired : null,
              onChanged: (_) {
                if (_activityError) {
                  setState(() => _activityError = false);
                } else {
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
      if (suggestions.isNotEmpty) ...<Widget>[
        const SizedBox(height: 12),
        Text(
          l10n.focusRecentActivities,
          style: OrreryTypography.labelSmall(colors.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (int i = 0; i < suggestions.length; i++)
              OrreryChoiceChip(
                key: ValueKey<String>('focus-activity-suggestion-$i'),
                label: suggestions[i],
                selected: _activity.text.trim() == suggestions[i],
                onTap: () {
                  _activity.text = suggestions[i];
                  setState(() => _activityError = false);
                },
              ),
          ],
        ),
      ],
      const SizedBox(height: 14),
      Text(
        l10n.focusChooseDuration,
        style: OrreryTypography.labelSmall(colors.muted),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final int minutes in focusPresetMinutes)
            OrreryChoiceChip(
              key: ValueKey<String>('focus-duration-$minutes'),
              label: l10n.focusMinutesCount(minutes),
              selected: _durationMinutes == minutes,
              onTap: () => setState(() => _durationMinutes = minutes),
            ),
        ],
      ),
      const SizedBox(height: 16),
      _FocusHero(
        key: const Key('focus-hero'),
        colors: colors,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _activity.text.trim().isEmpty
                  ? l10n.focusReadyTitle
                  : _activity.text.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: OrreryTypography.cardTitle(colors.heroMuted),
            ),
            const SizedBox(height: 12),
            Center(
              child: _FocusDial(
                clock: _formatClock(totalSeconds),
                progress: 1,
                foreground: colors.onHero,
                track: colors.onHero.withValues(alpha: 0.2),
                semanticLabel: l10n.focusTitle,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _sessionMeta(l10n),
              textAlign: TextAlign.center,
              style: OrreryTypography.bodySmall(colors.heroMuted),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.focusReadyHint,
              textAlign: TextAlign.center,
              style: OrreryTypography.bodySmall(colors.heroMuted),
            ),
            const SizedBox(height: 16),
            OrreryPrimaryButton(
              key: const Key('focus-start'),
              label: l10n.focusStart,
              icon: OrrerySymbols.play_arrow_rounded,
              background: colors.onHero,
              foreground: colors.heroEnd,
              onPressed: _startSession,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: <Widget>[
          Expanded(
            child: OrreryPill(
              key: const Key('focus-open-history'),
              label: l10n.focusHistoryAction,
              icon: OrrerySymbols.history_rounded,
              background: colors.surface,
              foreground: colors.ink,
              onTap: () => context.push('/focus/history'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OrreryPill(
              key: const Key('focus-open-stats'),
              label: l10n.focusStatsAction,
              icon: OrrerySymbols.insights_rounded,
              background: colors.surface,
              foreground: colors.ink,
              onTap: () => context.push('/focus/stats'),
            ),
          ),
        ],
      ),
    ];
  }

  String _sessionMeta(AppLocalizations l10n) {
    return '${l10n.focusSessionOf((_cycles % 4) + 1, '4')}  •  ${l10n.focusMinutesCount(_durationMinutes)}';
  }

  List<Widget> _buildActive(
    BuildContext context,
    AppLocalizations l10n,
    OrreryColors colors,
  ) {
    final int totalSeconds = _durationMinutes * 60;
    final int remaining =
        _phase == _FocusPhase.running || _phase == _FocusPhase.paused
        ? (totalSeconds - _elapsedSeconds).clamp(0, totalSeconds)
        : 0;
    final String activity = _activity.text.trim().isEmpty
        ? l10n.focusNoActivity
        : _activity.text.trim();

    if (_phase == _FocusPhase.breakTime) {
      return <Widget>[
        _FocusHero(
          key: const Key('focus-break'),
          colors: colors,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.focusBreakTitle,
                textAlign: TextAlign.center,
                style: OrreryTypography.sectionTitle(colors.onHero),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.focusBreakBody,
                textAlign: TextAlign.center,
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 16),
              Center(
                child: _FocusDial(
                  clock: _formatClock(_breakRemaining),
                  progress: (_breakRemaining / 300).clamp(0.0, 1.0),
                  foreground: colors.onHero,
                  track: colors.onHero.withValues(alpha: 0.2),
                  semanticLabel: l10n.focusBreakHeader,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _sessionMeta(l10n),
                textAlign: TextAlign.center,
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 16),
              OrreryPrimaryButton(
                key: const Key('focus-next-session'),
                label: l10n.focusNextSession,
                icon: OrrerySymbols.skip_next_rounded,
                background: colors.onHero,
                foreground: colors.heroEnd,
                onPressed: _resetToReady,
              ),
              const SizedBox(height: 8),
              OrrerySecondaryButton(
                key: const Key('focus-skip-break'),
                label: l10n.focusSkipBreak,
                background: colors.onHero.withValues(alpha: 0.16),
                foreground: colors.onHero,
                onPressed: () {
                  _timer?.cancel();
                  setState(() {
                    _breakRemaining = 0;
                    _endedEarly = false;
                    _lastMinutes = _durationMinutes;
                    _lastSeconds = _durationMinutes * 60;
                    _phase = _FocusPhase.completed;
                  });
                },
              ),
            ],
          ),
        ),
      ];
    }

    if (_phase == _FocusPhase.completed) {
      final bool early = _endedEarly;
      return <Widget>[
        _FocusHero(
          key: const Key('focus-completed'),
          colors: colors,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                early
                    ? l10n.focusInterruptedTitle
                    : l10n.focusSessionClearedTitle,
                textAlign: TextAlign.center,
                style: OrreryTypography.sectionTitle(colors.onHero),
              ),
              const SizedBox(height: 6),
              Text(
                early
                    ? l10n.focusSavedMinutes(_lastMinutes)
                    : l10n.focusSessionClearedBody(_lastMinutes),
                textAlign: TextAlign.center,
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 16),
              Center(
                child: _FocusDial(
                  clock: _formatClock(early ? _lastSeconds : 0),
                  progress: early && totalSeconds > 0
                      ? (_lastSeconds / totalSeconds).clamp(0.0, 1.0)
                      : 1,
                  foreground: colors.onHero,
                  track: colors.onHero.withValues(alpha: 0.2),
                  semanticLabel: l10n.focusTitle,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _sessionMeta(l10n),
                textAlign: TextAlign.center,
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 16),
              OrreryPrimaryButton(
                key: const Key('focus-next-session'),
                label: l10n.focusNextSession,
                icon: OrrerySymbols.replay_rounded,
                background: colors.onHero,
                foreground: colors.heroEnd,
                onPressed: _resetToReady,
              ),
              const SizedBox(height: 8),
              OrrerySecondaryButton(
                key: const Key('focus-completed-history'),
                label: l10n.focusHistoryAction,
                background: colors.onHero.withValues(alpha: 0.16),
                foreground: colors.onHero,
                onPressed: () => context.push('/focus/history'),
              ),
            ],
          ),
        ),
      ];
    }

    final bool paused = _phase == _FocusPhase.paused;
    final double progress = totalSeconds <= 0
        ? 0
        : (_elapsedSeconds / totalSeconds).clamp(0.0, 1.0);
    return <Widget>[
      _FocusHero(
        key: const Key('focus-running'),
        colors: colors,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              activity,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: OrreryTypography.cardTitle(colors.heroMuted),
            ),
            const SizedBox(height: 14),
            Center(
              child: _FocusDial(
                clock: _formatClock(remaining),
                progress: progress,
                foreground: colors.onHero,
                track: colors.onHero.withValues(alpha: 0.2),
                semanticLabel: l10n.focusTitle,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _sessionMeta(l10n),
              textAlign: TextAlign.center,
              style: OrreryTypography.bodySmall(colors.heroMuted),
            ),
            const SizedBox(height: 18),
            if (_finishing)
              Center(child: CircularProgressIndicator(color: colors.onHero))
            else ...<Widget>[
              OrreryPrimaryButton(
                key: Key(paused ? 'focus-resume' : 'focus-pause'),
                label: paused ? l10n.focusResume : l10n.focusPause,
                icon: paused
                    ? OrrerySymbols.play_arrow_rounded
                    : OrrerySymbols.pause_rounded,
                background: colors.onHero,
                foreground: colors.heroEnd,
                onPressed: paused ? _resume : _pause,
              ),
              const SizedBox(height: 8),
              OrrerySecondaryButton(
                key: const Key('focus-finish'),
                label: l10n.focusFinish,
                background: colors.onHero.withValues(alpha: 0.16),
                foreground: colors.onHero,
                onPressed: () => unawaited(_confirmFinishEarly()),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

class _FocusHero extends StatelessWidget {
  const _FocusHero({super.key, required this.colors, required this.child});

  final OrreryColors colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.8, -0.8),
          radius: 1.6,
          colors: <Color>[colors.heroStart, colors.heroEnd],
        ),
        borderRadius: OrreryRadius.heroShape,
        boxShadow: OrreryElevation.card(context),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: OrreryStarfieldPainter(
                  color: colors.onHero,
                  count: 20,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _FocusDial extends StatelessWidget {
  const _FocusDial({
    required this.clock,
    required this.progress,
    required this.foreground,
    required this.track,
    required this.semanticLabel,
  });

  final String clock;
  final double progress;
  final Color foreground;
  final Color track;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$semanticLabel $clock',
      excludeSemantics: true,
      child: SizedBox(
        width: 216,
        height: 216,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: 7,
                strokeCap: StrokeCap.round,
                color: foreground,
                backgroundColor: track,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(36),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  clock,
                  style: OrreryTypography.heroAmount(foreground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
