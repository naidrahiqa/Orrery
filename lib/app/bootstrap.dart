import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/providers/core_providers.dart';
import '../features/ledger/application/ledger_providers.dart';
import '../features/ledger/data/ledger_repository.dart';
import 'app.dart';

/// Production entry point. Demo and local profiles live in two separate
/// SQLite files under the app support directory; one repository per file is
/// the single writer.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final Directory directory = await getApplicationSupportDirectory();
  final LedgerRepository demo = LedgerRepository.open(
    name: 'orrery_demo.sqlite',
    directory: () async => directory,
  );
  final LedgerRepository local = LedgerRepository.open(
    name: 'orrery_local.sqlite',
    directory: () async => directory,
  );
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        demoLedgerRepositoryProvider.overrideWithValue(demo),
        localLedgerRepositoryProvider.overrideWithValue(local),
      ],
      child: const OrreryApp(),
    ),
  );
}
