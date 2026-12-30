import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../l10n/app_localizations.dart';
import '../../composer/domain/quick_entry_parser.dart';

enum _QuickTab { type, voice, scan, manual }

/// Bottom sheet content for the centre navigation button. It replaces the
/// previous route when opening the composer so a save pops back to the shell.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key});

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final TextEditingController _aiController = TextEditingController();
  _QuickTab _tab = _QuickTab.type;
  bool _aiNotice = false;

  @override
  void dispose() {
    _aiController.dispose();
    super.dispose();
  }

  void _showAiNotice() {
    FocusScope.of(context).unfocus();
    setState(() => _aiNotice = true);
  }

  void _submitTyped() {
    final QuickEntryDraft? draft = QuickEntryParser.parse(_aiController.text);
    if (draft == null) {
      _showAiNotice();
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.pushReplacement('/compose/${draft.kind}', extra: draft);
  }

  void _openComposer(String kind) {
    // Dismiss any stale snackbar (for example “Expense saved · Undo”) before
    // the composer mounts, so it can never sit on top of the custom keypad.
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.pushReplacement('/compose/$kind');
  }

  void _openTransfer() {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.pushReplacement('/transfer');
  }

  void _goBranch(String location) {
    context.go(location);
  }

  void _openFeature(String location) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.pushReplacement(location);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;

    return OrrerySheetFrame(
      title: l10n.quickAddTitle,
      onClose: () => Navigator.of(context).pop(),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AnimatedSwitcher(
            duration: OrreryMotion.of(context, OrreryMotion.normal),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            layoutBuilder:
                (Widget? currentChild, List<Widget> previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[...previousChildren, ?currentChild],
                  );
                },
            child: KeyedSubtree(
              key: ValueKey<_QuickTab>(_tab),
              child: _tab == _QuickTab.type
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        StaggeredEntrance(
                          index: 0,
                          offset: 8,
                          child: OrreryTextField(
                            controller: _aiController,
                            fieldKey: const Key('quick-add-ai-field'),
                            hint: l10n.quickAddAiHint,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _submitTyped(),
                            prefix: Icon(
                              OrrerySymbols.wand_stars_rounded,
                              color: colors.brand,
                              size: 21,
                            ),
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: OrreryMotion.of(context, OrreryMotion.fast),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: _aiNotice
                              ? Padding(
                                  key: const ValueKey<bool>(true),
                                  padding: const EdgeInsets.only(top: 10),
                                  child: _NoticeCard(
                                    icon: OrrerySymbols.wand_stars_rounded,
                                    message: l10n.quickAddAiUnavailable,
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey<bool>(false),
                                ),
                        ),
                      ],
                    )
                  : _tab == _QuickTab.voice
                  ? _NoticeCard(
                      icon: OrrerySymbols.mic_off_rounded,
                      message: l10n.quickAddVoiceUnavailable,
                    )
                  : _tab == _QuickTab.scan
                  ? _NoticeCard(
                      icon: OrrerySymbols.document_scanner_rounded,
                      message: l10n.quickAddScanUnavailable,
                    )
                  : Text(
                      l10n.quickAddManualHint,
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          StaggeredEntrance(
            index: 1,
            offset: 8,
            child: OrreryTabs<_QuickTab>(
              values: _QuickTab.values,
              selected: _tab,
              labelOf: (_QuickTab tab) {
                switch (tab) {
                  case _QuickTab.type:
                    return l10n.quickAddTabType;
                  case _QuickTab.voice:
                    return l10n.quickAddTabVoice;
                  case _QuickTab.scan:
                    return l10n.quickAddTabScan;
                  case _QuickTab.manual:
                    return l10n.quickAddTabManual;
                }
              },
              onChanged: (_QuickTab tab) => setState(() {
                _tab = tab;
                _aiNotice = false;
              }),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double factor =
                  MediaQuery.textScalerOf(context).scale(14) / 14;
              final bool singleColumn =
                  factor >= 1.5 || constraints.maxWidth < 300;
              final List<Widget> tiles = <Widget>[
                _ActionTile(
                  label: l10n.quickAddExpense,
                  icon: OrrerySymbols.north_east_rounded,
                  background: colors.peach,
                  iconColor: colors.bad,
                  semanticLabel: l10n.quickAddExpense,
                  onTap: () => _openComposer('expense'),
                ),
                _ActionTile(
                  label: l10n.quickAddIncome,
                  icon: OrrerySymbols.south_west_rounded,
                  background: colors.mint,
                  iconColor: colors.good,
                  semanticLabel: l10n.quickAddIncome,
                  onTap: () => _openComposer('income'),
                ),
                _ActionTile(
                  label: l10n.quickAddTransfer,
                  icon: OrrerySymbols.swap_horiz_rounded,
                  background: colors.tint,
                  iconColor: colors.brand,
                  semanticLabel: l10n.quickAddTransfer,
                  onTap: _openTransfer,
                ),
                _ActionTile(
                  label: l10n.quickAddAgenda,
                  icon: OrrerySymbols.edit_calendar_rounded,
                  background: colors.sky,
                  iconColor: colors.ink,
                  semanticLabel: l10n.quickAddAgenda,
                  onTap: () => _goBranch('/agenda'),
                ),
                _ActionTile(
                  label: l10n.quickAddInvestment,
                  icon: OrrerySymbols.pie_chart_outline_rounded,
                  background: colors.mint,
                  iconColor: colors.good,
                  semanticLabel: l10n.quickAddInvestment,
                  onTap: () => _openFeature('/investments'),
                ),
                _ActionTile(
                  label: l10n.quickAddTradingJournal,
                  icon: OrrerySymbols.edit_note_rounded,
                  background: colors.tint,
                  iconColor: colors.brand,
                  semanticLabel: l10n.quickAddTradingJournal,
                  onTap: () => _openFeature('/trading'),
                ),
              ];
              if (singleColumn) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < tiles.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == tiles.length - 1 ? 0 : 10,
                        ),
                        child: StaggeredEntrance(
                          index: i + 2,
                          offset: 10,
                          scaleFrom: 0.96,
                          child: tiles[i],
                        ),
                      ),
                  ],
                );
              }
              return Column(
                children: <Widget>[
                  for (int row = 0; row < tiles.length; row += 2)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: row + 2 < tiles.length ? 10 : 0,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: StaggeredEntrance(
                                index: row + 2,
                                offset: 10,
                                scaleFrom: 0.96,
                                child: tiles[row],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StaggeredEntrance(
                                index: row + 3,
                                offset: 10,
                                scaleFrom: 0.96,
                                child: tiles[row + 1],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double factor =
                  MediaQuery.textScalerOf(context).scale(14) / 14;
              final bool compact = factor >= 1.5 || constraints.maxWidth < 300;
              final int columns = compact ? 3 : 6;
              const double gap = 4;
              final double width =
                  (constraints.maxWidth - (columns - 1) * gap) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: 12,
                children: <Widget>[
                  _CircleShortcut(
                    index: 0,
                    width: width,
                    label: l10n.quickAddHabit,
                    icon: OrrerySymbols.repeat_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _openFeature('/habits'),
                  ),
                  _CircleShortcut(
                    index: 1,
                    width: width,
                    label: l10n.quickAddDebt,
                    icon: OrrerySymbols.payments_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _openFeature('/debts'),
                  ),
                  _CircleShortcut(
                    index: 2,
                    width: width,
                    label: l10n.quickAddSavings,
                    icon: OrrerySymbols.savings_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _openFeature('/savings'),
                  ),
                  _CircleShortcut(
                    index: 3,
                    width: width,
                    label: l10n.quickAddAskOri,
                    icon: OrrerySymbols.planet_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _goBranch('/ori'),
                  ),
                  _CircleShortcut(
                    index: 4,
                    width: width,
                    label: l10n.budgetTitle,
                    icon: OrrerySymbols.pie_chart_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _openFeature('/budget'),
                  ),
                  _CircleShortcut(
                    index: 5,
                    width: width,
                    label: l10n.focusTitle,
                    icon: OrrerySymbols.timer_rounded,
                    background: colors.soft,
                    iconColor: colors.ink,
                    onTap: () => _openFeature('/focus'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: colors.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: OrreryTypography.bodySmall(colors.ink)),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 22, color: iconColor),
                const Spacer(),
                Icon(
                  OrrerySymbols.add_rounded,
                  size: 20,
                  color: colors.ink.withValues(alpha: 0.55),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.sectionTitle(colors.ink)
                  .copyWith(fontSize: 18, height: 1.23),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleShortcut extends StatelessWidget {
  const _CircleShortcut({
    required this.index,
    required this.width,
    required this.label,
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.onTap,
  });

  final int index;
  final double width;
  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return StaggeredEntrance(
      index: index + 2,
      offset: 8,
      scaleFrom: 0.9,
      child: SizedBox(
        width: width,
        child: OrreryPressable(
          onTap: onTap,
          semanticLabel: label,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: OrreryTypography.labelSmall(colors.ink)
                        .copyWith(fontSize: 12, fontWeight: FontWeight.w600),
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
