import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  DataProfile? _busy;

  Future<void> _choose(DataProfile profile) async {
    if (_busy != null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _busy = profile);
    try {
      final LedgerRepository repository = profile == DataProfile.demo
          ? ref.read(demoLedgerRepositoryProvider)
          : ref.read(localLedgerRepositoryProvider);
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      final String seededKey = 'seeded_v4_${profile.name}';
      if (prefs.getBool(seededKey) != true) {
        if (profile == DataProfile.demo) {
          await repository.seedDemo();
        } else {
          await repository.seedLocal();
        }
        await prefs.setBool(seededKey, true);
      }
      await ref.read(activeProfileProvider.notifier).activate(profile);
      if (!mounted) return;
      context.go('/home');
    } on Object {
      if (!mounted) return;
      setState(() => _busy = null);
      showOrrerySnackBar(context, l10n.errorGeneric, aboveNav: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final double inset = OrreryLayout.horizontalInset(context);
    final bool busy = _busy != null;

    return Scaffold(
      backgroundColor: colors.bg,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.62),
                    radius: 1.1,
                    colors: <Color>[
                      colors.brand.withValues(alpha: 0.09),
                      colors.bg.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(inset, 8, inset, 0),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.tint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.public_rounded,
                          color: colors.brand,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrreryTypography.screenTitle(
                            colors.ink,
                          ).copyWith(fontSize: 30, fontWeight: FontWeight.w700),
                        ),
                      ),
                      OrreryIconButton(
                        key: const Key('welcome-appearance'),
                        icon: Icons.settings_outlined,
                        label: l10n.onboardingAppearance,
                        background: colors.surface,
                        onTap: () => context.push('/appearance'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(inset, 4, inset, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              height: 256,
                              child: Center(
                                child: Image.asset(
                                  'assets/images/orrery/planet-cutout.webp',
                                  width: 420,
                                  height: 256,
                                  fit: BoxFit.contain,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.35,
                              child: Text(
                                l10n.onboardingHeadline,
                                style: OrreryTypography.screenTitle(colors.ink)
                                    .copyWith(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                      height: 1.16,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.onboardingBody,
                              style: OrreryTypography.body(colors.muted)
                                  .copyWith(fontSize: 16, height: 1.45),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 15,
                                  color: colors.muted,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.onboardingOffline,
                                    style: OrreryTypography.labelSmall(
                                      colors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            OrreryPrimaryButton(
                              key: const Key('onboarding-demo'),
                              label: l10n.onboardingSample,
                              busy: _busy == DataProfile.demo,
                              onPressed: busy
                                  ? null
                                  : () => unawaited(_choose(DataProfile.demo)),
                            ),
                            const SizedBox(height: 12),
                            OrrerySecondaryButton(
                              key: const Key('onboarding-local'),
                              label: l10n.onboardingLocal,
                              onPressed: busy
                                  ? null
                                  : () => unawaited(_choose(DataProfile.local)),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.onboardingLocalHint,
                              textAlign: TextAlign.center,
                              style: OrreryTypography.labelSmall(colors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
