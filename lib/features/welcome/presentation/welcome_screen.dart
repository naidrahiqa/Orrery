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
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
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
                    center: const Alignment(0, -0.55),
                    radius: 1.05,
                    colors: <Color>[
                      colors.brand.withValues(alpha: 0.10),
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
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: colors.tint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.public_rounded,
                          color: colors.brand,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.appName,
                          style: OrreryTypography.sectionTitle(colors.ink),
                        ),
                      ),
                      OrreryIconButton(
                        key: const Key('welcome-appearance'),
                        icon: Icons.settings_rounded,
                        label: l10n.onboardingAppearance,
                        background: colors.surface,
                        onTap: () => context.push('/appearance'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(inset, 8, inset, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              height: 208,
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: OrreryOrbitPainter(
                                        ring: colors.brand.withValues(
                                          alpha: 0.28,
                                        ),
                                        dotA: colors.brand,
                                        dotB: colors.good,
                                        dotC: colors.warn,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 12,
                                    top: 4,
                                    child: Image.asset(
                                      'assets/images/orrery/saturn.webp',
                                      width: 148,
                                      height: 112,
                                      fit: BoxFit.contain,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                  Positioned(
                                    left: 22,
                                    bottom: 8,
                                    child: Image.asset(
                                      'assets/images/orrery/ori.webp',
                                      width: 112,
                                      height: 112,
                                      fit: BoxFit.contain,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.onboardingHeadline,
                              textAlign: TextAlign.center,
                              style: OrreryTypography.greeting(colors.ink),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.onboardingBody,
                              textAlign: TextAlign.center,
                              style: OrreryTypography.body(colors.muted),
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: OrreryBadge(
                                label: l10n.onboardingOffline,
                                icon: Icons.lock_outline_rounded,
                                background: colors.soft,
                                foreground: colors.muted,
                              ),
                            ),
                            const SizedBox(height: 26),
                            OrreryPrimaryButton(
                              key: const Key('onboarding-demo'),
                              label: l10n.onboardingSample,
                              icon: Icons.auto_awesome_rounded,
                              busy: _busy == DataProfile.demo,
                              onPressed: busy
                                  ? null
                                  : () => unawaited(_choose(DataProfile.demo)),
                            ),
                            const SizedBox(height: 10),
                            OrrerySecondaryButton(
                              key: const Key('onboarding-local'),
                              label: l10n.onboardingLocal,
                              icon: Icons.person_outline_rounded,
                              onPressed: busy
                                  ? null
                                  : () => unawaited(_choose(DataProfile.local)),
                            ),
                            const SizedBox(height: 12),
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
