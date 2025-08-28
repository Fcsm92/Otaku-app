// lib/controllers/home_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeController extends StateNotifier<HomeState> {
  final PageController pageController;

  HomeController()
    : pageController = PageController(),
      super(HomeState(tabIndex: 0, animeSeriesFilter: 0, mangaBooksFilter: 0));

  void goToTab(int index) {
    state = state.copyWith(tabIndex: index);
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void setAnimeSeriesFilter(int filter) {
    state = state.copyWith(animeSeriesFilter: filter);
  }

  void setMangaBooksFilter(int filter) {
    state = state.copyWith(mangaBooksFilter: filter);
  }

  @override
  void dispose() {
    pageController.dispose();
  }
}

class HomeState {
  final int tabIndex;
  final int animeSeriesFilter;
  final int mangaBooksFilter;

  HomeState({
    required this.tabIndex,
    required this.animeSeriesFilter,
    required this.mangaBooksFilter,
  });

  HomeState copyWith({
    int? tabIndex,
    int? animeSeriesFilter,
    int? mangaBooksFilter,
  }) {
    return HomeState(
      tabIndex: tabIndex ?? this.tabIndex,
      animeSeriesFilter: animeSeriesFilter ?? this.animeSeriesFilter,
      mangaBooksFilter: mangaBooksFilter ?? this.mangaBooksFilter,
    );
  }
}
