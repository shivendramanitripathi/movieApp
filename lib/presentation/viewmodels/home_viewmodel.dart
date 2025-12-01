import 'package:flutter/material.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../../core/utils/result.dart';

enum HomeMovieState { initial, loading, loaded, error }

class HomeViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  HomeViewModel(this._repository);

  HomeMovieState _trendingState = HomeMovieState.initial;
  HomeMovieState _nowPlayingState = HomeMovieState.initial;

  List<Movie> _trendingMovies = [];
  List<Movie> _nowPlayingMovies = [];

  String? _trendingError;
  String? _nowPlayingError;

  // Getters
  HomeMovieState get trendingState => _trendingState;
  HomeMovieState get nowPlayingState => _nowPlayingState;
  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  String? get trendingError => _trendingError;
  String? get nowPlayingError => _nowPlayingError;

  /// Load both trending and now playing movies
  Future<void> loadMovies({bool forceRefresh = false}) async {
    await Future.wait([
      loadTrendingMovies(forceRefresh: forceRefresh),
      loadNowPlayingMovies(forceRefresh: forceRefresh),
    ]);
  }

  /// Load trending movies
  Future<void> loadTrendingMovies({bool forceRefresh = false}) async {
    _trendingState = HomeMovieState.loading;
    _trendingError = null;
    notifyListeners();

    final result = await _repository.getTrendingMovies(
      forceRefresh: forceRefresh,
    );

    switch (result) {
      case Success<List<Movie>>():
        _trendingMovies = result.data;
        _trendingState = HomeMovieState.loaded;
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
        _trendingError = errorMsg;
        _trendingState = HomeMovieState.error;
    }

    notifyListeners();
  }

  /// Load now playing movies
  Future<void> loadNowPlayingMovies({bool forceRefresh = false}) async {
    _nowPlayingState = HomeMovieState.loading;
    _nowPlayingError = null;
    notifyListeners();

    final result = await _repository.getNowPlayingMovies(
      forceRefresh: forceRefresh,
    );

    switch (result) {
      case Success<List<Movie>>():
        _nowPlayingMovies = result.data;
        _nowPlayingState = HomeMovieState.loaded;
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
        _nowPlayingError = errorMsg;
        _nowPlayingState = HomeMovieState.error;
    }

    notifyListeners();
  }

  /// Refresh all movies
  Future<void> refresh() async {
    await loadMovies(forceRefresh: true);
  }
}
