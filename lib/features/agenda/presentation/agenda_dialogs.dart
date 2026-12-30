import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

/// Opens the payment/completion sheet for a running agenda. Returns true when
/// the agenda was completed.
Future<bool> showAgendaPaymentSheet(
  BuildContext context, {
  required LedgerRepository repository,
  required LedgerSnapshot snapshot,
  required Agenda agenda,
  required DateTime now,
  required bool privacy,
}) async {
  final bool? completed = await showOrrerySheet<bool>(
    context: context,
    builder: (BuildContext sheetContext) => _AgendaPaymentSheet(
      repository: repository,
      snapshot: snapshot,
      agenda: agenda,
      now: now,
      privacy: privacy,
    ),
  );
  if (completed == true && context.mounted) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    showOrrerySnackBar(context, l10n.agendaCompletedToast);
  }
  return completed == true;
}

enum _PayError { none, amountRequired }

class _AgendaPaymentSheet extends StatefulWidget {
  const _AgendaPaymentSheet({
    required this.repository,
    required this.snapshot,
    required this.agenda,
    required this.now,
    required this.privacy,
  });

  final LedgerRepository repository;
  final LedgerSnapshot snapshot;
  final Agenda agenda;
  final DateTime now;
  final bool privacy;

  @override
  State<_AgendaPaymentSheet> createState() => _AgendaPaymentSheetState();
}

