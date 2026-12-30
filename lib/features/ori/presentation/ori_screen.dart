import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../agenda/presentation/agenda_dialogs.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../domain/local_ori.dart';
import '../application/ori_ai_controller.dart';
import '../data/ori_ai_client.dart';
import '../domain/ori_ai_settings.dart';
import '../domain/ori_context.dart';
import 'ori_ai_settings_sheet.dart';

/// An in-memory turn. Local assistant turns store only the classified intent
/// and render from the live snapshot and privacy settings. Cloud turns keep
/// their server reply and show errors/notices without leaking amounts.
class _Turn {
  const _Turn.user(this.text)
    : isUser = true,
      intent = null,
      reply = null,
      pending = false,
      notice = null;

  const _Turn.assistantLocal(this.intent, {this.notice})
    : isUser = false,
      text = '',
      reply = null,
      pending = false;

  const _Turn.assistantPending()
    : isUser = false,
      text = '',
      intent = null,
      reply = null,
      pending = true,
      notice = null;

  const _Turn.assistantCloud(this.reply)
    : isUser = false,
      text = '',
      intent = null,
      pending = false,
      notice = null;

  final bool isUser;
  final String text;
  final OriIntent? intent;
  final String? reply;
  final bool pending;
  final String? notice;
}

class OriScreen extends ConsumerStatefulWidget {
  const OriScreen({super.key});

  @override
  ConsumerState<OriScreen> createState() => _OriScreenState();
}

