import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

enum ProfileAvatarKind { initial, preset, photo }

/// Six on-device preset avatars. Icons come from the bundled Orrery symbol
/// subset so presets render consistently offline and in tests.
const List<IconData> profilePresetIcons = <IconData>[
  OrrerySymbols.planet_rounded,
  OrrerySymbols.auto_awesome_rounded,
  OrrerySymbols.savings_rounded,
  OrrerySymbols.pie_chart_rounded,
  OrrerySymbols.timer_rounded,
  OrrerySymbols.account_balance_wallet_rounded,
];

@immutable
class ProfileAvatar {
  const ProfileAvatar({required this.kind, this.presetIndex, this.imagePath});

  const ProfileAvatar.initial()
    : kind = ProfileAvatarKind.initial,
      presetIndex = null,
      imagePath = null;

  final ProfileAvatarKind kind;
  final int? presetIndex;
  final String? imagePath;

  bool get isInitial => kind == ProfileAvatarKind.initial;

  int get safePresetIndex {
    final int? value = presetIndex;
    if (value == null || value < 0 || value >= profilePresetIcons.length) {
      return 0;
    }
    return value;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'presetIndex': presetIndex,
    'imagePath': imagePath,
  };

  static ProfileAvatar fromJson(Object? raw) {
    if (raw is! Map) return const ProfileAvatar.initial();
    final Object? kindRaw = raw['kind'];
    if (kindRaw == ProfileAvatarKind.preset.name) {
      final Object? indexRaw = raw['presetIndex'];
      final int index = indexRaw is int ? indexRaw : 0;
      if (index < 0 || index >= profilePresetIcons.length) {
        return const ProfileAvatar.initial();
      }
      return ProfileAvatar(kind: ProfileAvatarKind.preset, presetIndex: index);
    }
    if (kindRaw == ProfileAvatarKind.photo.name) {
      final Object? path = raw['imagePath'];
      if (path is String && path.isNotEmpty) {
        return ProfileAvatar(kind: ProfileAvatarKind.photo, imagePath: path);
      }
    }
    return const ProfileAvatar.initial();
  }
}
