import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';

enum HomeSection {
  budget,
  agendaProgress,
  walletBalance,
  oriInsight,
  info,
  todayAgenda,
  recentTransactions,
}

const List<HomeSection> defaultHomeSections = <HomeSection>[
  HomeSection.budget,
  HomeSection.agendaProgress,
  HomeSection.walletBalance,
  HomeSection.oriInsight,
  HomeSection.info,
  HomeSection.todayAgenda,
  HomeSection.recentTransactions,
];

const String homeLayoutStorageKey = 'home_sections_v4';
const String homeHiddenStorageKey = 'home_hidden_v4';

class HomeLayoutState {
  const HomeLayoutState({required this.order, required this.hidden});

  final List<HomeSection> order;
  final Set<HomeSection> hidden;

  List<HomeSection> get visibleSections => <HomeSection>[
    for (final HomeSection section in order)
      if (!hidden.contains(section)) section,
  ];

  bool isHidden(HomeSection section) => hidden.contains(section);
}

final NotifierProvider<HomeLayoutController, HomeLayoutState>
homeLayoutProvider = NotifierProvider<HomeLayoutController, HomeLayoutState>(
  HomeLayoutController.new,
);

class HomeLayoutController extends Notifier<HomeLayoutState> {
  @override
  HomeLayoutState build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final List<String>? saved = prefs.getStringList(homeLayoutStorageKey);
    final List<HomeSection> result = <HomeSection>[];
    if (saved != null && saved.isNotEmpty) {
      for (final String name in saved) {
        for (final HomeSection section in HomeSection.values) {
          if (section.name == name && !result.contains(section)) {
            result.add(section);
          }
        }
      }
    }
    if (result.isEmpty) result.addAll(defaultHomeSections);
    // New sections added by an app update appear at their default position.
    for (final HomeSection section in defaultHomeSections) {
      if (!result.contains(section)) result.add(section);
    }
    final Set<HomeSection> hidden = <HomeSection>{};
    final List<String>? hiddenRaw = prefs.getStringList(homeHiddenStorageKey);
    if (hiddenRaw != null) {
      for (final String name in hiddenRaw) {
        for (final HomeSection section in HomeSection.values) {
          if (section.name == name) hidden.add(section);
        }
      }
    }
    return HomeLayoutState(
      order: List<HomeSection>.unmodifiable(result),
      hidden: Set<HomeSection>.unmodifiable(hidden),
    );
  }

  void reorder(int oldIndex, int newIndex) {
    final List<HomeSection> next = List<HomeSection>.of(state.order);
    int target = newIndex;
    if (target > oldIndex) target -= 1;
    if (oldIndex < 0 ||
        oldIndex >= next.length ||
        target < 0 ||
        target >= next.length) {
      return;
    }
    final HomeSection moved = next.removeAt(oldIndex);
    next.insert(target, moved);
    _commitOrder(List<HomeSection>.unmodifiable(next));
  }

  /// Moves a section where [newIndex] is already adjusted for the removed
  /// item, matching [ReorderableListView.onReorderItem].
  void move(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= state.order.length ||
        newIndex < 0 ||
        newIndex >= state.order.length ||
        oldIndex == newIndex) {
      return;
    }
    final List<HomeSection> next = List<HomeSection>.of(state.order);
    final HomeSection moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    _commitOrder(List<HomeSection>.unmodifiable(next));
  }

  void toggleHidden(HomeSection section) {
    final Set<HomeSection> next = Set<HomeSection>.of(state.hidden);
    if (!next.remove(section)) next.add(section);
    state = HomeLayoutState(
      order: state.order,
      hidden: Set<HomeSection>.unmodifiable(next),
    );
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      prefs.setStringList(
        homeHiddenStorageKey,
        next.map((HomeSection s) => s.name).toList()..sort(),
      ),
    );
  }

  void reset() {
    state = HomeLayoutState(
      order: defaultHomeSections,
      hidden: const <HomeSection>{},
    );
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      prefs.setStringList(
        homeLayoutStorageKey,
        defaultHomeSections.map((HomeSection s) => s.name).toList(),
      ),
    );
    unawaited(prefs.setStringList(homeHiddenStorageKey, <String>[]));
  }

  void _commitOrder(List<HomeSection> next) {
    state = HomeLayoutState(order: next, hidden: state.hidden);
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      prefs.setStringList(
        homeLayoutStorageKey,
        next.map((HomeSection s) => s.name).toList(),
      ),
    );
  }
}
