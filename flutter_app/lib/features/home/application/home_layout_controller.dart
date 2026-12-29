import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';

enum HomeSection {
  budget,
  agendaProgress,
  walletBalance,
  oriInsight,
  todayAgenda,
  recentTransactions,
}

const List<HomeSection> defaultHomeSections = <HomeSection>[
  HomeSection.budget,
  HomeSection.agendaProgress,
  HomeSection.walletBalance,
  HomeSection.oriInsight,
  HomeSection.todayAgenda,
  HomeSection.recentTransactions,
];

const String homeLayoutStorageKey = 'home_sections_v4';

final NotifierProvider<HomeLayoutController, List<HomeSection>>
homeLayoutProvider = NotifierProvider<HomeLayoutController, List<HomeSection>>(
  HomeLayoutController.new,
);

class HomeLayoutController extends Notifier<List<HomeSection>> {
  @override
  List<HomeSection> build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final List<String>? saved = prefs.getStringList(homeLayoutStorageKey);
    if (saved == null || saved.isEmpty) return defaultHomeSections;
    final List<HomeSection> result = <HomeSection>[];
    for (final String name in saved) {
      for (final HomeSection section in HomeSection.values) {
        if (section.name == name && !result.contains(section)) {
          result.add(section);
        }
      }
    }
    if (result.isEmpty) return defaultHomeSections;
    // New sections added by an app update appear at their default position.
    for (final HomeSection section in defaultHomeSections) {
      if (!result.contains(section)) result.add(section);
    }
    return List<HomeSection>.unmodifiable(result);
  }

  void reorder(int oldIndex, int newIndex) {
    final List<HomeSection> next = List<HomeSection>.of(state);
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
    _commit(List<HomeSection>.unmodifiable(next));
  }

  /// Moves a section where [newIndex] is already adjusted for the removed
  /// item, matching [ReorderableListView.onReorderItem].
  void move(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= state.length ||
        newIndex < 0 ||
        newIndex >= state.length ||
        oldIndex == newIndex) {
      return;
    }
    final List<HomeSection> next = List<HomeSection>.of(state);
    final HomeSection moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    _commit(List<HomeSection>.unmodifiable(next));
  }

  void reset() => _commit(defaultHomeSections);

  void _commit(List<HomeSection> next) {
    state = next;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      prefs.setStringList(
        homeLayoutStorageKey,
        next.map((HomeSection s) => s.name).toList(),
      ),
    );
  }
}
