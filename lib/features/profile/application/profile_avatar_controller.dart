import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../ledger/application/ledger_providers.dart';
import '../domain/profile_avatar.dart';

const String profileAvatarStoragePrefix = 'profile_avatar_v4_';

final NotifierProvider<ProfileAvatarController, ProfileAvatar>
profileAvatarProvider =
    NotifierProvider<ProfileAvatarController, ProfileAvatar>(
      ProfileAvatarController.new,
    );

class ProfileAvatarController extends Notifier<ProfileAvatar> {
  late SharedPreferences _prefs;
  late String _profileKey;

  String get storageKey => '$profileAvatarStoragePrefix$_profileKey';

  @override
  ProfileAvatar build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final DataProfile profile = ref.watch(activeProfileProvider);
    _profileKey = profile.name;
    final String? raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const ProfileAvatar.initial();
    try {
      return ProfileAvatar.fromJson(jsonDecode(raw));
    } on Object {
      return const ProfileAvatar.initial();
    }
  }

  Future<void> _persist(ProfileAvatar next) async {
    state = next;
    await _prefs.setString(storageKey, jsonEncode(next.toJson()));
  }

  Future<void> _deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final File file = File(path);
      if (await file.exists()) await file.delete();
    } on Object {
      // A missing or stale avatar file should never block profile changes.
    }
  }

  Future<void> setPreset(int index) async {
    if (index < 0 || index >= profilePresetIcons.length) return;
    final String? oldPath = state.imagePath;
    await _persist(
      ProfileAvatar(kind: ProfileAvatarKind.preset, presetIndex: index),
    );
    unawaited(_deleteFile(oldPath));
  }

  Future<void> clear() async {
    final String? oldPath = state.imagePath;
    await _persist(const ProfileAvatar.initial());
    unawaited(_deleteFile(oldPath));
  }

  /// Picks an image from the system gallery and copies it into app-private
  /// storage. Returns `false` when the user cancels the picker.
  Future<bool> pickFromGallery() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 88,
    );
    if (picked == null) return false;
    final Uint8List bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return false;
    await savePhotoBytes(bytes);
    return true;
  }

  /// Saves encoded photo bytes into the app support directory. Public so a
  /// camera or share intent can reuse the same pipeline.
  Future<void> savePhotoBytes(Uint8List bytes) async {
    final Directory support = await getApplicationSupportDirectory();
    final Directory avatars = Directory('${support.path}/avatars');
    if (!await avatars.exists()) {
      await avatars.create(recursive: true);
    }
    final String stamp = DateTime.now().microsecondsSinceEpoch.toString();
    final String safeProfile = _profileKey.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '_',
    );
    final File target = File(
      '${avatars.path}/avatar_${safeProfile}_$stamp.jpg',
    );
    await target.writeAsBytes(bytes, flush: true);
    final String? oldPath = state.imagePath;
    await _persist(
      ProfileAvatar(kind: ProfileAvatarKind.photo, imagePath: target.path),
    );
    unawaited(_deleteFile(oldPath));
  }
}
