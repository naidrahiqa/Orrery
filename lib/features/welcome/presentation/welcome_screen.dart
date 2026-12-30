import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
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
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(inset, 8, inset, 0),
              child: Row(
                children: <Widget>[
                  Icon(
                    OrrerySymbols.planet_rounded,
                    color: colors.brand,
                    size: 31,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.screenTitle(colors.ink)
                          .copyWith(fontSize: 30, fontWeight: FontWeight.w700),
                    ),
                  ),
                  OrreryPressable(
                    key: const Key('welcome-appearance'),
                    onTap: () => context.push('/appearance'),
                    semanticLabel: l10n.onboardingAppearance,
                    child: Container(
                      height: 36,
                      constraints: const BoxConstraints(minWidth: 46),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.tint,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        Localizations.localeOf(context).languageCode
                            .toUpperCase(),
                        style: OrreryTypography.label(
                          colors.brand,
                        ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(inset, 8, inset, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(
                          height: 258,
                          child: Center(
                            child: StaggeredEntrance(
                              index: 0,
                              offset: 0,
                              scaleFrom: 0.86,
                              rotationFrom: -0.035,
                              child: Image.asset(
                                'assets/images/orrery/planet-cutout.webp',
                                width: 400,
                                height: 258,
                                fit: BoxFit.contain,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        StaggeredEntrance(
                          index: 1,
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.35,
                            child: Text(
                              l10n.onboardingHeadline,
                              style: OrreryTypography.screenTitle(colors.ink)
                                  .copyWith(
                                    fontSize: 35,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.875,
                                    height: 1.18,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          index: 2,
                          child: Text(
                            l10n.onboardingBody,
                            style: OrreryTypography.body(colors.muted).copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        StaggeredEntrance(
                          index: 3,
                          child: OrreryPrimaryButton(
                            key: const Key('onboarding-demo'),
                            label: l10n.onboardingSample,
                            busy: _busy == DataProfile.demo,
                            onPressed: busy
                                ? null
                                : () => unawaited(_choose(DataProfile.demo)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          index: 4,
                          child: OrrerySecondaryButton(
                            key: const Key('onboarding-local'),
                            label: l10n.onboardingLocal,
                            onPressed: busy
                                ? null
                                : () => unawaited(_choose(DataProfile.local)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        StaggeredEntrance(
                          index: 5,
                          child: Text(
                            l10n.onboardingLocalHint,
                            textAlign: TextAlign.center,
                            style: OrreryTypography.labelSmall(colors.muted),
                          ),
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
    );
  }
}
