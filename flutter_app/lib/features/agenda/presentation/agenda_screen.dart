import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../home/presentation/home_widgets.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import 'agenda_dialogs.dart';
import 'agenda_widgets.dart';

class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  final Set<String> _busy = <String>{};

  Future<void> _run(
    String agendaId,
    Future<void> Function() action,
    AppLocalizations l10n,
  ) async {
    if (_busy.contains(agendaId)) return;
    setState(() => _busy.add(agendaId));
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        showOrrerySnackBar(context, ledgerErrorText(l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(agendaId));
    }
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

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: ledger.when(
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
            final DateTime now = ref.watch(clockProvider)();
            final String today = dayKey(now);
            final List<Agenda> agendas = snapshot.agendasOn(today)
              ..sort((Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt));
            final int total = agendas
                .where((Agenda a) => a.stage != stageCancelled)
                .length;
            final int done = agendas
                .where((Agenda a) => a.stage == stageDone)
                .length;
            final bool anyRunning = agendas.any(
              (Agenda a) => a.stage == stageRunning,
            );

            Future<void> addAgenda() async {
              await showAddAgendaDialog(
                context,
                repository: ref.read(activeLedgerRepositoryProvider),
                snapshot: snapshot,
                now: now,
              );
            }

            return CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.agendaTitle,
                                style: OrreryTypography.screenTitle(colors.ink),
                              ),
                            ),
                            OrreryPill(
                              key: const Key('agenda-add'),
                              label: l10n.agendaAdd,
                              icon: Icons.add_rounded,
                              background: colors.brand,
                              foreground: colors.onBrand,
                              onTap: () => unawaited(addAgenda()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        OrreryCard(
                          color: colors.mint,
                          borderRadius: OrreryRadius.mintCard,
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: <Widget>[
                              AgendaRing(
                                done: done,
                                total: total,
                                size: 62,
                                stroke: 6,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      l10n.agendaSummaryTitle,
                                      style: OrreryTypography.labelSmall(
                                        colors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.agendaProgressCount(done, total),
                                      style: OrreryTypography.cardTitle(
                                        colors.ink,
                                      ),
                                    ),
                                    if (anyRunning) ...<Widget>[
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.agendaRunningHint,
                                        style: OrreryTypography.labelSmall(
                                          colors.muted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (agendas.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: inset),
                      child: OrreryEmptyState(
                        icon: Icons.event_available_rounded,
                        title: l10n.agendaEmpty,
                        body: l10n.agendaEmptyHint,
                        actionLabel: l10n.agendaAdd,
                        onAction: () => unawaited(addAgenda()),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: inset),
                    sliver: SliverList.builder(
                      itemCount: agendas.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Agenda agenda = agendas[index];
                        final bool busy = _busy.contains(agenda.id);
                        return AgendaCard(
                          key: ValueKey<String>('agenda-card-${agenda.id}'),
                          agenda: agenda,
                          languageCode: languageCode,
                          privacy: privacy,
                          busy: busy,
                          onStart: () => unawaited(
                            _run(
                              agenda.id,
                              () => ref
                                  .read(activeLedgerRepositoryProvider)
                                  .startAgenda(agenda.id),
                              l10n,
                            ),
                          ),
                          onPause: () => unawaited(
                            _run(
                              agenda.id,
                              () => ref
                                  .read(activeLedgerRepositoryProvider)
                                  .pauseAgenda(agenda.id),
                              l10n,
                            ),
                          ),
                          onComplete: () => unawaited(
                            showAgendaPaymentSheet(
                              context,
                              repository: ref.read(
                                activeLedgerRepositoryProvider,
                              ),
                              snapshot: snapshot,
                              agenda: agenda,
                              now: now,
                              privacy: privacy,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: OrreryLayout.bottomClearance(context) + 8,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
