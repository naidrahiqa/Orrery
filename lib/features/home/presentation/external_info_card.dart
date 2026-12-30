import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/icons/orrery_symbols.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../integrations/application/external_info_controller.dart';
import '../../integrations/domain/external_info.dart';

/// Home widget for free public data: IDR exchange rates and upcoming
/// Indonesian public holidays. It only hits the network when the user taps
/// load/refresh; cached results are loaded synchronously from preferences.
class ExternalInfoCard extends ConsumerWidget {
  const ExternalInfoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final ExternalInfoState info = ref.watch(externalInfoProvider);
    final DateTime now = ref.watch(clockProvider)();
    final bool showErrorOnly = info.error && !info.hasData;
    final ExchangeRates? rates = info.rates;
    final PublicHoliday? nextHoliday = info.nextHoliday(now);

    void refresh() {
      unawaited(ref.read(externalInfoProvider.notifier).refresh());
    }

    return OrreryCard(
      key: const Key('home-info-card'),
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.sky,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  OrrerySymbols.info_rounded,
                  size: 18,
                  color: colors.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.infoTitle,
                  style: OrreryTypography.sectionTitle(colors.ink)
                      .copyWith(fontSize: 18),
                ),
              ),
              OrreryIconButton(
                key: const Key('info-refresh'),
                icon: OrrerySymbols.replay_rounded,
                label: l10n.infoRefresh,
                background: colors.soft,
                size: 36,
                iconSize: 18,
                onTap: info.loading ? null : refresh,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (info.loading) ...<Widget>[
            Row(
              children: <Widget>[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.infoLoading,
                    style: OrreryTypography.bodySmall(colors.muted),
                  ),
                ),
              ],
            ),
          ] else if (showErrorOnly) ...<Widget>[
            Text(
              l10n.infoError,
              style: OrreryTypography.bodySmall(colors.muted),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OrreryPill(
                key: const Key('info-load'),
                label: l10n.infoLoad,
                icon: OrrerySymbols.replay_rounded,
                background: colors.tint,
                foreground: colors.brand,
                onTap: refresh,
              ),
            ),
          ] else if (!info.hasData) ...<Widget>[
            Text(
              l10n.infoEmpty,
              style: OrreryTypography.bodySmall(colors.muted),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OrreryPill(
                key: const Key('info-load'),
                label: l10n.infoLoad,
                icon: OrrerySymbols.replay_rounded,
                background: colors.tint,
                foreground: colors.brand,
                onTap: refresh,
              ),
            ),
          ] else ...<Widget>[
            if (rates != null) ...<Widget>[
              Text(
                l10n.infoRatesTitle,
                style: OrreryTypography.labelSmall(colors.muted),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String code in externalRateCurrencies)
                    if (rates.rates[code] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.soft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          l10n.infoRate(
                            code,
                            Money.format(
                              (rates.rates[code]! * Money.minorPerMajor)
                                  .round(),
                              languageCode,
                            ),
                          ),
                          style: OrreryTypography.bodySmall(colors.ink),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.infoUpdated(
                  formatEntryTimestamp(rates.fetchedAt, languageCode),
                ),
                style: OrreryTypography.caption(colors.muted),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.infoNextHoliday,
              style: OrreryTypography.labelSmall(colors.muted),
            ),
            const SizedBox(height: 4),
            if (nextHoliday != null)
              Text(
                l10n.infoHolidayOn(
                  formatHolidayDate(nextHoliday.date, languageCode),
                  nextHoliday.displayName(languageCode),
                ),
                style: OrreryTypography.bodyStrong(colors.ink),
              )
            else
              Text(
                l10n.infoNoHoliday,
                style: OrreryTypography.bodySmall(colors.muted),
              ),
            if (info.error) ...<Widget>[
              const SizedBox(height: 8),
              Text(l10n.infoError, style: OrreryTypography.caption(colors.bad)),
            ],
          ],
        ],
      ),
    );
  }
}
