import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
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

String agendaSubtitle({
  required AppLocalizations l10n,
  required Agenda agenda,
  required String languageCode,
  required bool privacy,
}) {
  if (agenda.estimateMinor <= 0) return '';
  final String amount = privacy
      ? l10n.amountMasked
      : Money.format(agenda.estimateMinor, languageCode);
  if (agenda.stage == stageRunning) {
    return l10n.agendaReserved(amount);
  }
  return l10n.agendaEstimateShort(amount);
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

    Widget? trailing;
    if (agenda.stage == stagePlanned) {
      trailing = OrreryIconButton(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        icon: Icons.play_arrow_rounded,
        label: l10n.agendaStart,
        background: colors.tint,
        foreground: colors.brand,
        onTap: busy ? null : onStart,
        enabled: !busy,
      );
    } else if (agenda.stage == stageRunning) {
      trailing = OrreryIconButton(
        key: ValueKey<String>('agenda-action-${agenda.id}'),
        icon: Icons.check_rounded,
        label: l10n.agendaComplete,
        background: colors.goodSoft,
        foreground: colors.good,
        onTap: busy ? null : onComplete,
        enabled: !busy,
      );
    } else if (agenda.stage == stageDone) {
      trailing = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: colors.goodSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, color: colors.good, size: 22),
      );
    } else {
      trailing = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: colors.soft, shape: BoxShape.circle),
        child: Icon(Icons.close_rounded, color: colors.muted, size: 22),
      );
    }

    final Widget timeColumn = SizedBox(
      width: 48,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(time, style: OrreryTypography.amountSmall(colors.ink)),
          const SizedBox(height: 4),
          Container(
            width: 4,
            height: 26,
            decoration: BoxDecoration(
              color: stageColor,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OrreryCard(
        key: ValueKey<String>('agenda-compact-${agenda.id}'),
        onTap: onOpen,
        semanticLabel: '$time, $title, $stageLabel',
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: OrreryRadius.smallCard,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            timeColumn,
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: OrreryTypography.cardTitle(colors.ink)),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: OrreryTypography.labelSmall(colors.muted),
                        ),
                      if (agenda.stage == stageRunning)
                        OrreryBadge(
                          label: stageLabel,
                          background: colors.warnSoft,
                          foreground: colors.warn,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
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
  });

  final Agenda agenda;
  final String languageCode;
  final bool privacy;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onComplete;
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
    final bool actionRow =
        agenda.stage == stagePlanned || agenda.stage == stageRunning;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OrreryCard(
        padding: const EdgeInsets.all(14),
        borderRadius: OrreryRadius.smallCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        time,
                        style: OrreryTypography.amountSmall(colors.ink),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 4,
                        height: 26,
                        decoration: BoxDecoration(
                          color: stageColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: OrreryTypography.cardTitle(colors.ink),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          OrreryBadge(
                            label: stageLabel,
                            background: agendaStageBackground(
                              l10n,
                              colors,
                              agenda.stage,
                            ),
                            foreground: stageColor,
                          ),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: OrreryTypography.labelSmall(colors.muted),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (agenda.stage == stagePlanned) ...<Widget>[
                  const SizedBox(width: 8),
                  OrreryPill(
                    key: ValueKey<String>('agenda-start-${agenda.id}'),
                    label: l10n.agendaStart,
                    icon: Icons.play_arrow_rounded,
                    background: colors.brand,
                    foreground: colors.onBrand,
                    onTap: busy ? null : onStart,
                  ),
                ],
              ],
            ),
            if (actionRow && agenda.stage == stageRunning) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OrreryPill(
                    key: ValueKey<String>('agenda-pause-${agenda.id}'),
                    label: l10n.agendaPause,
                    icon: Icons.pause_rounded,
                    background: colors.soft,
                    foreground: colors.ink,
                    onTap: busy ? null : onPause,
                  ),
                  OrreryPill(
                    key: ValueKey<String>('agenda-complete-${agenda.id}'),
                    label: l10n.agendaComplete,
                    icon: Icons.check_rounded,
                    background: colors.brand,
                    foreground: colors.onBrand,
                    onTap: busy ? null : onComplete,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
