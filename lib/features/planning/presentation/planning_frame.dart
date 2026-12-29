import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/domain/ledger_snapshot.dart';

/// Shared frame for feature screens opened from Quick Add or Finance: a back
/// header with an optional primary add action and the live ledger stream.
class PlanningScreenFrame extends ConsumerWidget {
  const PlanningScreenFrame({
    super.key,
    required this.title,
    required this.backKey,
    this.addKey,
    this.addLabel,
    this.onAdd,
    this.fallbackLocation = '/finance',
    required this.builder,
  });

  final String title;
  final Key backKey;
  final Key? addKey;
  final String? addLabel;
  final VoidCallback? onAdd;
  final String fallbackLocation;
  final Widget Function(BuildContext context, LedgerSnapshot snapshot) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;

    final Widget titleRow = Row(
      children: <Widget>[
        OrreryIconButton(
          key: backKey,
          icon: Icons.arrow_back_rounded,
          label: l10n.actionBack,
          background: colors.surface,
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(fallbackLocation);
            }
          },
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.screenTitle(colors.ink),
            ),
          ),
        ),
      ],
    );
    final String? label = addLabel;
    final VoidCallback? action = onAdd;
    final Widget? addButton = label == null || action == null
        ? null
        : OrreryPill(
            key: addKey,
            label: label,
            icon: Icons.add_rounded,
            background: colors.brand,
            foreground: colors.onBrand,
            onTap: action,
          );

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: addButton == null
                      ? titleRow
                      : factor >= 1.45
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            titleRow,
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: addButton,
                            ),
                          ],
                        )
                      : Row(
                          children: <Widget>[
                            Expanded(child: titleRow),
                            const SizedBox(width: 8),
                            addButton,
                          ],
                        ),
                ),
                Expanded(
                  child: ledger.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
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
                    data: (LedgerSnapshot snapshot) =>
                        builder(context, snapshot),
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

/// Shared confirmation dialog for deleting one planning record.
Future<bool> showPlanDeleteConfirm(
  BuildContext context, {
  required String name,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) {
      final AppLocalizations l10n = AppLocalizations.of(dialogContext);
      return OrreryDialog(
        title: l10n.planDeleteConfirmTitle(name),
        icon: Icons.delete_outline_rounded,
        actions: <Widget>[
          OrreryGhostButton(
            label: l10n.actionCancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          OrreryPrimaryButton(
            label: l10n.actionDelete,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
        child: Text(
          l10n.planDeleteConfirmBody,
          style: OrreryTypography.body(dialogContext.colors.muted),
        ),
      );
    },
  );
  return confirmed ?? false;
}
