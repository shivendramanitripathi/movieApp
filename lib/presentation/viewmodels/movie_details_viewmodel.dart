import 'package:flutter/material.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../core/utils/result.dart';

enum MovieDetailsState { initial, loading, loaded, error }

class MovieDetailsViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  MovieDetailsViewModel(this._repository);

  MovieDetailsState _state = MovieDetailsState.initial;
  MovieDetails? _movieDetails;
  String? _error;
  bool _isTogglingBookmark = false;

  // Getters
  MovieDetailsState get state => _state;
  MovieDetails? get movieDetails => _movieDetails;
  String? get error => _error;
  bool get isTogglingBookmark => _isTogglingBookmark;

  /// Load movie details
  Future<void> loadMovieDetails(int movieId) async {
    _state = MovieDetailsState.loading;
    _error = null;
    notifyListeners();

    final result = await _repository.getMovieDetails(movieId);

    switch (result) {
      case Success<MovieDetails>():
        _movieDetails = result.data;
        _state = MovieDetailsState.loaded;
      case Failure<MovieDetails>():
        // Simplify error message for user
        String errorMsg = result.message;
        if (errorMsg.contains('SocketException') ||
            errorMsg.contains('Connection') ||
            errorMsg.contains('TimeoutException')) {
          errorMsg =
              'Unable to connect. Please check your internet connection and try again.';
        } else if (errorMsg.contains('Failed host lookup')) {
          errorMsg =
              'Cannot reach the movie database. Please check your internet connection.';
        }
        _error = errorMsg;
        _state = MovieDetailsState.error;
    }

    notifyListeners();
  }

  /// Toggle bookmark status
  Future<void> toggleBookmark() async {
    if (_movieDetails == null || _isTogglingBookmark) return;

    _isTogglingBookmark = true;
    notifyListeners();

    final result = await _repository.toggleBookmark(_movieDetails!.id);

    switch (result) {
      case Success<bool>():
        _movieDetails = _movieDetails!.copyWith(isBookmarked: result.data);
      case Failure<bool>():
        // Handle error silently or show a snackbar
        break;
    }

    _isTogglingBookmark = false;
    notifyListeners();
  }

  /// Get share text for the movie
  String getShareText() {
    if (_movieDetails == null) return '';
    return 'Check out ${_movieDetails!.title}!\nmovieapp://movie/${_movieDetails!.id}';
  }
}
