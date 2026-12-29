import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../composer/domain/quick_entry_parser.dart';
import '../../ledger/presentation/budget_dialogs.dart';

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

  Future<void> _comingSoon(String feature) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showUnavailableSheet(
      context,
      title: l10n.quickAddUnavailableTitle(feature),
      body: l10n.quickAddUnavailableBody,
    );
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
          OrreryTabs<_QuickTab>(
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
          const SizedBox(height: 14),
          if (_tab == _QuickTab.type) ...<Widget>[
            OrreryTextField(
              controller: _aiController,
              fieldKey: const Key('quick-add-ai-field'),
              hint: l10n.quickAddAiHint,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submitTyped(),
              suffix: IconButton(
                tooltip: l10n.oriSend,
                onPressed: _submitTyped,
                icon: Icon(Icons.arrow_upward_rounded, color: colors.brand),
              ),
            ),
            if (_aiNotice) ...<Widget>[
              const SizedBox(height: 10),
              _NoticeCard(
                icon: Icons.auto_awesome_rounded,
                message: l10n.quickAddAiUnavailable,
              ),
            ],
          ] else if (_tab == _QuickTab.voice)
            _NoticeCard(
              icon: Icons.mic_off_rounded,
              message: l10n.quickAddVoiceUnavailable,
            )
          else if (_tab == _QuickTab.scan)
            _NoticeCard(
              icon: Icons.document_scanner_outlined,
              message: l10n.quickAddScanUnavailable,
            )
          else
            Text(
              l10n.quickAddManualHint,
              style: OrreryTypography.bodySmall(colors.muted),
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
                  icon: Icons.north_east_rounded,
                  background: colors.peach,
                  iconColor: colors.bad,
                  semanticLabel: l10n.quickAddExpense,
                  onTap: () => _openComposer('expense'),
                ),
                _ActionTile(
                  label: l10n.quickAddIncome,
                  icon: Icons.south_west_rounded,
                  background: colors.mint,
                  iconColor: colors.good,
                  semanticLabel: l10n.quickAddIncome,
                  onTap: () => _openComposer('income'),
                ),
                _ActionTile(
                  label: l10n.quickAddTransfer,
                  icon: Icons.swap_horiz_rounded,
                  background: colors.tint,
                  iconColor: colors.brand,
                  semanticLabel: l10n.quickAddTransfer,
                  onTap: _openTransfer,
                ),
                _ActionTile(
                  label: l10n.quickAddAgenda,
                  icon: Icons.event_available_rounded,
                  background: colors.sky,
                  iconColor: colors.brand,
                  semanticLabel: l10n.quickAddAgenda,
                  onTap: () => _goBranch('/agenda'),
                ),
                _ActionTile(
                  label: l10n.quickAddInvestment,
                  icon: Icons.pie_chart_rounded,
                  background: colors.mint,
                  iconColor: colors.good,
                  soonLabel: l10n.comingSoonBadge,
                  semanticLabel: l10n.quickAddInvestment,
                  onTap: () => _comingSoon(l10n.quickAddInvestment),
                ),
                _ActionTile(
                  label: l10n.quickAddTradingJournal,
                  icon: Icons.menu_book_rounded,
                  background: colors.tint,
                  iconColor: colors.brand,
                  soonLabel: l10n.comingSoonBadge,
                  semanticLabel: l10n.quickAddTradingJournal,
                  onTap: () => _comingSoon(l10n.quickAddTradingJournal),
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
                        child: tiles[i],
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
                            Expanded(child: tiles[row]),
                            const SizedBox(width: 10),
                            Expanded(child: tiles[row + 1]),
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
              final bool twoRows = factor >= 1.5 || constraints.maxWidth < 300;
              final int columns = twoRows ? 2 : 4;
              final double width =
                  (constraints.maxWidth - (columns - 1) * 8) / columns;
              return Wrap(
                spacing: 8,
                runSpacing: 12,
                children: <Widget>[
                  _CircleShortcut(
                    width: width,
                    label: l10n.quickAddHabit,
                    icon: Icons.repeat_rounded,
                    background: colors.mint,
                    iconColor: colors.good,
                    onTap: () => _comingSoon(l10n.quickAddHabit),
                  ),
                  _CircleShortcut(
                    width: width,
                    label: l10n.quickAddDebt,
                    icon: Icons.credit_card_rounded,
                    background: colors.peach,
                    iconColor: colors.bad,
                    onTap: () => _comingSoon(l10n.quickAddDebt),
                  ),
                  _CircleShortcut(
                    width: width,
                    label: l10n.quickAddSavings,
                    icon: Icons.savings_rounded,
                    background: colors.tint,
                    iconColor: colors.brand,
                    onTap: () => _comingSoon(l10n.quickAddSavings),
                  ),
                  _CircleShortcut(
                    width: width,
                    label: l10n.quickAddAskOri,
                    icon: Icons.auto_awesome_rounded,
                    background: colors.sky,
                    iconColor: colors.brand,
                    onTap: () => _goBranch('/ori'),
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
    this.soonLabel,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;
  final String semanticLabel;
  final VoidCallback onTap;
  final String? soonLabel;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: soonLabel == null
          ? semanticLabel
          : '$semanticLabel, ${soonLabel!}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(label, style: OrreryTypography.cardTitle(colors.ink)),
                  if (soonLabel != null) ...<Widget>[
                    const SizedBox(height: 5),
                    OrreryBadge(
                      label: soonLabel!,
                      background: colors.surface,
                      foreground: colors.muted,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleShortcut extends StatelessWidget {
  const _CircleShortcut({
    required this.width,
    required this.label,
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.onTap,
  });

  final double width;
  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return SizedBox(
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
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: OrreryTypography.labelSmall(colors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
