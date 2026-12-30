import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/presentation/ledger_labels.dart';

Color agendaStageColor(
  AppLocalizations l10n,
  OrreryColors colors,
  String stage,
) {
  switch (stage) {
    case stageRunning:
      return colors.warn;
    case stageDone:
      return colors.good;
    case stageCancelled:
      return colors.muted;
    case stagePlanned:
    default:
      return colors.brand;
  }
}

Color agendaStageBackground(
  AppLocalizations l10n,
  OrreryColors colors,
  String stage,
) {
  switch (stage) {
    case stageRunning:
      return colors.warnSoft;
    case stageDone:
      return colors.goodSoft;
    case stageCancelled:
      return colors.soft;
    case stagePlanned:
    default:
      return colors.tint;
  }
}

String agendaCategoryLabel(AppLocalizations l10n, Agenda agenda) {
  switch (agenda.title) {
    case '@seed:agenda_dinner':
      return l10n.agendaCategoryPersonal;
    case '@seed:agenda_standup':
    case '@seed:agenda_review':
    case '@seed:agenda_report':
    case '@seed:agenda_kickoff':
      return l10n.agendaCategoryWork;
    default:
      return '';
  }
}

String agendaSubtitle({
  required AppLocalizations l10n,
  required Agenda agenda,
  required String languageCode,
  required bool privacy,
}) {
  final String category = agendaCategoryLabel(l10n, agenda);
  final String stageLabel = agendaStageLabel(l10n, agenda.stage);
  String detail = '';
  if (agenda.estimateMinor > 0) {
    final String amount = privacy
        ? l10n.amountMasked
        : Money.format(agenda.estimateMinor, languageCode);
    detail = agenda.stage == stageRunning
        ? l10n.agendaReserved(amount)
        : l10n.agendaEstimateShort(amount);
  }
  if (category.isEmpty) {
    return detail.isEmpty ? stageLabel : detail;
  }
  if (detail.isEmpty) return category;
  return '$category · $detail';
}

/// Compact agenda row shown on Home with a single trailing action button.
class AgendaCompactRow extends StatelessWidget {
  const AgendaCompactRow({
    super.key,
    required this.agenda,
    required this.languageCode,
    required this.privacy,
    required this.onOpen,
    required this.onStart,
    required this.onComplete,
    this.busy = false,
  });

  final Agenda agenda;
  final String languageCode;
  final bool privacy;
  final VoidCallback onOpen;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String title = localizedSeedText(l10n, agenda.title);
    final String subtitle = agendaSubtitle(
      l10n: l10n,
      agenda: agenda,
      languageCode: languageCode,
      privacy: privacy,
    );
    final Color stageColor = agendaStageColor(l10n, colors, agenda.stage);
    final String stageLabel = agendaStageLabel(l10n, agenda.stage);
    final String time = formatTime(agenda.startsAt, languageCode);

