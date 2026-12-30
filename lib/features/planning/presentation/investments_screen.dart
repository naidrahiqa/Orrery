import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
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
import '../domain/planning_math.dart';
import 'planning_frame.dart';
import 'planning_labels.dart';
import 'planning_widgets.dart';

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  Future<void> _addInvestment(BuildContext context, WidgetRef ref) async {
    final bool added =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _InvestmentDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
          ),
        ) ??
        false;
    if (added && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.planSavedToast);
    }
  }

  Future<void> _updateValue(
    BuildContext context,
    WidgetRef ref,
    Investment item,
  ) async {
    final bool updated =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _InvestmentValueDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
            item: item,
          ),
        ) ??
        false;
    if (updated && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.investmentsValueUpdated);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Investment item,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, item.name);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteInvestment(item.id);
      if (context.mounted) showOrrerySnackBar(context, l10n.planDeletedToast);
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

    return PlanningScreenFrame(
      title: l10n.investmentsTitle,
      backKey: const Key('investments-back'),
      addKey: const Key('investments-add'),
      addLabel: l10n.actionAdd,
      onAdd: () => unawaited(_addInvestment(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<Investment> items = snapshot.investments;
        final int totalCost = totalInvestedMinor(items);
        final int totalValue = totalPortfolioValueMinor(items);
        final int gain = investmentGainMinor(totalCost, totalValue);
        final double returnRatio = investmentReturnRatio(
          costMinor: totalCost,
          valueMinor: totalValue,
        );
        final String percentText =
            '${returnRatio >= 0 ? '+' : ''}${(returnRatio * 100).toStringAsFixed(1)}%';
        final Map<String, int> byType = investmentValuesByType(items);
        final List<MapEntry<String, int>> allocation = byType.entries.toList()
          ..sort(
            (MapEntry<String, int> a, MapEntry<String, int> b) =>
                b.value.compareTo(a.value),
          );

        final Color gainColor = gain > 0
            ? colors.good
            : gain < 0
            ? colors.bad
            : colors.muted;
        final List<Color> palette = <Color>[
          colors.brand,
          colors.good,
          colors.warn,
          colors.sky,
          colors.bad,
          colors.tint,
        ];

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 6, 20, safeBottom + 28),
          children: <Widget>[
            Column(
              key: const Key('investments-summary'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.investmentsPortfolioValue,
                  style: OrreryTypography.body(colors.muted)
                      .copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    privacy
                        ? l10n.amountMasked
                        : Money.format(totalValue, languageCode),
                    style: OrreryTypography.balanceLarge(colors.ink),
                  ),
                ),
                const SizedBox(height: 6),
                if (privacy)
                  Text(
                    l10n.amountHidden,
                    style: OrreryTypography.label(colors.muted),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l10n.investmentsReturnValue(
                          Money.format(gain, languageCode, showPlus: true),
                          percentText,
                        ),
                        style: OrreryTypography.label(
                          gainColor,
                        ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.investmentsInvested}: ${privacy ? l10n.amountMasked : Money.format(totalCost, languageCode)}',
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
              ],
            ),
            if (allocation.isNotEmpty) ...<Widget>[
              const SizedBox(height: 22),
              Semantics(
                header: true,
                child: Text(
                  l10n.investmentsAllocation,
                  style: OrreryTypography.sectionTitle(colors.ink)
                      .copyWith(fontSize: 24),
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double factor =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final bool stacked =
                      factor >= 1.6 || constraints.maxWidth < 300;
                  final Widget donut = _AllocationDonut(
                    entries: allocation,
                    totalMinor: totalValue,
                    palette: palette,
                    privacy: privacy,
                    size: 124,
                  );
                  final Widget legend = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int i = 0; i < allocation.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i == allocation.length - 1 ? 0 : 12,
                          ),
                          child: _AllocationRow(
                            type: allocation[i].key,
                            amountMinor: allocation[i].value,
                            totalMinor: totalValue,
                            languageCode: languageCode,
                            privacy: privacy,
                            l10n: l10n,
                            color: palette[i % palette.length],
                          ),
                        ),
                    ],
                  );
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(child: donut),
                        const SizedBox(height: 16),
                        legend,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      donut,
                      const SizedBox(width: 20),
                      Expanded(child: legend),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 22),
            if (items.isEmpty)
              OrreryEmptyState(
                icon: OrrerySymbols.pie_chart_rounded,
                title: l10n.investmentsEmptyTitle,
                body: l10n.investmentsEmptyBody,
                actionLabel: l10n.investmentsAddTitle,
                onAction: () => unawaited(_addInvestment(context, ref)),
              )
            else ...<Widget>[
              for (final Investment item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _InvestmentCard(
                    item: item,
                    languageCode: languageCode,
                    privacy: privacy,
                    l10n: l10n,
                    onUpdate: () => unawaited(_updateValue(context, ref, item)),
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

class _AllocationDonut extends StatelessWidget {
  const _AllocationDonut({
    required this.entries,
    required this.totalMinor,
    required this.palette,
    required this.privacy,
    required this.size,
  });

  final List<MapEntry<String, int>> entries;
  final int totalMinor;
  final List<Color> palette;
  final bool privacy;
  final double size;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final List<double> values = <double>[];
    for (int i = 0; i < entries.length; i++) {
      if (privacy) {
        values.add(1 / entries.length);
      } else {
        values.add(totalMinor <= 0 ? 0 : entries[i].value / totalMinor);
      }
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(
          values: values,
          colors: <Color>[
            for (int i = 0; i < entries.length; i++)
              palette[i % palette.length],
          ],
          track: colors.soft,
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.colors,
    required this.track,
  });

  final List<double> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 22;
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - stroke) / 2;
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawCircle(center, radius, base);
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final double sweep = math.pi * 2 * values[i];
      if (sweep <= 0) continue;
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.type,
    required this.amountMinor,
    required this.totalMinor,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.color,
  });

  final String type;
  final int amountMinor;
  final int totalMinor;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 4,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                investmentTypeLabel(l10n, type),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.bodySmall(colors.muted),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  privacy
                      ? l10n.amountMasked
                      : Money.format(amountMinor, languageCode),
                  style: OrreryTypography.amountSmall(colors.ink)
                      .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InvestmentCard extends StatelessWidget {
  const _InvestmentCard({
    required this.item,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onUpdate,
    required this.onDelete,
  });

  final Investment item;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback onUpdate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final int gain = investmentGainMinor(item.costMinor, item.valueMinor);
    final double ratio = investmentReturnRatio(
      costMinor: item.costMinor,
      valueMinor: item.valueMinor,
    );
    final String percentText =
        '${ratio >= 0 ? '+' : ''}${(ratio * 100).toStringAsFixed(1)}%';
    final String name = localizedSeedText(l10n, item.name);
    final String note = localizedSeedText(l10n, item.note);
    final bool stacked = planStackedLayout(context);
    final String valueText = privacy
        ? l10n.amountMasked
        : Money.format(item.valueMinor, languageCode);
    final String gainText = privacy
        ? l10n.amountHidden
        : '${Money.format(gain, languageCode, showPlus: true)} · $percentText';
    final Color gainColor = gain > 0
        ? colors.good
        : gain < 0
        ? colors.bad
        : colors.muted;

    return OrreryCard(
      key: ValueKey<String>('investment-card-${item.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PlanIconBadge(
                icon: investmentTypeIcon(item.type),
                background: colors.tint,
                foreground: colors.brand,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 3),
                    Text(
                      investmentTypeLabel(l10n, item.type),
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
                    if (note.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(note, style: OrreryTypography.caption(colors.muted)),
                    ],
                    if (stacked) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        valueText,
                        style: OrreryTypography.amountSmall(colors.ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        gainText,
                        style: OrreryTypography.labelSmall(gainColor),
                      ),
                    ],
                  ],
                ),
              ),
              if (!stacked) ...<Widget>[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.42,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          valueText,
                          style: OrreryTypography.amountSmall(colors.ink),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          gainText,
                          style: OrreryTypography.labelSmall(gainColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OrreryPill(
                    key: ValueKey<String>('investment-update-${item.id}'),
                    label: l10n.investmentsUpdateValue,
                    icon: OrrerySymbols.edit_rounded,
                    background: colors.tint,
                    foreground: colors.brand,
                    onTap: onUpdate,
                  ),
                ),
              ),
              OrreryIconButton(
                key: ValueKey<String>('investment-delete-${item.id}'),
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

enum _InvestmentFormError { none, name, cost, value }

class _InvestmentDialog extends StatefulWidget {
  const _InvestmentDialog({required this.repository});

  final LedgerRepository repository;

  @override
  State<_InvestmentDialog> createState() => _InvestmentDialogState();
}

class _InvestmentDialogState extends State<_InvestmentDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _cost = TextEditingController();
  final TextEditingController _value = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String _type = investmentTypeStock;
  _InvestmentFormError _nameError = _InvestmentFormError.none;
  _InvestmentFormError _costError = _InvestmentFormError.none;
  _InvestmentFormError _valueError = _InvestmentFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _cost.dispose();
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  int? _parsePositive(TextEditingController controller) {
    final String raw = controller.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final int? cost = _parsePositive(_cost);
    final String rawValue = _value.text.trim();
    int? value;
    _InvestmentFormError valueError = _InvestmentFormError.none;
    if (rawValue.isEmpty) {
      value = cost;
    } else {
      value = Money.wholeDigitsToMinor(rawValue);
      if (value == null) valueError = _InvestmentFormError.value;
    }
    _InvestmentFormError nameError = _InvestmentFormError.none;
    _InvestmentFormError costError = _InvestmentFormError.none;
    if (name.isEmpty) nameError = _InvestmentFormError.name;
    if (cost == null) costError = _InvestmentFormError.cost;
    if (nameError != _InvestmentFormError.none ||
        costError != _InvestmentFormError.none ||
        valueError != _InvestmentFormError.none) {
      setState(() {
        _nameError = nameError;
        _costError = costError;
        _valueError = valueError;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      await widget.repository.addInvestment(
        name: name,
        type: _type,
        costMinor: cost!,
        valueMinor: value!,
        note: _note.text,
      );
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
    return OrreryDialog(
      title: l10n.investmentsAddTitle,
      icon: OrrerySymbols.pie_chart_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('investment-save'),
          label: l10n.actionSave,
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
            fieldKey: const Key('investment-name-field'),
            label: l10n.investmentsNameLabel,
            hint: l10n.investmentsNameHint,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _InvestmentFormError.name
                ? l10n.planInvalidName
                : null,
            onChanged: (_) {
              if (_nameError != _InvestmentFormError.none) {
                setState(() => _nameError = _InvestmentFormError.none);
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.investmentsTypeLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String type in investmentTypes)
                OrreryChoiceChip(
                  key: ValueKey<String>('investment-type-$type'),
                  label: investmentTypeLabel(l10n, type),
                  selected: _type == type,
                  onTap: () => setState(() => _type = type),
                ),
            ],
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _cost,
            fieldKey: const Key('investment-cost-field'),
            label: l10n.investmentsCostLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _costError == _InvestmentFormError.cost
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) {
              if (_costError != _InvestmentFormError.none) {
                setState(() => _costError = _InvestmentFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _value,
            fieldKey: const Key('investment-value-field'),
            label: l10n.investmentsValueLabel,
            hint: l10n.planOptionalHint,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _valueError == _InvestmentFormError.value
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) {
              if (_valueError != _InvestmentFormError.none) {
                setState(() => _valueError = _InvestmentFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _note,
            fieldKey: const Key('investment-note-field'),
            label: l10n.investmentsNoteLabel,
            hint: l10n.planOptionalHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_save()),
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

enum _ValueError { none, invalid, generic }

class _InvestmentValueDialog extends StatefulWidget {
  const _InvestmentValueDialog({required this.repository, required this.item});

  final LedgerRepository repository;
  final Investment item;

  @override
  State<_InvestmentValueDialog> createState() => _InvestmentValueDialogState();
}

class _InvestmentValueDialogState extends State<_InvestmentValueDialog> {
  late final TextEditingController _value;
  _ValueError _error = _ValueError.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _value = TextEditingController(
      text: Money.minorToEditableWhole(widget.item.valueMinor),
    );
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  int? get _parsedMinor {
    final String raw = _value.text.trim();
    if (raw.isEmpty) return null;
    return Money.wholeDigitsToMinor(raw);
  }

  Future<void> _save() async {
    if (_busy) return;
    final int? minor = _parsedMinor;
    if (minor == null) {
      setState(() => _error = _ValueError.invalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = _ValueError.none;
    });
    try {
      await widget.repository.updateInvestmentValue(widget.item.id, minor);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _ValueError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    return OrreryDialog(
      title: l10n.investmentsUpdateTitle(
        localizedSeedText(l10n, widget.item.name),
      ),
      icon: OrrerySymbols.edit_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('investment-value-save'),
          label: l10n.actionSave,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrreryTextField(
            controller: _value,
            fieldKey: const Key('investment-value-edit-field'),
            label: l10n.investmentsValueLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            autofocus: true,
            errorText: _error == _ValueError.invalid
                ? l10n.planInvalidAmount
                : _error == _ValueError.generic
                ? l10n.errorGeneric
                : null,
            onChanged: (_) => setState(() => _error = _ValueError.none),
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 10),
          PlanPreviewAmount(
            minorUnits: _parsedMinor ?? 0,
            languageCode: languageCode,
          ),
        ],
      ),
    );
  }
}
