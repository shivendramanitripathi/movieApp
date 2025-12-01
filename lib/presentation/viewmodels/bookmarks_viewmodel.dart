import 'package:flutter/material.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../core/utils/result.dart';

enum BookmarksState { initial, loading, loaded, empty, error }

class BookmarksViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  BookmarksViewModel(this._repository);

  BookmarksState _state = BookmarksState.initial;
  List<Movie> _bookmarkedMovies = [];
  String? _error;

  BookmarksState get state => _state;
  List<Movie> get bookmarkedMovies => _bookmarkedMovies;
  String? get error => _error;

  Future<void> loadBookmarkedMovies() async {
    _state = BookmarksState.loading;
    _error = null;
    notifyListeners();

    final result = await _repository.getBookmarkedMovies();

    switch (result) {
      case Success<List<Movie>>():
        _bookmarkedMovies = result.data;
        _state = _bookmarkedMovies.isEmpty
            ? BookmarksState.empty
            : BookmarksState.loaded;
      case Failure<List<Movie>>():
        _error = result.message;
        _state = BookmarksState.error;
    }

    notifyListeners();
  }

  Future<void> removeBookmark(int movieId) async {
    await _repository.toggleBookmark(movieId);
    await loadBookmarkedMovies();
  }

  Future<void> refresh() async {
    await loadBookmarkedMovies();
  }
}
