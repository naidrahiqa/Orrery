import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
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
  final List<_Turn> _turns = <_Turn>[];
  bool _hasDraft = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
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
              child: ListView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(inset, 12, inset, 12),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.oriTitle,
                      style: OrreryTypography.screenTitle(colors.ink),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OrreryCard(
                    borderRadius: OrreryRadius.mintCard,
                    color: colors.mint,
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(5),
                          child: Image.asset(
                            'assets/images/orrery/ori.webp',
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.oriGreeting,
                                style: OrreryTypography.cardTitle(colors.ink),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.oriBody,
                                style: OrreryTypography.bodySmall(colors.ink),
                              ),
                              const SizedBox(height: 8),
                              OrreryBadge(
                                label: l10n.oriLocalMode,
                                icon: Icons.offline_bolt_rounded,
                                background: colors.surface,
                                foreground: colors.good,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.tint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: colors.brand,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.oriPhaseNote,
                            style: OrreryTypography.bodySmall(colors.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (int i = 0; i < suggestions.length; i++)
                        OrreryPill(
                          key: ValueKey<String>('ori-suggestion-$i'),
                          label: suggestions[i],
                          icon: Icons.auto_awesome_rounded,
                          background: colors.soft,
                          foreground: colors.ink,
                          onTap: () => _ask(suggestions[i]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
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
              child: OrreryTextField(
                controller: _input,
                fieldKey: const Key('ori-input'),
                hint: l10n.oriAskHint,
                textInputAction: TextInputAction.send,
                onChanged: (String value) {
                  final bool hasDraft = value.trim().isNotEmpty;
                  if (hasDraft != _hasDraft) {
                    setState(() => _hasDraft = hasDraft);
                  }
                },
                onSubmitted: _ask,
                suffix: IconButton(
                  key: const Key('ori-send'),
                  tooltip: l10n.oriSend,
                  onPressed: _hasDraft ? () => _ask(_input.text) : null,
                  icon: Icon(
                    Icons.arrow_upward_rounded,
                    color: _hasDraft ? colors.brand : colors.muted,
                  ),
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
    final String label = isUser ? l10n.oriUserLabel : l10n.oriAssistantLabel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(label, style: OrreryTypography.caption(colors.muted)),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.82,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: isUser ? colors.brand : colors.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isUser ? 20 : 6),
                    bottomRight: Radius.circular(isUser ? 6 : 20),
                  ),
                  border: isUser ? null : Border.all(color: colors.outline),
                ),
                child: Text(
                  text,
                  style: OrreryTypography.body(
                    isUser ? colors.onBrand : colors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
