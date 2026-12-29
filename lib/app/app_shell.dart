import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/orrery_colors.dart';
import '../design_system/tokens/orrery_elevation.dart';
import '../design_system/tokens/orrery_haptics.dart';
import '../design_system/tokens/orrery_tokens.dart';
import '../design_system/tokens/orrery_typography.dart';
import '../design_system/widgets/orrery_motion.dart';
import '../design_system/widgets/orrery_pressable.dart';
import '../l10n/app_localizations.dart';

class _Destination {
  const _Destination({
    required this.branchIndex,
    required this.keyName,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final int branchIndex;
  final String keyName;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Responsive shell: a custom floating five-position pill on phones and a
/// side rail on wide layouts (tablets, landscape, split screen). Both keep the
/// four branches in an IndexedStack so their state survives tab switches.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    unawaited(OrreryHaptics.selection());
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _openQuickAdd(BuildContext context) {
    unawaited(OrreryHaptics.light());
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    unawaited(context.push<void>('/quick-add'));
  }

  List<_Destination> _destinations(AppLocalizations l10n) => <_Destination>[
    _Destination(
      branchIndex: 0,
      keyName: 'nav-home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: l10n.navHome,
    ),
    _Destination(
      branchIndex: 1,
      keyName: 'nav-finance',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
      label: l10n.navFinance,
    ),
    _Destination(
      branchIndex: 2,
      keyName: 'nav-agenda',
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_available_rounded,
      label: l10n.navAgenda,
    ),
    _Destination(
      branchIndex: 3,
      keyName: 'nav-ori',
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome_rounded,
      label: l10n.navOri,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool rail = OrreryLayout.useRail(context);
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final List<_Destination> destinations = _destinations(l10n);
    final Widget branch = navigationShell;

    if (rail) {
      final double width = MediaQuery.sizeOf(context).width;
      final double height = MediaQuery.sizeOf(context).height;
      return Scaffold(
        backgroundColor: context.colors.bg,
        body: Row(
          children: <Widget>[
            _NavRail(
              destinations: destinations,
              currentIndex: navigationShell.currentIndex,
              onSelect: _goBranch,
              onQuickAdd: () => _openQuickAdd(context),
            ),
            Expanded(
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(size: Size(width - 88, height)),
                child: branch,
              ),
            ),
          ],
        ),
      );
    }

    final OrreryColors colors = context.colors;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: colors.bg,
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: branch),
          if (!keyboardOpen) ...<Widget>[
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 96 + safeBottom,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const <double>[0, 0.45, 1],
                      colors: <Color>[
                        colors.bg.withValues(alpha: 0),
                        colors.bg.withValues(alpha: 0.92),
                        colors.bg,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12 + safeBottom,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _FloatingPill(
                    destinations: destinations,
                    currentIndex: navigationShell.currentIndex,
                    onSelect: _goBranch,
                    onQuickAdd: () => _openQuickAdd(context),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.onQuickAdd,
  });

  final List<_Destination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final _Destination home = destinations[0];
    final _Destination finance = destinations[1];
    final _Destination agenda = destinations[2];
    final _Destination ori = destinations[3];
    return Container(
      height: OrrerySpacing.navHeight,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: colors.navSurface,
        borderRadius: BorderRadius.circular(OrreryRadius.pill),
        border: Border.all(color: colors.outline),
        boxShadow: OrreryElevation.nav(context),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _PillItem(
              destination: home,
              selected: currentIndex == home.branchIndex,
              onTap: () => onSelect(home.branchIndex),
            ),
          ),
          Expanded(
            child: _PillItem(
              destination: finance,
              selected: currentIndex == finance.branchIndex,
              onTap: () => onSelect(finance.branchIndex),
            ),
          ),
          SizedBox(
            width: 62,
            child: Center(
              child: KeyedSubtree(
                key: const Key('nav-quick-add'),
                child: OrreryRotatingPressable(
                  onTap: onQuickAdd,
                  semanticLabel: l10n.navQuickAdd,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.brand,
                      shape: BoxShape.circle,
                      boxShadow: OrreryElevation.card(context),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: colors.onBrand,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _PillItem(
              destination: agenda,
              selected: currentIndex == agenda.branchIndex,
              onTap: () => onSelect(agenda.branchIndex),
            ),
          ),
          Expanded(
            child: _PillItem(
              destination: ori,
              selected: currentIndex == ori.branchIndex,
              onTap: () => onSelect(ori.branchIndex),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: OrreryPressable(
        key: ValueKey<String>(destination.keyName),
        onTap: onTap,
        semanticLabel: destination.label,
        child: Center(
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.nav),
            curve: OrreryMotion.curve(context),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? colors.tint : Colors.transparent,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 22,
                  color: selected ? colors.brand : colors.muted,
                ),
                const SizedBox(height: 2),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.0,
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrreryTypography.navLabel(
                      selected ? colors.brand : colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavRail extends StatelessWidget {
  const _NavRail({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.onQuickAdd,
  });

  final List<_Destination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    return Container(
      width: 88,
      decoration: BoxDecoration(
        color: colors.navSurface,
        border: Border(right: BorderSide(color: colors.outline)),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _RailItem(
                      destination: destinations[0],
                      selected: currentIndex == 0,
                      onTap: () => onSelect(0),
                    ),
                    _RailItem(
                      destination: destinations[1],
                      selected: currentIndex == 1,
                      onTap: () => onSelect(1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: KeyedSubtree(
                        key: const Key('nav-quick-add'),
                        child: OrreryRotatingPressable(
                          onTap: onQuickAdd,
                          semanticLabel: l10n.navQuickAdd,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: colors.brand,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: colors.onBrand,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _RailItem(
                      destination: destinations[2],
                      selected: currentIndex == 2,
                      onTap: () => onSelect(2),
                    ),
                    _RailItem(
                      destination: destinations[3],
                      selected: currentIndex == 3,
                      onTap: () => onSelect(3),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.label,
        excludeSemantics: true,
        child: OrreryPressable(
          key: ValueKey<String>('${destination.keyName}-rail'),
          onTap: onTap,
          semanticLabel: destination.label,
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.nav),
            curve: OrreryMotion.curve(context),
            width: 68,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: selected ? colors.tint : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 22,
                  color: selected ? colors.brand : colors.muted,
                ),
                const SizedBox(height: 3),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrreryTypography.navLabel(
                      selected ? colors.brand : colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
