import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in bootstrap() (and tests) with the real instance.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((Ref ref) {
      throw UnimplementedError('sharedPreferencesProvider must be overridden');
    });

/// Wall clock used by presentation logic. Tests override this with a fixed
/// instant so greetings, today’s budget, and seeded dates stay deterministic.
final Provider<DateTime Function()> clockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);