class _OriScreenState extends ConsumerState<OriScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode();
  final List<_Turn> _turns = <_Turn>[];
  bool _hasDraft = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _pending => _turns.isNotEmpty && _turns.last.pending;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: OrreryMotion.of(context, OrreryMotion.normal),
        curve: OrreryMotion.enterCurve,
      );
    });
  }

  List<Map<String, String>> _historyFor({
    required LedgerSnapshot snapshot,
    required DateTime now,
    required String languageCode,
    required AppLocalizations l10n,
    required bool privacy,
  }) {
    if (privacy) return const <Map<String, String>>[];
    final List<Map<String, String>> history = <Map<String, String>>[];
    for (final _Turn turn in _turns) {
      if (turn.pending) continue;
      if (turn.isUser) {
        history.add(<String, String>{'role': 'user', 'content': turn.text});
        continue;
      }
      final String content =
          turn.reply ??
          LocalOriResponder.reply(
            intent: turn.intent ?? OriIntent.general,
            snapshot: snapshot,
            now: now,
            languageCode: languageCode,
            l10n: l10n,
            privacy: privacy,
          );
      if (content.trim().isNotEmpty) {
        history.add(<String, String>{'role': 'assistant', 'content': content});
      }
    }
    if (history.length > 8) {
      return history.sublist(history.length - 8);
    }
    return history;
  }

  void _ask(String raw) {
    final String text = raw.trim();
    if (text.isEmpty || _pending) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OriAiSettings settings = ref.read(oriAiProvider);
    if (!settings.enabled) {
      final OriIntent intent = LocalOriResponder.classify(text);
      final String? notice = settings.provider.isCloud
          ? l10n.oriCloudMissingKey
          : null;
      setState(() {
        _turns
          ..add(_Turn.user(text))
          ..add(_Turn.assistantLocal(intent, notice: notice));
        _input.clear();
        _hasDraft = false;
      });
      _scrollToBottom();
      return;
    }
    final LedgerSnapshot? snapshot = ref.read(ledgerProvider).value;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final bool privacy = ref.read(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final DateTime now = ref.read(clockProvider)();
    final List<Map<String, String>> history = snapshot == null
        ? const <Map<String, String>>[]
        : _historyFor(
            snapshot: snapshot,
            now: now,
            languageCode: languageCode,
            l10n: l10n,
            privacy: privacy,
          );
    final String systemPrompt = snapshot == null
        ? 'You are Ori, a concise finance and agenda assistant. Reply briefly.'
        : buildOriSystemPrompt(
            snapshot: snapshot,
            now: now,
            languageCode: languageCode,
            l10n: l10n,
            privacy: privacy,
          );
    setState(() {
      _turns
        ..add(_Turn.user(text))
        ..add(const _Turn.assistantPending());
      _input.clear();
      _hasDraft = false;
    });
    _scrollToBottom();
    unawaited(
      _completeCloud(
        text: text,
        settings: settings,
        systemPrompt: systemPrompt,
        history: history,
      ),
    );
  }

  Future<void> _completeCloud({
    required String text,
    required OriAiSettings settings,
    required String systemPrompt,
    required List<Map<String, String>> history,
  }) async {
    final String fallbackNotice = AppLocalizations.of(context).oriCloudError;
    try {
      final String reply = await ref
          .read(oriAiClientProvider)
          .complete(
            settings: settings,
            systemPrompt: systemPrompt,
            history: history,
            userPrompt: text,
          );
      if (!mounted) return;
      setState(() {
        _turns[_turns.length - 1] = _Turn.assistantCloud(reply);
      });
    } on Object {
      if (!mounted) return;
      final OriIntent intent = LocalOriResponder.classify(text);
      setState(() {
        _turns[_turns.length - 1] = _Turn.assistantLocal(
          intent,
          notice: fallbackNotice,
        );
      });
    }
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final double inset = OrreryLayout.horizontalInset(context);
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final DateTime now = ref.watch(clockProvider)();
    final OriAiSettings aiSettings = ref.watch(oriAiProvider);

    final Widget content = ledger.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.ledgerLoadError,
                textAlign: TextAlign.center,
                style: OrreryTypography.body(colors.muted),
              ),
              const SizedBox(height: 16),
              OrreryPrimaryButton(
                label: l10n.actionRetry,
                expanded: false,
                onPressed: () => ref.invalidate(ledgerProvider),
              ),
            ],
          ),
        ),
      ),
      data: (LedgerSnapshot snapshot) {
        final List<(String, String)> suggestions = <(String, String)>[
          (l10n.oriSuggestionBudget, l10n.oriPromptBudget),
          (l10n.oriSuggestionSpending, l10n.oriPromptSpending),
          (l10n.oriSuggestionAgenda, l10n.oriPromptAgenda),
        ];
        final _Turn? lastTurn = _turns.isNotEmpty ? _turns.last : null;
        String todayBody = l10n.oriBody;
        if (lastTurn != null && !lastTurn.isUser && !lastTurn.pending) {
          if (lastTurn.reply != null && lastTurn.reply!.isNotEmpty) {
            todayBody = lastTurn.reply!;
          } else if (lastTurn.intent != null) {
            todayBody = LocalOriResponder.reply(
              intent: lastTurn.intent ?? OriIntent.general,
              snapshot: snapshot,
              now: now,
              languageCode: languageCode,
              l10n: l10n,
              privacy: privacy,
            );
          }
        }
        return Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(inset, 8, inset, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    StaggeredEntrance(
                      index: 0,
                      offset: 8,
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.oriTitle,
                                style: OrreryTypography.screenTitle(colors.ink),
                              ),
                            ),
                          ),
                          OrreryIconButton(
                            key: const Key('ori-settings'),
                            icon: OrrerySymbols.settings_rounded,
                            label: l10n.oriSettings,
                            background: colors.surface,
                            onTap: () => unawaited(
                              showOrrerySheet<void>(
                                context: context,
                                builder: (BuildContext sheetContext) =>
                                    const OriAiSettingsSheet(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          OrreryIconButton(
                            key: const Key('ori-clear'),
                            icon: OrrerySymbols.history_rounded,
                            label: l10n.actionReset,
                            background: colors.surface,
                            onTap: _turns.isEmpty
                                ? null
                                : () => setState(_turns.clear),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: StaggeredEntrance(
                        index: 1,
                        offset: 0,
                        scaleFrom: 0.84,
                        rotationFrom: 0.04,
                        child: Image.asset(
                          'assets/images/orrery/ori.webp',
                          width: 150,
                          height: 132,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    StaggeredEntrance(
                      index: 2,
                      offset: 8,
                      child: Text(
                        l10n.oriHowCanIHelp,
                        textAlign: TextAlign.center,
                        style: OrreryTypography.sectionTitle(
                          colors.ink,
                        ).copyWith(fontSize: 23, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_turns.isNotEmpty)
                      for (
                        int i = 0;
                        i <
                            (_turns.last.isUser || _turns.last.pending
                                ? _turns.length
                                : _turns.length - 1);
                        i++
                      )
                        _MessageBubble(
                          key: ValueKey<String>('ori-message-$i'),
                          turn: _turns[i],
                          isUser: _turns[i].isUser,
                          snapshot: snapshot,
                          now: now,
                          languageCode: languageCode,
                          l10n: l10n,
                          privacy: privacy,
                        ),
                    _TodayCard(
                      snapshot: snapshot,
                      now: now,
                      languageCode: languageCode,
                      privacy: privacy,
                      onSchedule: () => unawaited(
                        showAddAgendaDialog(
                          context,
                          repository: ref.read(activeLedgerRepositoryProvider),
                          snapshot: snapshot,
                          now: now,
                        ),
                      ),
                      body: todayBody,
                      notice: lastTurn != null && !lastTurn.isUser
                          ? lastTurn.notice
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (int i = 0; i < suggestions.length; i++)
                          StaggeredEntrance(
                            index: 3 + i,
                            offset: 8,
                            scaleFrom: 0.94,
                            child: OrreryPill(
                              key: ValueKey<String>('ori-suggestion-$i'),
                              label: suggestions[i].$1,
                              background: colors.tint,
                              foreground: colors.brand,
                              onTap: () => _ask(suggestions[i].$2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(inset, 4, inset, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    OrrerySymbols.lock_outline_rounded,
                    size: 13,
                    color: colors.muted,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: OrreryMotion.of(context, OrreryMotion.fast),
                      child: Text(
                        aiSettings.enabled
                            ? l10n.oriCloudMode(aiSettings.provider.displayName)
                            : l10n.oriLocalMode,
                        key: ValueKey<String>(
                          aiSettings.enabled
                              ? aiSettings.provider.name
                              : 'local',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrreryTypography.caption(colors.muted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset,
                6,
                inset,
                keyboardOpen ? 10 : OrreryLayout.bottomClearance(context),
              ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 62),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: <Widget>[
                    OrreryPressable(
                      onTap: () => _focus.requestFocus(),
                      semanticLabel: l10n.actionAdd,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.soft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          OrrerySymbols.add_rounded,
                          size: 23,
                          color: colors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        key: const Key('ori-input'),
                        controller: _input,
                        focusNode: _focus,
                        style: OrreryTypography.body(colors.ink),
                        cursorColor: colors.brand,
                        textInputAction: TextInputAction.send,
                        onChanged: (String value) {
                          final bool hasDraft = value.trim().isNotEmpty;
                          if (hasDraft != _hasDraft) {
                            setState(() => _hasDraft = hasDraft);
                          }
                        },
                        onSubmitted: _ask,
                        decoration: InputDecoration(
                          hintText: l10n.oriAskHint,
                          hintStyle: OrreryTypography.body(colors.muted),
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    OrreryPressable(
                      key: const Key('ori-send'),
                      onTap: _hasDraft && !_pending
                          ? () => _ask(_input.text)
                          : null,
                      enabled: _hasDraft && !_pending,
                      semanticLabel: l10n.oriSend,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.brand,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedSwitcher(
                          duration: OrreryMotion.of(context, OrreryMotion.fast),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              },
                          child: Icon(
                            _hasDraft
                                ? OrrerySymbols.arrow_upward_rounded
                                : OrrerySymbols.mic_none_rounded,
                            key: ValueKey<bool>(_hasDraft),
                            size: 21,
                            color: colors.onBrand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );

    return Scaffold(
      backgroundColor: colors.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(bottom: false, child: content),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.snapshot,
    required this.now,
    required this.languageCode,
    required this.privacy,
    required this.onSchedule,
    required this.body,
    this.notice,
  });

  final LedgerSnapshot snapshot;
  final DateTime now;
  final String languageCode;
  final bool privacy;
  final VoidCallback onSchedule;
  final String body;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final int limit = snapshot.dailyLimitMinor;
    final int available = limit <= 0 ? 0 : snapshot.availableForDay(now);
    final double ratio = usageRatio(
      usedMinor: snapshot.spentOn(now) + snapshot.reservedMinor,
      limitMinor: limit <= 0 ? 1 : limit,
    );
    return OrreryCard(
      color: colors.mint,
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(OrrerySymbols.planet_rounded, size: 22, color: colors.brand),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.oriTodayTitle,
                  style: OrreryTypography.sectionTitle(colors.onMint)
                      .copyWith(fontSize: 19),
                ),
              ),
              Icon(
                OrrerySymbols.open_in_full_rounded,
                size: 19,
                color: colors.brand,
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: OrreryAnimatedMoney(
              valueMinor: available,
              languageCode: languageCode,
              hidden: privacy,
              hiddenText: l10n.amountMasked,
              hiddenLabel: l10n.amountHidden,
              animate: !privacy,
              style: OrreryTypography.amountLarge(colors.onMint).copyWith(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.85,
              ),
            ),
          ),
          const SizedBox(height: 14),
          OrreryProgressBar(
            value: ratio,
            color: colors.good,
            trackColor: colors.surface.withValues(alpha: 0.72),
            height: 8,
            hidden: privacy,
            semanticLabel: privacy ? l10n.amountHidden : null,
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: OrreryMotion.of(context, OrreryMotion.normal),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              body,
              key: ValueKey<String>(body),
              style: OrreryTypography.body(colors.onMint).copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.38,
              ),
            ),
          ),
          if (notice != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(notice!, style: OrreryTypography.caption(colors.bad)),
          ],
          const SizedBox(height: 16),
          OrreryPressable(
            onTap: onSchedule,
            semanticLabel: l10n.oriScheduleDinner,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    OrrerySymbols.edit_calendar_rounded,
                    size: 20,
                    color: colors.brand,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.oriScheduleDinner,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.button(colors.brand),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.turn,
    required this.isUser,
    required this.snapshot,
    required this.now,
    required this.languageCode,
    required this.l10n,
    required this.privacy,
  });

  final _Turn turn;
  final bool isUser;
  final LedgerSnapshot snapshot;
  final DateTime now;
  final String languageCode;
  final AppLocalizations l10n;
  final bool privacy;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final String text;
    if (isUser) {
      text = turn.text;
    } else if (turn.pending) {
      text = l10n.oriThinking;
    } else if (turn.reply != null && turn.reply!.isNotEmpty) {
      text = turn.reply!;
    } else {
      text = LocalOriResponder.reply(
        intent: turn.intent ?? OriIntent.general,
        snapshot: snapshot,
        now: now,
        languageCode: languageCode,
        l10n: l10n,
        privacy: privacy,
      );
    }
    return StaggeredEntrance(
      index: 0,
      offset: 10,
      scaleFrom: 0.96,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.84,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isUser ? colors.brand : colors.mint,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(24),
                  topRight: const Radius.circular(24),
                  bottomLeft: Radius.circular(isUser ? 24 : 8),
                  bottomRight: Radius.circular(isUser ? 8 : 24),
                ),
              ),
              child: Text(
                text,
                style: OrreryTypography.body(
                  isUser ? colors.onBrand : colors.onMint,
                ).copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
