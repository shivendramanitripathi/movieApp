import '../../core/utils/result.dart';
import '../entities/movie.dart';
import '../entities/movie_details.dart';

/// Abstract repository interface following Repository Pattern
/// Defines the contract for movie data operations
abstract class MovieRepository {
  /// Get trending movies
  Future<Result<List<Movie>>> getTrendingMovies({bool forceRefresh = false});

  /// Get now playing movies
  Future<Result<List<Movie>>> getNowPlayingMovies({bool forceRefresh = false});

  /// Search for movies
  Future<Result<List<Movie>>> searchMovies(String query);

  /// Get movie details
  Future<Result<MovieDetails>> getMovieDetails(int movieId);

  /// Get bookmarked movies
  Future<Result<List<Movie>>> getBookmarkedMovies();

  /// Toggle bookmark status
  Future<Result<bool>> toggleBookmark(int movieId);

  /// Check if movie is bookmarked
  Future<bool> isMovieBookmarked(int movieId);
}
