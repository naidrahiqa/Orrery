import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../application/profile_avatar_controller.dart';
import '../domain/profile_avatar.dart';

/// Circular avatar shown in Home and Profile. Defaults to the existing
/// initial/planet treatment so existing layouts and goldens stay stable.
class OrreryProfileAvatar extends ConsumerWidget {
  const OrreryProfileAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  static Color presetBackground(int index, OrreryColors colors) {
    switch (index % 6) {
      case 0:
        return colors.brand;
      case 1:
        return colors.walletOcean;
      case 2:
        return colors.walletForest;
      case 3:
        return colors.walletSunset;
      case 4:
        return colors.walletViolet;
      default:
        return colors.brand;
    }
  }

  static Color presetForeground(int index, OrreryColors colors) =>
      index % 6 == 0 ? colors.onBrand : colors.onWallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OrreryColors colors = context.colors;
    final ProfileAvatar avatar = ref.watch(profileAvatarProvider);
    final double scale = size / 44;
    final Widget initialAvatar = _InitialAvatar(
      name: name,
      size: size,
      scale: scale,
    );

    Widget content;
    switch (avatar.kind) {
      case ProfileAvatarKind.photo:
        final String path = avatar.imagePath ?? '';
        if (path.isEmpty) {
          content = initialAvatar;
        } else {
          content = ClipOval(
            child: Image.file(
              File(path),
              width: size,
              height: size,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stack,
              ) => initialAvatar,
            ),
          );
        }
      case ProfileAvatarKind.preset:
        final int index = avatar.safePresetIndex;
        content = Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: presetBackground(index, colors),
            shape: BoxShape.circle,
          ),
          child: Icon(
            profilePresetIcons[index],
            size: size * 0.48,
            color: presetForeground(index, colors),
          ),
        );
      case ProfileAvatarKind.initial:
        content = initialAvatar;
    }
    return content;
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({
    required this.name,
    required this.size,
    required this.scale,
  });

  final String name;
  final double size;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final String trimmed = name.trim();
    final String initial = trimmed.isEmpty
        ? ''
        : String.fromCharCode(trimmed.runes.first).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.tint, shape: BoxShape.circle),
      child: initial.isEmpty
          ? Padding(
              padding: EdgeInsets.all(6 * scale),
              child: Image.asset(
                'assets/images/orrery/ori.webp',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            )
          : Text(
              initial,
              style: OrreryTypography.greeting(colors.brand)
                  .copyWith(fontSize: 21 * scale),
            ),
    );
  }
}
