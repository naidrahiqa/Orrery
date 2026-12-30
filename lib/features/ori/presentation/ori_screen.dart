import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../domain/local_ori.dart';

/// An in-memory turn. Assistant turns store only the classified intent and
/// are rendered from the live snapshot, language, and privacy settings, so a
/// reply can never keep showing an amount after privacy mode is turned on.
class _Turn {
  const _Turn.user(this.text) : isUser = true, intent = null;
  const _Turn.assistant(this.intent) : isUser = false, text = '';

  final bool isUser;
  final String text;
  final OriIntent? intent;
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

  void _ask(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) return;
    final OriIntent intent = LocalOriResponder.classify(text);
    setState(() {
      _turns
        ..add(_Turn.user(text))
        ..add(_Turn.assistant(intent));
      _input.clear();
      _hasDraft = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: OrreryMotion.of(context, OrreryMotion.normal),
        curve: OrreryMotion.enterCurve,
      );
    });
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
        final List<String> suggestions = <String>[
          l10n.oriSuggestionBudget,
          l10n.oriSuggestionSpending,
          l10n.oriSuggestionAgenda,
        ];
        return Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(inset, 8, inset, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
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
                          key: const Key('ori-clear'),
                          icon: Icons.history_rounded,
                          label: l10n.actionReset,
                          background: colors.surface,
                          onTap: _turns.isEmpty
                              ? null
                              : () => setState(_turns.clear),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Image.asset(
                        'assets/images/orrery/ori.webp',
                        width: 150,
                        height: 132,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.oriHowCanIHelp,
                      textAlign: TextAlign.center,
                      style: OrreryTypography.greeting(colors.ink),
                    ),
                    const SizedBox(height: 16),
                    if (_turns.isEmpty)
                      _TodayCard(
                        snapshot: snapshot,
                        now: now,
                        languageCode: languageCode,
                        privacy: privacy,
                      )
                    else
                      for (int i = 0; i < _turns.length; i++)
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
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (int i = 0; i < suggestions.length; i++)
                          OrreryPill(
                            key: ValueKey<String>('ori-suggestion-$i'),
                            label: suggestions[i],
                            background: colors.tint,
                            foreground: colors.brand,
                            onTap: () => _ask(suggestions[i]),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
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
                    Icons.lock_outline_rounded,
                    size: 13,
                    color: colors.muted,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l10n.oriLocalMode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.caption(colors.muted),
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
                          Icons.add_rounded,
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
                      onTap: _hasDraft ? () => _ask(_input.text) : null,
                      enabled: _hasDraft,
                      semanticLabel: l10n.oriSend,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.brand,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _hasDraft
                              ? Icons.arrow_upward_rounded
                              : Icons.mic_none_rounded,
                          size: 21,
                          color: colors.onBrand,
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
  });

  final LedgerSnapshot snapshot;
  final DateTime now;
  final String languageCode;
  final bool privacy;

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
              Icon(Icons.public_rounded, size: 22, color: colors.brand),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.oriTodayTitle,
                  style: OrreryTypography.sectionTitle(colors.onMint),
                ),
              ),
              Icon(Icons.open_in_full_rounded, size: 19, color: colors.brand),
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
              style: OrreryTypography.amountLarge(colors.onMint)
                  .copyWith(fontSize: 32, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          OrreryProgressBar(
            value: ratio,
            color: colors.good,
            trackColor: colors.surface.withValues(alpha: 0.72),
            height: 8,
            hidden: privacy,
            semanticLabel: privacy ? l10n.amountHidden : null,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homeOfBudget(
              privacy ? l10n.amountMasked : Money.format(limit, languageCode),
            ),
            style: OrreryTypography.label(colors.onMint)
                .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.oriBody,
            style: OrreryTypography.bodySmall(colors.onMint)
                .copyWith(fontWeight: FontWeight.w500, height: 1.4),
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
    final String text = isUser
        ? turn.text
        : LocalOriResponder.reply(
            intent: turn.intent ?? OriIntent.general,
            snapshot: snapshot,
            now: now,
            languageCode: languageCode,
            l10n: l10n,
            privacy: privacy,
          );
    return Padding(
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
    );
  }
}
