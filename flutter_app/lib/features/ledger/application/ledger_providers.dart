import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../data/ledger_repository.dart';
import '../domain/ledger_snapshot.dart';

enum DataProfile { none, demo, local }

const String profileStorageKey = 'profile_mode_v4';

final NotifierProvider<ActiveProfileController, DataProfile>
activeProfileProvider = NotifierProvider<ActiveProfileController, DataProfile>(
  ActiveProfileController.new,
);

class ActiveProfileController extends Notifier<DataProfile> {
  @override
  DataProfile build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = prefs.getString(profileStorageKey);
    for (final DataProfile profile in DataProfile.values) {
      if (profile.name == raw) return profile;
    }
    return DataProfile.none;
  }

  Future<void> activate(DataProfile profile) async {
    state = profile;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(profileStorageKey, profile.name);
  }
}

/// Both repositories are created in bootstrap() and use separate database
/// files. The demo repository is never the same file as the local one.
final Provider<LedgerRepository> demoLedgerRepositoryProvider =
    Provider<LedgerRepository>((Ref ref) {
      throw UnimplementedError(
        'demoLedgerRepositoryProvider must be overridden',
      );
    });

final Provider<LedgerRepository> localLedgerRepositoryProvider =
    Provider<LedgerRepository>((Ref ref) {
      throw UnimplementedError(
        'localLedgerRepositoryProvider must be overridden',
      );
    });

final Provider<LedgerRepository> activeLedgerRepositoryProvider =
    Provider<LedgerRepository>((Ref ref) {
      final DataProfile profile = ref.watch(activeProfileProvider);
      switch (profile) {
        case DataProfile.demo:
          return ref.watch(demoLedgerRepositoryProvider);
        case DataProfile.local:
          return ref.watch(localLedgerRepositoryProvider);
        case DataProfile.none:
          throw StateError('No data profile selected');
      }
    });

/// Streams a fresh [LedgerSnapshot] after every repository write.
final StreamProvider<LedgerSnapshot> ledgerProvider =
    StreamProvider<LedgerSnapshot>((Ref ref) {
      final LedgerRepository repository = ref.watch(
        activeLedgerRepositoryProvider,
      );
      return repository.watch();
    });
