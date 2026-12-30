import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../application/profile_avatar_controller.dart';
import '../domain/profile_avatar.dart';
import 'profile_avatar.dart';

class ProfileSheet extends ConsumerStatefulWidget {
  const ProfileSheet({super.key});

  @override
  ConsumerState<ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<ProfileSheet> {
  late final TextEditingController _name;
  bool _picking = false;
  bool _savingName = false;

  @override
  void initState() {
    super.initState();
    final String current = ref.read(ledgerProvider).value?.profile?.name ?? '';
    _name = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _picking = true);
    try {
      await ref.read(profileAvatarProvider.notifier).pickFromGallery();
    } on Object {
      if (mounted) {
        showOrrerySnackBar(context, l10n.profilePhotoPickFailed);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _saveName() async {
    if (_savingName) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _savingName = true);
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .updateProfileName(_name.text);
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      showOrrerySnackBar(context, l10n.profileNameSaved);
    } on Object {
      if (!mounted) return;
      showOrrerySnackBar(context, l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final ProfileAvatar avatar = ref.watch(profileAvatarProvider);
    final String name = ref.watch(ledgerProvider).value?.profile?.name ?? '';
    return OrrerySheetFrame(
      title: l10n.profileEdit,
      onClose: () => Navigator.of(context).pop(),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(child: OrreryProfileAvatar(name: name, size: 84)),
          const SizedBox(height: 10),
          Text(
            l10n.profilePhotoHint,
            textAlign: TextAlign.center,
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.profilePhotoPresets,
            style: OrreryTypography.labelSmall(colors.muted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (int i = 0; i < profilePresetIcons.length; i++)
                _PresetAvatarButton(
                  key: ValueKey<String>('profile-preset-$i'),
                  index: i,
                  selected:
                      avatar.kind == ProfileAvatarKind.preset &&
                      avatar.safePresetIndex == i,
                  semanticLabel: l10n.profilePresetLabel(i + 1),
                  onTap: () => unawaited(
                    ref.read(profileAvatarProvider.notifier).setPreset(i),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          OrreryPrimaryButton(
            key: const Key('profile-photo-gallery'),
            label: l10n.profilePhotoGallery,
            busy: _picking,
            onPressed: _picking ? null : () => unawaited(_pickPhoto()),
          ),
          if (!avatar.isInitial) ...<Widget>[
            const SizedBox(height: 8),
            OrreryGhostButton(
              key: const Key('profile-photo-remove'),
              label: l10n.profilePhotoRemove,
              onPressed: () =>
                  unawaited(ref.read(profileAvatarProvider.notifier).clear()),
            ),
          ],
          const SizedBox(height: 16),
          OrreryTextField(
            controller: _name,
            fieldKey: const Key('profile-name-field'),
            label: l10n.profileName,
            hint: l10n.profileNameHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_saveName()),
          ),
          const SizedBox(height: 10),
          OrrerySecondaryButton(
            key: const Key('profile-name-save'),
            label: l10n.profileNameSave,
            onPressed: _savingName ? null : () => unawaited(_saveName()),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Icon(
                OrrerySymbols.lock_outline_rounded,
                size: 15,
                color: colors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.profileLocalNote,
                  style: OrreryTypography.caption(colors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PresetAvatarButton extends StatelessWidget {
  const _PresetAvatarButton({
    super.key,
    required this.index,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: OrreryPressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: OrreryProfileAvatar.presetBackground(index, colors),
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? colors.ink : Colors.transparent,
              width: 3,
            ),
          ),
          child: Icon(
            profilePresetIcons[index],
            size: 25,
            color: OrreryProfileAvatar.presetForeground(index, colors),
          ),
        ),
      ),
    );
  }
}
