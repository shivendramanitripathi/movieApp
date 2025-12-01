import 'package:flutter/material.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../core/utils/result.dart';
import '../../core/utils/debouncer.dart';

enum SearchState { initial, loading, loaded, empty, error }

class SearchViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  final Debouncer _debouncer;

  SearchViewModel(this._repository)
    : _debouncer = Debouncer(delay: const Duration(milliseconds: 500));

  SearchState _state = SearchState.initial;
  List<Movie> _searchResults = [];
  String? _error;
  String _query = '';

  // Getters
  SearchState get state => _state;
  List<Movie> get searchResults => _searchResults;
  String? get error => _error;
  String get query => _query;

  /// Search movies with debouncing
  void searchMovies(String query) {
    _query = query.trim();

    if (_query.isEmpty) {
      _state = SearchState.initial;
      _searchResults = [];
      _error = null;
      notifyListeners();
      return;
    }

    _state = SearchState.loading;
    notifyListeners();

    // Debounce the search
    _debouncer.call(() => _performSearch());
  }

  /// Perform the actual search
  Future<void> _performSearch() async {
    if (_query.isEmpty) return;

    final result = await _repository.searchMovies(_query);

    switch (result) {
      case Success<List<Movie>>():
        _searchResults = result.data;
        _state = _searchResults.isEmpty
            ? SearchState.empty
            : SearchState.loaded;
      case Failure<List<Movie>>():
        // Simplify error message for user
        String errorMsg = result.message;
        if (errorMsg.contains('SocketException') ||
            errorMsg.contains('Connection') ||
            errorMsg.contains('TimeoutException')) {
          errorMsg =
              'Unable to connect. Please check your internet and try again.';
        } else if (errorMsg.contains('Failed host lookup')) {
          errorMsg =
              'Cannot reach server. Please check your internet connection.';
        }
        _error = errorMsg;
        _state = SearchState.error;
    }

    notifyListeners();
  }

  /// Clear search results
  void clearSearch() {
    _query = '';
    _searchResults = [];
    _state = SearchState.initial;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }
}