class _AgendaPaymentSheetState extends State<_AgendaPaymentSheet> {
  late final TextEditingController _amount;
  late AgendaPaymentMode _mode;
  String _category = expenseCategoryKeys.first;
  String? _existingEntryId;
  _PayError _amountError = _PayError.none;
  Object? _repoError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.agenda.estimateMinor > 0
          ? Money.minorToEditableWhole(widget.agenda.estimateMinor)
          : '',
    );
    final bool walletAvailable =
        widget.snapshot.walletById(widget.agenda.walletId) != null;
    if (!walletAvailable) {
      _mode = AgendaPaymentMode.none;
    } else {
      _mode = AgendaPaymentMode.newPayment;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? _parseAmount() {
    final String raw = _amount.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _complete() async {
    if (_busy) return;
    Object? error;
    switch (_mode) {
      case AgendaPaymentMode.newPayment:
        final int? minor = _parseAmount();
        if (minor == null) {
          setState(() {
            _amountError = _PayError.amountRequired;
            _repoError = null;
          });
          return;
        }
        setState(() {
          _busy = true;
          _amountError = _PayError.none;
          _repoError = null;
        });
        try {
          await widget.repository.completeAgenda(
            agendaId: widget.agenda.id,
            mode: AgendaPaymentMode.newPayment,
            actualAmountMinor: minor,
            category: _category,
          );
        } on Object catch (e) {
          error = e;
        }
      case AgendaPaymentMode.existing:
        final String? entryId = _existingEntryId;
        if (entryId == null) return;
        setState(() {
          _busy = true;
          _repoError = null;
        });
        try {
          await widget.repository.completeAgenda(
            agendaId: widget.agenda.id,
            mode: AgendaPaymentMode.existing,
            existingEntryId: entryId,
          );
        } on Object catch (e) {
          error = e;
        }
      case AgendaPaymentMode.none:
        setState(() {
          _busy = true;
          _repoError = null;
        });
        try {
          await widget.repository.completeAgenda(
            agendaId: widget.agenda.id,
            mode: AgendaPaymentMode.none,
          );
        } on Object catch (e) {
          error = e;
        }
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _repoError = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final Wallet? wallet = widget.snapshot.walletById(widget.agenda.walletId);
    final List<Entry> candidates = widget.snapshot.linkCandidatesFor(
      widget.agenda,
    );
    final bool walletAvailable = wallet != null;
    final String title = localizedSeedText(l10n, widget.agenda.title);
    String? repoMessage;
    if (_repoError != null) repoMessage = ledgerErrorText(l10n, _repoError!);

    return OrrerySheetFrame(
      title: l10n.agendaPaymentTitle,
      onClose: _busy ? null : () => Navigator.of(context).pop(false),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.agendaPaymentBody(title),
            style: OrreryTypography.body(colors.muted),
          ),
          if (widget.agenda.estimateMinor > 0) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.warnSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    OrrerySymbols.lock_clock_rounded,
                    size: 18,
                    color: colors.warn,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.agendaReserveNote,
                      style: OrreryTypography.bodySmall(colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          _ModeTile(
            title: l10n.agendaModeNew,
            icon: OrrerySymbols.receipt_long_rounded,
            selected: _mode == AgendaPaymentMode.newPayment,
            enabled: walletAvailable && !_busy,
            onTap: () => setState(() {
              _mode = AgendaPaymentMode.newPayment;
              _repoError = null;
            }),
          ),
          const SizedBox(height: 8),
          _ModeTile(
            title: l10n.agendaUseExisting,
            icon: OrrerySymbols.link_rounded,
            selected: _mode == AgendaPaymentMode.existing,
            enabled: candidates.isNotEmpty && !_busy,
            onTap: () => setState(() {
              _mode = AgendaPaymentMode.existing;
              _repoError = null;
            }),
          ),
          const SizedBox(height: 8),
          _ModeTile(
            title: l10n.agendaMarkDoneNoPay,
            icon: OrrerySymbols.check_circle_outline_rounded,
            selected: _mode == AgendaPaymentMode.none,
            enabled: !_busy,
            onTap: () => setState(() {
              _mode = AgendaPaymentMode.none;
              _repoError = null;
            }),
          ),
          const SizedBox(height: 16),
          if (_mode == AgendaPaymentMode.newPayment) ...<Widget>[
            if (wallet != null)
              OrreryPill(
                label: localizedSeedText(l10n, wallet.name),
                icon: OrrerySymbols.account_balance_wallet_rounded,
                background: colors.soft,
              ),
            const SizedBox(height: 12),
            OrreryTextField(
              controller: _amount,
              fieldKey: const Key('agenda-actual-field'),
              label: l10n.agendaActualLabel,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              errorText: _amountError == _PayError.amountRequired
                  ? l10n.composerAmountRequired
                  : null,
              onChanged: (_) {
                if (_amountError != _PayError.none || _repoError != null) {
                  setState(() {
                    _amountError = _PayError.none;
                    _repoError = null;
                  });
                }
              },
            ),
            const SizedBox(height: 14),
            Text(
              l10n.composerCategoryLabel,
              style: OrreryTypography.label(colors.ink),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String key in expenseCategoryKeys)
                  OrreryChoiceChip(
                    label: localizedCategory(l10n, key),
                    selected: _category == key,
                    onTap: _busy ? null : () => setState(() => _category = key),
                  ),
              ],
            ),
          ] else if (_mode == AgendaPaymentMode.existing) ...<Widget>[
            if (candidates.isEmpty)
              Text(
                l10n.agendaNoExisting,
                style: OrreryTypography.bodySmall(colors.muted),
              )
            else
              for (final Entry entry in candidates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ExistingEntryTile(
                    entry: entry,
                    languageCode: languageCode,
                    privacy: widget.privacy,
                    selected: _existingEntryId == entry.id,
                    onTap: _busy
                        ? null
                        : () => setState(() => _existingEntryId = entry.id),
                  ),
                ),
          ],
          if (repoMessage != null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.badSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                repoMessage,
                style: OrreryTypography.bodySmall(colors.bad),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OrreryPrimaryButton(
            label: l10n.agendaComplete,
            icon: OrrerySymbols.check_rounded,
            busy: _busy,
            onPressed:
                _busy ||
                    (_mode == AgendaPaymentMode.existing &&
                        _existingEntryId == null)
                ? null
                : _complete,
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: title,
      excludeSemantics: true,
      child: OrreryPressable(
        enabled: enabled,
        onTap: enabled ? onTap : null,
        semanticLabel: title,
        child: AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? colors.tint : colors.soft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? colors.brand : colors.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 20,
                color: enabled
                    ? (selected ? colors.brand : colors.ink)
                    : colors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: OrreryTypography.label(
                    !enabled
                        ? colors.muted
                        : selected
                        ? colors.brand
                        : colors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? OrrerySymbols.radio_button_checked_rounded
                    : OrrerySymbols.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? colors.brand : colors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExistingEntryTile extends StatelessWidget {
  const _ExistingEntryTile({
    required this.entry,
    required this.languageCode,
    required this.privacy,
    required this.selected,
    required this.onTap,
  });

  final Entry entry;
  final String languageCode;
  final bool privacy;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String title = localizedSeedText(l10n, entry.title);
    final String amount = privacy
        ? l10n.amountMasked
        : Money.format(-entry.amountMinor, languageCode);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $amount',
      excludeSemantics: true,
      child: OrreryPressable(
        enabled: onTap != null,
        onTap: onTap,
        semanticLabel: '$title, $amount',
        child: AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? colors.tint : colors.soft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? colors.brand : colors.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                selected
                    ? OrrerySymbols.radio_button_checked_rounded
                    : OrrerySymbols.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? colors.brand : colors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 2),
                    Text(
                      '${localizedCategory(l10n, entry.category)} • ${formatTime(entry.occurredAt, languageCode)}',
                      style: OrreryTypography.labelSmall(colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(amount, style: OrreryTypography.amountSmall(colors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

enum _AgendaError {
  none,
  titleRequired,
  timeInvalid,
  estimateInvalid,
  walletRequired,
  generic,
}

Future<bool> showAddAgendaDialog(
  BuildContext context, {
  required LedgerRepository repository,
  required LedgerSnapshot snapshot,
  required DateTime now,
}) async {
  final bool? added = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) =>
        _AddAgendaDialog(repository: repository, snapshot: snapshot, now: now),
  );
  return added ?? false;
}

class _AddAgendaDialog extends StatefulWidget {
  const _AddAgendaDialog({
    required this.repository,
    required this.snapshot,
    required this.now,
  });

  final LedgerRepository repository;
  final LedgerSnapshot snapshot;
  final DateTime now;

  @override
  State<_AddAgendaDialog> createState() => _AddAgendaDialogState();
}

class _AddAgendaDialogState extends State<_AddAgendaDialog> {
  final TextEditingController _title = TextEditingController();
  late final TextEditingController _time;
  final TextEditingController _estimate = TextEditingController();
  String? _walletId;
  _AgendaError _titleError = _AgendaError.none;
  _AgendaError _timeError = _AgendaError.none;
  _AgendaError _estimateError = _AgendaError.none;
  _AgendaError _walletError = _AgendaError.none;
  _AgendaError _formError = _AgendaError.none;
  bool _busy = false;

  static final RegExp _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  @override
  void initState() {
    super.initState();
    final DateTime next = widget.now.add(const Duration(hours: 1));
    final int hour = next.hour.clamp(0, 23);
    _time = TextEditingController(
      text: '${hour.toString().padLeft(2, '0')}:00',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _time.dispose();
    _estimate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final String title = _title.text.trim();
    final String timeRaw = _time.text.trim();
    final String estimateRaw = _estimate.text.trim();
    _AgendaError titleError = _AgendaError.none;
    _AgendaError timeError = _AgendaError.none;
    _AgendaError estimateError = _AgendaError.none;
    _AgendaError walletError = _AgendaError.none;

    if (title.isEmpty) titleError = _AgendaError.titleRequired;
    if (!_timePattern.hasMatch(timeRaw)) timeError = _AgendaError.timeInvalid;
    int estimateMinor = 0;
    if (estimateRaw.isNotEmpty) {
      final int? parsed = Money.wholeDigitsToMinor(estimateRaw);
      if (parsed == null) {
        estimateError = _AgendaError.estimateInvalid;
      } else {
        estimateMinor = parsed;
      }
    }
    if (estimateMinor > 0 && _walletId == null) {
      walletError = _AgendaError.walletRequired;
    }
    if (titleError != _AgendaError.none ||
        timeError != _AgendaError.none ||
        estimateError != _AgendaError.none ||
        walletError != _AgendaError.none) {
      setState(() {
        _titleError = titleError;
        _timeError = timeError;
        _estimateError = estimateError;
        _walletError = walletError;
        _formError = _AgendaError.none;
      });
      return;
    }
    final List<String> parts = timeRaw.split(':');
    final DateTime startsAt = DateTime(
      widget.now.year,
      widget.now.month,
      widget.now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
    setState(() {
      _busy = true;
      _titleError = _AgendaError.none;
      _timeError = _AgendaError.none;
      _estimateError = _AgendaError.none;
      _walletError = _AgendaError.none;
      _formError = _AgendaError.none;
    });
    try {
      await widget.repository.addAgenda(
        title: title,
        startsAt: startsAt,
        estimateMinor: estimateMinor,
        walletId: estimateMinor > 0 ? _walletId : _walletId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = _AgendaError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final List<Wallet> wallets = widget.snapshot.wallets;
    return OrreryDialog(
      title: l10n.agendaAdd,
      icon: OrrerySymbols.event_available_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          label: l10n.actionSave,
          onPressed: _busy ? null : _save,
          busy: _busy,
          expanded: false,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrreryTextField(
            controller: _title,
            fieldKey: const Key('agenda-title-field'),
            label: l10n.agendaTitleLabel,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _titleError == _AgendaError.titleRequired
                ? l10n.agendaTitleRequired
                : null,
            onChanged: (_) {
              if (_titleError != _AgendaError.none ||
                  _formError != _AgendaError.none) {
                setState(() {
                  _titleError = _AgendaError.none;
                  _formError = _AgendaError.none;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _time,
            fieldKey: const Key('agenda-time-field'),
            label: l10n.agendaTimeLabel,
            keyboardType: TextInputType.datetime,
            errorText: _timeError == _AgendaError.timeInvalid
                ? l10n.agendaTimeInvalid
                : null,
            onChanged: (_) {
              if (_timeError != _AgendaError.none) {
                setState(() => _timeError = _AgendaError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _estimate,
            fieldKey: const Key('agenda-estimate-field'),
            label: l10n.agendaEstimateField,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            errorText: _estimateError == _AgendaError.estimateInvalid
                ? l10n.agendaEstimateInvalid
                : null,
            onChanged: (_) {
              if (_estimateError != _AgendaError.none ||
                  _walletError != _AgendaError.none) {
                setState(() {
                  _estimateError = _AgendaError.none;
                  _walletError = _AgendaError.none;
                });
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.composerWalletLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OrreryChoiceChip(
                label: l10n.agendaWalletNone,
                selected: _walletId == null,
                onTap: _busy ? null : () => setState(() => _walletId = null),
              ),
              for (final Wallet wallet in wallets)
                OrreryChoiceChip(
                  label: localizedSeedText(l10n, wallet.name),
                  selected: _walletId == wallet.id,
                  onTap: _busy
                      ? null
                      : () => setState(() {
                          _walletId = wallet.id;
                          _walletError = _AgendaError.none;
                        }),
                ),
            ],
          ),
          if (_walletError == _AgendaError.walletRequired) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.agendaWalletRequired,
              style: OrreryTypography.labelSmall(colors.bad),
            ),
          ],
          if (_formError == _AgendaError.generic) ...<Widget>[
            const SizedBox(height: 10),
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
