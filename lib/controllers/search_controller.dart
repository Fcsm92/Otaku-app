// search_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchState {
  final String query;
  final String type;
  final Set<String> selectedGenres;
  final bool isLoading;
  final List<dynamic> results;

  SearchState({
    this.query = '',
    this.type = 'Anime',
    this.selectedGenres = const {},
    this.isLoading = false,
    this.results = const [],
  });

  SearchState copyWith({
    String? query,
    String? type,
    Set<String>? selectedGenres,
    bool? isLoading,
    List<dynamic>? results,
  }) {
    return SearchState(
      query: query ?? this.query,
      type: type ?? this.type,
      selectedGenres: selectedGenres ?? this.selectedGenres,
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
    );
  }
}

class SearchController extends StateNotifier<SearchState> {
  SearchController() : super(SearchState());
  DateTime? _lastSearchAt;

  void setQuery(String query) {
    state = state.copyWith(query: query);
    _debouncedSearch();
  }

  void setType(String type) {
    state = state.copyWith(type: type);
    _debouncedSearch(force: true);
  }

  void toggleGenre(String genre) {
    final newGenres = Set<String>.from(state.selectedGenres);
    if (newGenres.contains(genre)) {
      newGenres.remove(genre);
    } else {
      newGenres.add(genre);
    }
    state = state.copyWith(selectedGenres: newGenres);
  }

  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void setResults(List<dynamic> results) {
    state = state.copyWith(results: results);
  }

  void _debouncedSearch({bool force = false}) {
    const debounce = Duration(milliseconds: 450);
    final now = DateTime.now();
    if (!force &&
        _lastSearchAt != null &&
        now.difference(_lastSearchAt!) < debounce) {
      return;
    }
    _lastSearchAt = now;
  }
}

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>((ref) {
      return SearchController();
    });
