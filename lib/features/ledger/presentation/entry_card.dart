import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../data/orrery_database.dart';
import '../domain/ledger_math.dart';
import 'ledger_labels.dart';

/// Transaction row used on Home and Finance. Respects privacy mode, shows
/// voided entries distinctly, and lays out vertically when text is large so
/// amounts are never clipped or truncated.
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    required this.walletName,
    required this.languageCode,
    required this.privacy,
    required this.onTap,
    this.showDate = true,
  });

  final Entry entry;
  final String walletName;
  final String languageCode;
  final bool privacy;
  final VoidCallback onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final bool income = entry.kind == kindIncome;
    final bool transferIn = entry.kind == kindTransferIn;
    final bool transfer = isTransferKind(entry.kind);
    final bool positive = income || transferIn;
    final bool voided = entry.voidedAt != null;
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;
    final String title = localizedSeedText(l10n, entry.title);
    final String category = localizedCategory(l10n, entry.category);
    final String time = showDate
        ? formatEntryTimestamp(entry.occurredAt, languageCode)
        : formatTime(entry.occurredAt, languageCode);
    final String subtitle = '$category • $walletName • $time';
    final String amountText = privacy
        ? l10n.amountMasked
        : positive
        ? Money.format(entry.amountMinor, languageCode, showPlus: true)
        : Money.format(-entry.amountMinor, languageCode);
    final Color amountColor = voided
        ? colors.muted
        : income
        ? colors.good
        : transferIn
        ? colors.brand
        : colors.ink;

    final Widget leading = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: income
            ? colors.goodSoft
            : transfer
            ? colors.tint
            : colors.soft,
        shape: BoxShape.circle,
      ),
      child: Icon(
        categoryIcon(entry.category),
        size: 21,
        color: income
            ? colors.good
            : transfer
            ? colors.brand
            : colors.ink,
      ),
    );

    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              title,
              style: OrreryTypography.cardTitle(
                voided ? colors.muted : colors.ink,
              ),
            ),
            if (voided)
              OrreryBadge(
                label: l10n.entryVoidedBadge,
                background: colors.soft,
                foreground: colors.muted,
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: OrreryTypography.labelSmall(colors.muted)),
      ],
    );

    final Widget amount = Text(
      amountText,
      textAlign: TextAlign.end,
      style: OrreryTypography.amountSmall(amountColor)
          .copyWith(decoration: voided ? TextDecoration.lineThrough : null),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OrreryCard(
        onTap: onTap,
        semanticLabel: '$title, $subtitle, $amountText',
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: OrreryRadius.smallCard,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool stacked = factor >= 1.6 || constraints.maxWidth < 250;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      leading,
                      const SizedBox(width: 12),
                      Expanded(child: details),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: amount),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                leading,
                const SizedBox(width: 12),
                Expanded(child: details),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.36,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: amount,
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