    final Widget trailing;
    if (agenda.stage == stagePlanned) {
      trailing = OrreryPressable(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        onTap: busy ? null : onStart,
        enabled: !busy,
        semanticLabel: l10n.agendaStart,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            OrrerySymbols.radio_button_unchecked_rounded,
            size: 25,
            color: colors.muted,
          ),
        ),
      );
    } else if (agenda.stage == stageRunning) {
      trailing = OrreryPressable(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        onTap: busy ? null : onComplete,
        enabled: !busy,
        semanticLabel: l10n.agendaComplete,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            OrrerySymbols.radio_button_checked_rounded,
            size: 25,
            color: colors.warn,
          ),
        ),
      );
    } else if (agenda.stage == stageDone) {
      trailing = SizedBox(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        width: 48,
        height: 48,
        child: Icon(
          OrrerySymbols.check_circle_rounded,
          size: 25,
          color: colors.good,
        ),
      );
    } else {
      trailing = SizedBox(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        width: 48,
        height: 48,
        child: Icon(
          OrrerySymbols.cancel_rounded,
          size: 25,
          color: colors.muted,
        ),
      );
    }

    return Padding(
      key: ValueKey<String>('agenda-compact-${agenda.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: OrreryPressable(
              onTap: onOpen,
              semanticLabel: '$time, $title, $stageLabel',
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 46,
                      child: Text(
                        time,
                        style: OrreryTypography.label(
                          colors.muted,
                        ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: OrreryMotion.of(context, OrreryMotion.fast),
                      curve: OrreryMotion.enterCurve,
                      width: 4,
                      height: 42,
                      decoration: BoxDecoration(
                        color: stageColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OrreryTypography.cardTitle(colors.ink),
                          ),
                          if (subtitle.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OrreryTypography.bodySmall(colors.muted)
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          AnimatedSwitcher(
            duration: OrreryMotion.of(context, OrreryMotion.fast),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<String>(agenda.stage),
              child: trailing,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full agenda card on the Agenda screen with start/pause/complete controls.
class AgendaCard extends StatelessWidget {
  const AgendaCard({
    super.key,
    required this.agenda,
    required this.languageCode,
    required this.privacy,
    required this.onStart,
    required this.onPause,
    required this.onComplete,
    this.busy = false,
    this.highlighted = false,
  });

  final Agenda agenda;
  final String languageCode;
  final bool privacy;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onComplete;
  final bool busy;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String title = localizedSeedText(l10n, agenda.title);
    final String subtitle = agendaSubtitle(
      l10n: l10n,
      agenda: agenda,
      languageCode: languageCode,
      privacy: privacy,
    );
    final Color stageColor = agendaStageColor(l10n, colors, agenda.stage);
    final String stageLabel = agendaStageLabel(l10n, agenda.stage);
    final String time = formatTime(agenda.startsAt, languageCode);

    final Widget marker = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: 46,
          child: Text(
            time,
            style: OrreryTypography.label(colors.muted)
                .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 10),
        AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          curve: OrreryMotion.enterCurve,
          width: 4,
          height: 42,
          decoration: BoxDecoration(
            color: stageColor,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.cardTitle(colors.ink),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.bodySmall(colors.muted)
                    .copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );

    if (agenda.stage == stagePlanned && !highlighted) {
      return Padding(
        key: ValueKey<String>('agenda-compact-${agenda.id}'),
        padding: const EdgeInsets.only(bottom: 18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: marker),
              const SizedBox(width: 4),
              OrreryPressable(
                key: ValueKey<String>('agenda-start-${agenda.id}'),
                onTap: busy ? null : onStart,
                enabled: !busy,
                semanticLabel: l10n.agendaStart,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    OrrerySymbols.radio_button_unchecked_rounded,
                    size: 27,
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (agenda.stage == stagePlanned) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          key: ValueKey<String>('agenda-compact-${agenda.id}'),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
          decoration: BoxDecoration(
            color: colors.tint,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: marker),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      OrrerySymbols.radio_button_unchecked_rounded,
                      size: 25,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OrreryPressable(
                key: ValueKey<String>('agenda-start-${agenda.id}'),
                onTap: busy ? null : onStart,
                enabled: !busy,
                semanticLabel: l10n.agendaStart,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.brand,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        OrrerySymbols.play_arrow_rounded,
                        size: 20,
                        color: colors.onBrand,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.agendaStart,
                          style: OrreryTypography.label(
                            colors.onBrand,
                          ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (agenda.stage == stageRunning) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          key: ValueKey<String>('agenda-compact-${agenda.id}'),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
          decoration: BoxDecoration(
            color: colors.goodSoft,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: marker),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      stageLabel,
                      style: OrreryTypography.labelSmall(colors.good),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OrreryPressable(
                      key: ValueKey<String>('agenda-pause-${agenda.id}'),
                      onTap: busy ? null : onPause,
                      enabled: !busy,
                      semanticLabel: l10n.agendaPause,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              OrrerySymbols.pause_rounded,
                              size: 19,
                              color: colors.ink,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l10n.agendaPause,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrreryTypography.label(colors.ink),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OrreryPressable(
                      key: ValueKey<String>('agenda-complete-${agenda.id}'),
                      onTap: busy ? null : onComplete,
                      enabled: !busy,
                      semanticLabel: l10n.agendaComplete,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.brand,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              OrrerySymbols.check_rounded,
                              size: 19,
                              color: colors.onBrand,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l10n.agendaComplete,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrreryTypography.label(colors.onBrand),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final bool done = agenda.stage == stageDone;
    return Padding(
      key: ValueKey<String>('agenda-compact-${agenda.id}'),
      padding: const EdgeInsets.only(bottom: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: marker),
            const SizedBox(width: 4),
            SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                done
                    ? OrrerySymbols.check_circle_rounded
                    : OrrerySymbols.cancel_rounded,
                size: 27,
                color: done ? colors.good : colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
