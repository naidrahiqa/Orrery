import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_haptics.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_exceptions.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

enum _ComposerError {
  amountRequired,
  amountTooLarge,
  titleRequired,
  walletRequired,
  insufficient,
  generic,
}

class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({super.key, required this.kind});

  final String kind;

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final ScrollController _scroll = ScrollController();

  String _digits = '';
  late String _category;
  String? _walletId;
  DateTime? _selectedDate;
  bool _detailsOpen = false;
  _ComposerError? _amountError;
  _ComposerError? _titleError;
  _ComposerError? _walletError;
  _ComposerError? _formError;
  bool _saving = false;

  bool get _isIncome => widget.kind == kindIncome;
  bool get _validKind =>
      widget.kind == kindExpense || widget.kind == kindIncome;
  List<String> get _categories =>
      _isIncome ? incomeCategoryKeys : expenseCategoryKeys;

  @override
  void initState() {
    super.initState();
    _category = _categories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _scroll.dispose();
    super.dispose();
  }

  int get _amountMinor {
    if (_digits.isEmpty) return 0;
    return Money.wholeDigitsToMinor(_digits) ?? 0;
  }

  void _appendKey(String token) {
    if (_saving) return;
    String next = _digits + token;
    next = next.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (next.isEmpty) next = '0';
    if (next.length > Money.maxWholeDigits) {
      setState(() => _amountError = _ComposerError.amountTooLarge);
      return;
    }
    setState(() {
      _digits = next;
      _amountError = null;
      _formError = null;
    });
  }

  void _deleteKey() {
    if (_saving) return;
    if (_digits.isEmpty) return;
    setState(() {
      _digits = _digits.substring(0, _digits.length - 1);
      _amountError = null;
      _formError = null;
    });
  }

  void _scrollTop() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: OrreryMotion.of(context, OrreryMotion.normal),
      curve: OrreryMotion.enterCurve,
    );
  }

  String? _messageFor(AppLocalizations l10n, _ComposerError? error) {
    switch (error) {
      case null:
        return null;
      case _ComposerError.amountRequired:
        return l10n.composerAmountRequired;
      case _ComposerError.amountTooLarge:
        return l10n.composerAmountTooLarge;
      case _ComposerError.titleRequired:
        return l10n.composerTitleRequired;
      case _ComposerError.walletRequired:
        return l10n.composerSelectWallet;
      case _ComposerError.insufficient:
        return l10n.composerInsufficient;
      case _ComposerError.generic:
        return l10n.errorGeneric;
    }
  }

  _ComposerError _mapError(Object error) {
    if (error is InsufficientFundsException) return _ComposerError.insufficient;
    if (error is NotFoundLedgerException) return _ComposerError.walletRequired;
    if (error is InvalidLedgerInputException) return _ComposerError.generic;
    return _ComposerError.generic;
  }

  Future<void> _pickWallet(
    BuildContext context,
    AppLocalizations l10n,
    List<Wallet> wallets,
  ) async {
    final String? picked = await showOrrerySheet<String>(
      context: context,
      builder: (BuildContext sheetContext) {
        return OrrerySheetFrame(
          title: l10n.composerSelectWallet,
          onClose: () => Navigator.of(sheetContext).pop(),
          closeLabel: l10n.actionClose,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final Wallet wallet in wallets)
                OrreryChoiceChip(
                  label: localizedSeedText(l10n, wallet.name),
                  selected: wallet.id == _walletId,
                  onTap: () => Navigator.of(sheetContext).pop(wallet.id),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _walletId = picked;
        _walletError = null;
        _formError = null;
      });
    }
  }

  Future<void> _pickCategory(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final String? picked = await showOrrerySheet<String>(
      context: context,
      builder: (BuildContext sheetContext) {
        return OrrerySheetFrame(
          title: l10n.composerCategoryLabel,
          onClose: () => Navigator.of(sheetContext).pop(),
          closeLabel: l10n.actionClose,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String key in _categories)
                OrreryChoiceChip(
                  label: localizedCategory(l10n, key),
                  selected: key == _category,
                  onTap: () => Navigator.of(sheetContext).pop(key),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _category = picked);
    }
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime initialDate,
    DateTime now,
  ) async {
    final Locale locale = Localizations.localeOf(context);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      locale: locale,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = dateOnly(picked));
    }
  }

  Future<bool> _confirmDuplicate({
    required BuildContext context,
    required AppLocalizations l10n,
    required String title,
    required int amountMinor,
    required String languageCode,
  }) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => OrreryDialog(
        title: l10n.composerDuplicateTitle,
        icon: Icons.content_copy_rounded,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          OrreryPrimaryButton(
            label: l10n.composerSaveAnyway,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
        child: Text(
          l10n.composerDuplicateBody(
            title,
            Money.format(amountMinor, languageCode),
          ),
          style: OrreryTypography.bodySmall(dialogContext.colors.muted),
        ),
      ),
    );
    return confirm == true;
  }

  Future<void> _onSave({
    required AppLocalizations l10n,
    required LedgerSnapshot snapshot,
    required DateTime selectedDate,
    required DateTime now,
  }) async {
    if (_saving) return;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final int amountMinor = _amountMinor;
    final String title = _title.text.trim();
    final String? walletId = _walletId;

    _ComposerError? amountError;
    _ComposerError? titleError;
    _ComposerError? walletError;
    if (_digits.isEmpty || amountMinor <= 0) {
      amountError = _ComposerError.amountRequired;
    } else if (!Money.isValidMinor(amountMinor)) {
      amountError = _ComposerError.amountTooLarge;
    }
    if (title.isEmpty) titleError = _ComposerError.titleRequired;
    if (walletId == null ||
        !snapshot.wallets.any((Wallet w) => w.id == walletId)) {
      walletError = _ComposerError.walletRequired;
    }
    if (amountError != null || titleError != null || walletError != null) {
      setState(() {
        _amountError = amountError;
        _titleError = titleError;
        _walletError = walletError;
        _formError = null;
      });
      _scrollTop();
      return;
    }

    final String selectedDay = dayKey(selectedDate);
    final bool duplicate = snapshot.entries.any(
      (Entry entry) =>
          entry.voidedAt == null &&
          entry.kind == widget.kind &&
          entry.amountMinor == amountMinor &&
          dayKey(entry.occurredAt) == selectedDay &&
          entry.title.trim().toLowerCase() == title.toLowerCase(),
    );
    if (duplicate) {
      final bool proceed = await _confirmDuplicate(
        context: context,
        l10n: l10n,
        title: title,
        amountMinor: amountMinor,
        languageCode: languageCode,
      );
      if (!proceed || !mounted) return;
    }

    final bool today = dayKey(now) == selectedDay;
    final DateTime occurredAt = today
        ? DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
            now.hour,
            now.minute,
            now.second,
          )
        : DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 12);

    setState(() {
      _saving = true;
      _amountError = null;
      _titleError = null;
      _walletError = null;
      _formError = null;
    });

    final LedgerRepository repository = ref.read(
      activeLedgerRepositoryProvider,
    );
    try {
      final String entryId = await repository.recordEntry(
        kind: widget.kind,
        title: title,
        category: _category,
        amountMinor: amountMinor,
        walletId: walletId!,
        occurredAt: occurredAt,
        note: _note.text.trim(),
      );
      if (!mounted) return;
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
        context,
      );
      final EdgeInsets margin = EdgeInsets.fromLTRB(
        16,
        0,
        16,
        OrreryLayout.bottomClearance(context),
      );
      final String savedText = _isIncome
          ? l10n.composerSavedIncome
          : l10n.composerSavedExpense;

      Future<void> undo() async {
        try {
          await repository.voidEntry(entryId);
          if (messenger != null && messenger.mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 2),
                  margin: margin,
                  content: Text(l10n.composerUndone),
                ),
              );
          }
        } on Object {
          if (messenger != null && messenger.mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 3),
                  margin: margin,
                  content: Text(l10n.errorGeneric),
                ),
              );
          }
        }
      }

      showOrrerySnackBar(
        context,
        savedText,
        actionLabel: l10n.actionUndo,
        onAction: () => unawaited(undo()),
        messenger: messenger,
        duration: const Duration(seconds: 5),
      );
      unawaited(OrreryHaptics.light());
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } on Object catch (error) {
      if (!mounted) return;
      final _ComposerError mapped = _mapError(error);
      setState(() {
        _saving = false;
        if (mapped == _ComposerError.insufficient) {
          _formError = mapped;
          _amountError = null;
        } else {
          _formError = mapped;
        }
      });
      _scrollTop();
    }
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    OrreryColors colors,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          OrreryIconButton(
            icon: Icons.close_rounded,
            label: l10n.actionBack,
            onTap: _saving ? null : () => context.pop(),
            enabled: !_saving,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isIncome ? l10n.composerIncomeTitle : l10n.composerExpenseTitle,
              style: OrreryTypography.sectionTitle(colors.ink)
                  .copyWith(fontSize: 22, letterSpacing: -0.2),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;

    if (!_validKind) {
      return Scaffold(
        backgroundColor: colors.bg,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.errorGeneric,
                    textAlign: TextAlign.center,
                    style: OrreryTypography.body(colors.muted),
                  ),
                  const SizedBox(height: 16),
                  OrreryPrimaryButton(
                    label: l10n.actionBack,
                    expanded: false,
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final DateTime now = ref.watch(clockProvider)();

    return Scaffold(
      backgroundColor: colors.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: ledger.when(
          loading: () => Column(
            children: <Widget>[
              _buildHeader(context, l10n, colors),
              const Expanded(child: Center(child: CircularProgressIndicator())),
            ],
          ),
          error: (Object error, StackTrace stack) => Column(
            children: <Widget>[
              _buildHeader(context, l10n, colors),
              Expanded(
                child: Center(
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
              ),
            ],
          ),
          data: (LedgerSnapshot snapshot) {
            if (snapshot.wallets.isEmpty) {
              return Column(
                children: <Widget>[
                  _buildHeader(context, l10n, colors),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: OrreryEmptyState(
                            icon: Icons.account_balance_wallet_outlined,
                            title: l10n.composerNoWalletTitle,
                            body: l10n.composerNoWalletBody,
                            actionLabel: l10n.composerGoToFinance,
                            onAction: () => context.go('/finance'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            if (_walletId == null ||
                !snapshot.wallets.any((Wallet w) => w.id == _walletId)) {
              _walletId = snapshot.wallets.first.id;
            }
            final Wallet? selectedWallet = snapshot.walletById(_walletId);
            final DateTime today = dateOnly(now);
            final DateTime selectedDate = _selectedDate ?? today;
            final String languageCode = Localizations.localeOf(context)
                .languageCode;
            final String formattedAmount = Money.format(
              _amountMinor,
              languageCode,
            );
            final double factor =
                MediaQuery.textScalerOf(context).scale(14) / 14;
            final bool keyboardOpen =
                MediaQuery.viewInsetsOf(context).bottom > 0;

            return Column(
              children: <Widget>[
                _buildHeader(context, l10n, colors),
                Expanded(
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final double maxKeyForScreen =
                          ((constraints.maxHeight * 0.42) - 18) / 4;
                      double idealKey = 48 + (factor.clamp(1.0, 1.6) - 1) * 20;
                      if (idealKey > maxKeyForScreen) {
                        idealKey = maxKeyForScreen;
                      }
                      if (idealKey < 34) idealKey = 34;

                      final Widget saveButton = OrreryPrimaryButton(
                        key: const Key('composer-save'),
                        label: _isIncome
                            ? l10n.composerSaveIncome
                            : l10n.composerSaveExpense,
                        icon: Icons.check_rounded,
                        busy: _saving,
                        onPressed: _saving
                            ? null
                            : () => _onSave(
                                l10n: l10n,
                                snapshot: snapshot,
                                selectedDate: selectedDate,
                                now: now,
                              ),
                      );

                      final Widget fields = Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: SingleChildScrollView(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  l10n.composerAmountLabel,
                                  textAlign: TextAlign.center,
                                  style: OrreryTypography.labelSmall(
                                    colors.muted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    formattedAmount,
                                    style: OrreryTypography.composerAmount(
                                      _amountError ==
                                              _ComposerError.amountRequired
                                          ? colors.bad
                                          : colors.ink,
                                    ),
                                  ),
                                ),
                                if (_amountError != null) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    _messageFor(l10n, _amountError) ?? '',
                                    textAlign: TextAlign.center,
                                    style: OrreryTypography.labelSmall(
                                      colors.bad,
                                    ),
                                  ),
                                ],
                                if (_formError != null) ...<Widget>[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colors.badSoft,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 18,
                                          color: colors.bad,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _messageFor(l10n, _formError) ?? '',
                                            style: OrreryTypography.bodySmall(
                                              colors.bad,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                OrreryTextField(
                                  controller: _title,
                                  fieldKey: const Key('composer-title-field'),
                                  label: l10n.composerTitleLabel,
                                  hint: l10n.composerTitleHint,
                                  textInputAction: TextInputAction.next,
                                  errorText: _messageFor(l10n, _titleError),
                                  onChanged: (_) {
                                    if (_titleError != null ||
                                        _formError != null) {
                                      setState(() {
                                        _titleError = null;
                                        _formError = null;
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    OrreryPill(
                                      label: localizedCategory(l10n, _category),
                                      icon: categoryIcon(_category),
                                      onTap: () => _pickCategory(context, l10n),
                                      semanticLabel:
                                          '${l10n.composerCategoryLabel}, ${localizedCategory(l10n, _category)}',
                                    ),
                                    OrreryPill(
                                      label: selectedWallet == null
                                          ? l10n.composerSelectWallet
                                          : localizedSeedText(
                                              l10n,
                                              selectedWallet.name,
                                            ),
                                      icon:
                                          Icons.account_balance_wallet_rounded,
                                      background: _walletError != null
                                          ? colors.badSoft
                                          : colors.soft,
                                      foreground: _walletError != null
                                          ? colors.bad
                                          : colors.ink,
                                      onTap: () => _pickWallet(
                                        context,
                                        l10n,
                                        snapshot.wallets,
                                      ),
                                      semanticLabel:
                                          '${l10n.composerWalletLabel}, ${selectedWallet == null ? l10n.composerSelectWallet : localizedSeedText(l10n, selectedWallet.name)}',
                                    ),
                                    OrreryPill(
                                      label: formatShortDate(
                                        selectedDate,
                                        languageCode,
                                      ),
                                      icon: Icons.calendar_today_rounded,
                                      onTap: () =>
                                          _pickDate(context, selectedDate, now),
                                      semanticLabel:
                                          '${l10n.composerDateLabel}, ${formatShortDate(selectedDate, languageCode)}',
                                    ),
                                  ],
                                ),
                                if (_walletError != null) ...<Widget>[
                                  const SizedBox(height: 6),
                                  Text(
                                    _messageFor(l10n, _walletError) ?? '',
                                    style: OrreryTypography.labelSmall(
                                      colors.bad,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Text(
                                  l10n.composerCategoryLabel,
                                  style: OrreryTypography.label(colors.ink),
                                ),
                                const SizedBox(height: 8),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      for (final String key in _categories)
                                        _CategoryCircle(
                                          label: localizedCategory(l10n, key),
                                          icon: categoryIcon(key),
                                          selected: key == _category,
                                          width: factor >= 1.5 ? 96 : 72,
                                          onTap: () =>
                                              setState(() => _category = key),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OrreryCard(
                                  padding: EdgeInsets.zero,
                                  borderRadius: OrreryRadius.smallCard,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      OrreryPressable(
                                        onTap: () => setState(
                                          () => _detailsOpen = !_detailsOpen,
                                        ),
                                        semanticLabel: l10n.composerMoreDetails,
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.notes_rounded,
                                                size: 20,
                                                color: colors.brand,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  l10n.composerMoreDetails,
                                                  style:
                                                      OrreryTypography.bodyStrong(
                                                        colors.ink,
                                                      ),
                                                ),
                                              ),
                                              Icon(
                                                _detailsOpen
                                                    ? Icons.expand_less_rounded
                                                    : Icons.expand_more_rounded,
                                                color: colors.muted,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (_detailsOpen)
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            0,
                                            14,
                                            14,
                                          ),
                                          child: OrreryTextField(
                                            controller: _note,
                                            fieldKey: const Key(
                                              'composer-note-field',
                                            ),
                                            label: l10n.composerNoteLabel,
                                            hint: l10n.composerNoteHint,
                                            maxLines: 3,
                                            minLines: 2,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );

                      final Widget saveArea = Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              keyboardOpen ? 8 : 10,
                              20,
                              keyboardOpen ? 10 : 10,
                            ),
                            child: saveButton,
                          ),
                        ),
                      );

                      if (keyboardOpen) {
                        return Column(
                          children: <Widget>[
                            Expanded(child: fields),
                            saveArea,
                          ],
                        );
                      }

                      return Column(
                        children: <Widget>[
                          Expanded(child: fields),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Column(
                                  children: <Widget>[
                                    for (final List<String> row
                                        in const <List<String>>[
                                          <String>['1', '2', '3'],
                                          <String>['4', '5', '6'],
                                          <String>['7', '8', '9'],
                                          <String>['00', '0', 'delete'],
                                        ])
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 6,
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            for (
                                              int i = 0;
                                              i < row.length;
                                              i++
                                            ) ...<Widget>[
                                              if (i > 0)
                                                const SizedBox(width: 8),
                                              Expanded(
                                                child: SizedBox(
                                                  height: idealKey,
                                                  child: row[i] == 'delete'
                                                      ? _KeypadKey(
                                                          key: const ValueKey(
                                                            'keypad-delete',
                                                          ),
                                                          semanticLabel: l10n
                                                              .composerKeyDelete,
                                                          onTap: _deleteKey,
                                                          child: Icon(
                                                            Icons
                                                                .backspace_outlined,
                                                            size: 22,
                                                            color: colors.ink,
                                                          ),
                                                        )
                                                      : _KeypadKey(
                                                          key: ValueKey(
                                                            'keypad-${row[i]}',
                                                          ),
                                                          semanticLabel: row[i],
                                                          onTap: () =>
                                                              _appendKey(
                                                                row[i],
                                                              ),
                                                          child: FittedBox(
                                                            fit: BoxFit
                                                                .scaleDown,
                                                            child: Text(
                                                              row[i],
                                                              style:
                                                                  OrreryTypography.keypad(
                                                                    colors.ink,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                ),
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
                          saveArea,
                        ],
                      );
                    },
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

class _CategoryCircle extends StatelessWidget {
  const _CategoryCircle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: OrreryPressable(
          onTap: onTap,
          semanticLabel: label,
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: OrreryMotion.of(context, OrreryMotion.fast),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: selected ? colors.brand : colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? colors.brand : colors.outline,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: selected ? colors.onBrand : colors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: OrreryTypography.labelSmall(
                      selected ? colors.ink : colors.muted,
                    ),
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

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      pressedScale: 0.94,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outline),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
