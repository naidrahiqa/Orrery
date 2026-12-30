import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../budget/presentation/budget_labels.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../../planning/presentation/planning_frame.dart';
import '../../planning/presentation/planning_widgets.dart';
import '../domain/focus_math.dart';

class FocusHistoryScreen extends ConsumerWidget {
  const FocusHistoryScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    FocusSession session,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, session.title);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .deleteFocusSession(session.id);
      if (context.mounted) {
        showOrrerySnackBar(context, l10n.planDeletedToast);
      }
    } on Object catch (error) {
      if (context.mounted) {
        showOrrerySnackBar(context, ledgerErrorText(l10n, error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final DateTime now = ref.watch(clockProvider)();

    return PlanningScreenFrame(
      title: l10n.focusHistoryTitle,
      backKey: const Key('focus-history-back'),
      fallbackLocation: '/focus',
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final ({
          List<FocusSession> today,
          List<FocusSession> yesterday,
          List<FocusSession> older,
        })
        groups = groupFocusSessions(snapshot.focusSessions, now);
        final bool empty =
            groups.today.isEmpty &&
            groups.yesterday.isEmpty &&
            groups.older.isEmpty;
        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            if (empty)
              OrreryEmptyState(
                key: const Key('focus-history-empty'),
                icon: OrrerySymbols.history_rounded,
                title: l10n.focusHistoryEmptyTitle,
                body: l10n.focusHistoryEmptyBody,
              )
            else ...<Widget>[
              if (groups.today.isNotEmpty) ...<Widget>[
                _HistorySection(
                  label: l10n.focusToday,
                  sessions: groups.today,
                  languageCode: languageCode,
                  l10n: l10n,
                  onDelete: (FocusSession session) =>
                      unawaited(_delete(context, ref, session)),
                ),
                const SizedBox(height: 14),
              ],
              if (groups.yesterday.isNotEmpty) ...<Widget>[
                _HistorySection(
                  label: l10n.focusYesterday,
                  sessions: groups.yesterday,
                  languageCode: languageCode,
                  l10n: l10n,
                  onDelete: (FocusSession session) =>
                      unawaited(_delete(context, ref, session)),
                ),
                const SizedBox(height: 14),
              ],
              if (groups.older.isNotEmpty)
                _HistorySection(
                  label: l10n.focusOlder,
                  sessions: groups.older,
                  languageCode: languageCode,
                  l10n: l10n,
                  onDelete: (FocusSession session) =>
                      unawaited(_delete(context, ref, session)),
                ),
            ],
            const SizedBox(height: 8),
            Center(
              child: OrreryPill(
                key: const Key('focus-history-open-stats'),
                label: l10n.focusSeeStats,
                icon: OrrerySymbols.insights_rounded,
                background: context.colors.tint,
                foreground: context.colors.brand,
                onTap: () => context.push('/focus/stats'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.label,
    required this.sessions,
    required this.languageCode,
    required this.l10n,
    required this.onDelete,
  });

  final String label;
  final List<FocusSession> sessions;
  final String languageCode;
  final AppLocalizations l10n;
  final ValueChanged<FocusSession> onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(label, style: OrreryTypography.sectionTitle(colors.ink)),
        ),
        const SizedBox(height: 8),
        for (final FocusSession session in sessions)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _HistoryCard(
              session: session,
              languageCode: languageCode,
              l10n: l10n,
              onDelete: () => onDelete(session),
            ),
          ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.session,
    required this.languageCode,
    required this.l10n,
    required this.onDelete,
  });

  final FocusSession session;
  final String languageCode;
  final AppLocalizations l10n;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final String title = localizedSeedText(l10n, session.title);
    final int minutes = session.focusedSeconds ~/ 60;
    final bool early = session.status == focusStatusEndedEarly;
    return OrreryCard(
      key: ValueKey<String>('focus-history-card-${session.id}'),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          PlanIconBadge(
            icon: focusIcon(session.iconKey),
            background: early ? colors.peach : colors.tint,
            foreground: early ? colors.bad : colors.brand,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: OrreryTypography.cardTitle(colors.ink)),
                const SizedBox(height: 3),
                Text(
                  l10n.focusSessionMeta(
                    formatTime(session.endedAt, languageCode),
                    minutes,
                  ),
                  style: OrreryTypography.bodySmall(colors.muted),
                ),
              ],
            ),
          ),
          if (early) ...<Widget>[
            const SizedBox(width: 6),
            OrreryBadge(
              label: l10n.focusEndedEarly,
              background: colors.peach,
              foreground: colors.bad,
            ),
          ],
          const SizedBox(width: 4),
          OrreryIconButton(
            key: ValueKey<String>('focus-history-delete-${session.id}'),
            icon: OrrerySymbols.delete_outline_rounded,
            label: l10n.actionDelete,
            size: 40,
            iconSize: 19,
            background: colors.soft,
            foreground: colors.muted,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
