import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../../planning/presentation/planning_frame.dart';
import '../../planning/presentation/planning_widgets.dart';
import '../domain/budget_math.dart';
import 'budget_labels.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  Future<void> _openItemDialog(
    BuildContext context,
    WidgetRef ref, {
    WishlistItem? item,
  }) async {
    final bool? saved = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => _WishlistItemDialog(
        repository: ref.read(activeLedgerRepositoryProvider),
        item: item,
      ),
    );
    if (saved == true && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.wishlistSavedToast);
    }
  }

  Future<void> _simulate(
    BuildContext context,
    WidgetRef ref,
    WishlistItem item,
    LedgerSnapshot snapshot,
    int availableBeforeMinor,
    DateTime now,
    bool privacy,
  ) async {
    final bool? purchased = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => _WishlistSimulationDialog(
        repository: ref.read(activeLedgerRepositoryProvider),
        item: item,
        wallets: snapshot.wallets.where((Wallet w) => !w.archived).toList(),
        availableBeforeMinor: availableBeforeMinor,
        now: now,
        privacy: privacy,
      ),
    );
    if (purchased == true && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.wishlistPurchasedToast);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    WishlistItem item,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, item.name);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .deleteWishlistItem(item.id);
      if (context.mounted) {
        showOrrerySnackBar(context, l10n.wishlistDeletedToast);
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
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final DateTime now = ref.watch(clockProvider)();
    final String month = monthKey(now);

    return PlanningScreenFrame(
      title: l10n.wishlistTitle,
      backKey: const Key('wishlist-back'),
      addKey: const Key('wishlist-add'),
      addLabel: l10n.actionAdd,
      fallbackLocation: '/budget',
      onAdd: () => unawaited(_openItemDialog(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<WishlistItem> items = snapshot.wishlistItems
            .where((WishlistItem item) => !item.archived)
            .toList();
        final MonthlyBudget? budget = monthlyBudgetOf(
          snapshot.monthlyBudgets,
          month,
        );
        final int availableBefore = budget == null
            ? 0
            : budgetAvailableMinor(
                totalLimitMinor: budget.totalLimitMinor,
                spentMinor: budgetTotalSpentMinor(snapshot.entries, month),
              );

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            OrreryCard(
              key: const Key('wishlist-summary'),
              color: colors.tint,
              border: Border.all(color: colors.brand.withValues(alpha: 0.25)),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  PlanIconBadge(
                    icon: OrrerySymbols.savings_rounded,
                    background: colors.surface,
                    foreground: colors.brand,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.wishlistAvailableNow,
                          style: OrreryTypography.labelSmall(colors.muted),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          privacy
                              ? l10n.amountMasked
                              : Money.format(availableBefore, languageCode),
                          style: OrreryTypography.amountMedium(colors.ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              OrreryEmptyState(
                key: const Key('wishlist-empty'),
                icon: OrrerySymbols.favorite_rounded,
                title: l10n.wishlistEmptyTitle,
                body: l10n.wishlistEmptyBody,
                actionLabel: l10n.wishlistAddTitle,
                onAction: () => unawaited(_openItemDialog(context, ref)),
              )
            else ...<Widget>[
              Semantics(
                header: true,
                child: Text(
                  l10n.wishlistToBuy,
                  style: OrreryTypography.sectionTitle(colors.ink),
                ),
              ),
              const SizedBox(height: 10),
              for (final WishlistItem item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _WishlistCard(
                    item: item,
                    languageCode: languageCode,
                    privacy: privacy,
                    l10n: l10n,
                    onSimulate: () => unawaited(
                      _simulate(
                        context,
                        ref,
                        item,
                        snapshot,
                        availableBefore,
                        now,
                        privacy,
                      ),
                    ),
                    onEdit: () =>
                        unawaited(_openItemDialog(context, ref, item: item)),
                    onDelete: () => unawaited(_delete(context, ref, item)),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({
    required this.item,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onSimulate,
    required this.onEdit,
    required this.onDelete,
  });

  final WishlistItem item;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback onSimulate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final String name = localizedSeedText(l10n, item.name);
    return OrreryCard(
      key: ValueKey<String>('wishlist-card-${item.id}'),
      padding: const EdgeInsets.all(16),
      onTap: onSimulate,
      semanticLabel: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              PlanIconBadge(
                icon: wishlistIcon(item.iconKey),
                background: colors.tint,
                foreground: colors.brand,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 2),
                    Text(
                      privacy
                          ? l10n.amountMasked
                          : Money.format(item.priceMinor, languageCode),
                      style: OrreryTypography.amountSmall(colors.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.wishlistSimulateHint,
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OrreryPill(
                    key: ValueKey<String>('wishlist-simulate-${item.id}'),
                    label: l10n.wishlistSimulationTitle,
                    icon: OrrerySymbols.calculate_rounded,
                    background: colors.tint,
                    foreground: colors.brand,
                    onTap: onSimulate,
                  ),
                ),
              ),
              OrreryIconButton(
                key: ValueKey<String>('wishlist-edit-${item.id}'),
                icon: OrrerySymbols.edit_rounded,
                label: l10n.wishlistEditTitle,
                size: 42,
                iconSize: 20,
                background: colors.soft,
                foreground: colors.muted,
                onTap: onEdit,
              ),
              const SizedBox(width: 8),
              OrreryIconButton(
                key: ValueKey<String>('wishlist-delete-${item.id}'),
                icon: OrrerySymbols.delete_outline_rounded,
                label: l10n.actionDelete,
                size: 42,
                iconSize: 20,
                background: colors.soft,
                foreground: colors.muted,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _ItemFormError { none, name, price }

class _WishlistItemDialog extends StatefulWidget {
  const _WishlistItemDialog({required this.repository, this.item});

  final LedgerRepository repository;
  final WishlistItem? item;

  @override
  State<_WishlistItemDialog> createState() => _WishlistItemDialogState();
}

class _WishlistItemDialogState extends State<_WishlistItemDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  bool _seeded = false;
  _ItemFormError _nameError = _ItemFormError.none;
  _ItemFormError _priceError = _ItemFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final WishlistItem? item = widget.item;
    if (item == null) return;
    _name.text = localizedSeedText(AppLocalizations.of(context), item.name);
    _price.text = Money.minorToEditableWhole(item.priceMinor);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  int? get _parsedPrice {
    final String raw = _price.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final int? price = _parsedPrice;
    final _ItemFormError nameError = name.isEmpty
        ? _ItemFormError.name
        : _ItemFormError.none;
    final _ItemFormError priceError = price == null
        ? _ItemFormError.price
        : _ItemFormError.none;
    if (nameError != _ItemFormError.none || priceError != _ItemFormError.none) {
      setState(() {
        _nameError = nameError;
        _priceError = priceError;
        _formError = false;
      });
      return;
    }
    final WishlistItem? existing = widget.item;
    final String storedName =
        existing != null &&
            existing.name.startsWith('@seed:') &&
            name ==
                localizedSeedText(AppLocalizations.of(context), existing.name)
        ? existing.name
        : name;
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      if (existing == null) {
        await widget.repository.addWishlistItem(
          name: storedName,
          priceMinor: price!,
        );
      } else {
        await widget.repository.updateWishlistItem(
          itemId: existing.id,
          name: storedName,
          priceMinor: price!,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final bool editing = widget.item != null;
    return OrreryDialog(
      title: editing ? l10n.wishlistEditTitle : l10n.wishlistAddTitle,
      icon: OrrerySymbols.shopping_bag_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('wishlist-save'),
          label: l10n.wishlistSave,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrreryTextField(
            controller: _name,
            fieldKey: const Key('wishlist-name-field'),
            label: l10n.wishlistNameLabel,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _ItemFormError.name
                ? l10n.wishlistNameRequired
                : null,
            onChanged: (_) {
              if (_nameError != _ItemFormError.none) {
                setState(() => _nameError = _ItemFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _price,
            fieldKey: const Key('wishlist-price-field'),
            label: l10n.wishlistPriceLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.done,
            errorText: _priceError == _ItemFormError.price
                ? l10n.wishlistPriceInvalid
                : null,
            onChanged: (_) {
              if (_priceError != _ItemFormError.none) {
                setState(() => _priceError = _ItemFormError.none);
              }
            },
          ),
          if (_formError) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.errorGeneric,
              style: OrreryTypography.labelSmall(colors.bad),
            ),
          ],
        ],
      ),
    );
  }
}

class _WishlistSimulationDialog extends StatefulWidget {
  const _WishlistSimulationDialog({
    required this.repository,
    required this.item,
    required this.wallets,
    required this.availableBeforeMinor,
    required this.now,
    required this.privacy,
  });

  final LedgerRepository repository;
  final WishlistItem item;
  final List<Wallet> wallets;
  final int availableBeforeMinor;
  final DateTime now;
  final bool privacy;

  @override
  State<_WishlistSimulationDialog> createState() =>
      _WishlistSimulationDialogState();
}

class _WishlistSimulationDialogState extends State<_WishlistSimulationDialog> {
  String? _walletId;
  String? _errorText;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.wallets.isNotEmpty) {
      _walletId = widget.wallets.first.id;
    }
  }

  Future<void> _purchase() async {
    if (_busy) return;
    final String? walletId = _walletId;
    if (walletId == null) {
      setState(
        () => _errorText = AppLocalizations.of(context).billsWalletRequired,
      );
      return;
    }
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await widget.repository.purchaseWishlistItem(
        itemId: widget.item.id,
        walletId: walletId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      setState(() {
        _busy = false;
        _errorText = ledgerErrorText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final WishlistProjection projection = wishlistProjection(
      availableBeforeMinor: widget.availableBeforeMinor,
      priceMinor: widget.item.priceMinor,
      today: widget.now,
    );
    final bool negativeAfter = projection.availableAfterMinor < 0;
    final String name = localizedSeedText(l10n, widget.item.name);
    return OrreryDialog(
      title: l10n.wishlistSimulationTitle,
      icon: OrrerySymbols.calculate_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          key: const Key('wishlist-later'),
          label: l10n.wishlistLater,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('wishlist-record-purchase'),
          label: l10n.wishlistRecordPurchase,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _purchase,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              PlanIconBadge(
                icon: wishlistIcon(widget.item.iconKey),
                background: colors.tint,
                foreground: colors.brand,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 2),
                    Text(
                      widget.privacy
                          ? l10n.amountMasked
                          : Money.format(widget.item.priceMinor, languageCode),
                      style: OrreryTypography.amountSmall(colors.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _SimulationStat(
                  label: l10n.wishlistAvailableNow,
                  value: widget.privacy
                      ? l10n.amountMasked
                      : Money.format(
                          projection.availableBeforeMinor,
                          languageCode,
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SimulationStat(
                  label: l10n.wishlistAfterPurchase,
                  value: widget.privacy
                      ? l10n.amountMasked
                      : Money.format(
                          projection.availableAfterMinor,
                          languageCode,
                        ),
                  valueColor: negativeAfter && !widget.privacy
                      ? colors.bad
                      : colors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: negativeAfter ? colors.peach : colors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              widget.privacy
                  ? l10n.amountHidden
                  : l10n.wishlistPerDayNote(
                      Money.format(projection.perDayAfterMinor, languageCode),
                      projection.daysLeft,
                    ),
              style: OrreryTypography.bodySmall(colors.ink),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.wishlistChooseWallet,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          if (widget.wallets.isEmpty)
            Text(
              l10n.billsWalletRequired,
              style: OrreryTypography.bodySmall(colors.bad),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Wallet wallet in widget.wallets)
                  OrreryChoiceChip(
                    key: ValueKey<String>('wishlist-wallet-${wallet.id}'),
                    label: localizedSeedText(l10n, wallet.name),
                    selected: _walletId == wallet.id,
                    onTap: _busy
                        ? null
                        : () => setState(() => _walletId = wallet.id),
                  ),
              ],
            ),
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_errorText!, style: OrreryTypography.labelSmall(colors.bad)),
          ],
        ],
      ),
    );
  }
}

class _SimulationStat extends StatelessWidget {
  const _SimulationStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: OrreryTypography.caption(colors.muted)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: OrreryTypography.amountSmall(valueColor ?? colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
