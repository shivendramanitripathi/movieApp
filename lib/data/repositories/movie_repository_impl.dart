import '../../core/utils/result.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/local/database/app_database.dart';
import '../datasources/local/entities/movie_entity.dart';
import '../datasources/remote/movie_api_service.dart';
import '../models/movie_details_dto.dart';
import '../models/movie_dto.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieApiService _apiService;
  final AppDatabase _database;

  static const int _cacheValidityDuration = 3600000; // 1 hour in milliseconds

  MovieRepositoryImpl(this._apiService, this._database);

  @override
  Future<Result<List<Movie>>> getTrendingMovies({
    bool forceRefresh = false,
  }) async {
    List<MovieEntity> cachedMovies = [];
    try {
      cachedMovies = await _database.movieDao.getMoviesByCategory('trending');

      if (!forceRefresh && cachedMovies.isNotEmpty) {
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - cachedMovies.first.timestamp < _cacheValidityDuration) {
          return Success(_mapEntitiesToMovies(cachedMovies));
        }
      }
    } catch (_) {
      // If cache read fails, continue to API
    }

    // Try to fetch from API
    try {
      final response = await _apiService.getTrendingMovies(1);
      final movies = _mapDtosToEntities(response.results, 'trending');

      // Save to database
      await _database.movieDao.deleteMoviesByCategory('trending');
      await _database.movieDao.insertMovies(movies);

      return Success(_mapEntitiesToMovies(movies));
    } catch (e) {
      // If API fails, return cached data if available (even if expired)
      if (cachedMovies.isNotEmpty) {
        return Success(_mapEntitiesToMovies(cachedMovies));
      }

      return Failure('Failed to load trending movies: ${e.toString()}');
    }
  }

  @override
  Future<Result<List<Movie>>> getNowPlayingMovies({
    bool forceRefresh = false,
  }) async {
    // First, try to get cached data
    List<MovieEntity> cachedMovies = [];
    try {
      cachedMovies = await _database.movieDao.getMoviesByCategory(
        'now_playing',
      );

      // If not force refresh and cache is valid, return immediately
      if (!forceRefresh && cachedMovies.isNotEmpty) {
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - cachedMovies.first.timestamp < _cacheValidityDuration) {
          return Success(_mapEntitiesToMovies(cachedMovies));
        }
      }
    } catch (_) {
      // If cache read fails, continue to API
    }

    // Try to fetch from API
    try {
      final response = await _apiService.getNowPlayingMovies(1);
      final movies = _mapDtosToEntities(response.results, 'now_playing');

      await _database.movieDao.deleteMoviesByCategory('now_playing');
      await _database.movieDao.insertMovies(movies);

      return Success(_mapEntitiesToMovies(movies));
    } catch (e) {
      // If API fails, return cached data if available (even if expired)
      if (cachedMovies.isNotEmpty) {
        return Success(_mapEntitiesToMovies(cachedMovies));
      }

      return Failure('Failed to load now playing movies: ${e.toString()}');
    }
  }

  @override
  Future<Result<List<Movie>>> searchMovies(String query) async {
    try {
      final response = await _apiService.searchMovies(query, 1);
      final movies = _mapDtosToEntities(response.results, 'search');

      return Success(_mapEntitiesToMovies(movies));
    } catch (e) {
      return Failure('Failed to search movies: ${e.toString()}');
    }
  }

  @override
  Future<Result<MovieDetails>> getMovieDetails(int movieId) async {
    try {
      final details = await _apiService.getMovieDetails(movieId);
      final isBookmarked = await isMovieBookmarked(movieId);

      return Success(_mapDetailsToEntity(details, isBookmarked));
    } catch (e) {
      return Failure('Failed to load movie details: ${e.toString()}');
    }
  }

  @override
  Future<Result<List<Movie>>> getBookmarkedMovies() async {
    try {
      final bookmarkedMovies = await _database.movieDao.getBookmarkedMovies();
      return Success(_mapEntitiesToMovies(bookmarkedMovies));
    } catch (e) {
      return Failure('Failed to load bookmarked movies: ${e.toString()}');
    }
  }

  @override
  Future<Result<bool>> toggleBookmark(int movieId) async {
    try {
      final movie = await _database.movieDao.getMovieById(movieId);

      if (movie != null) {
        final updatedMovie = movie.copyWith(isBookmarked: !movie.isBookmarked);
        await _database.movieDao.updateMovie(updatedMovie);
        return Success(updatedMovie.isBookmarked);
      } else {
        // Movie not in database, fetch and add as bookmarked
        final detailsResult = await getMovieDetails(movieId);
        if (detailsResult is Success<MovieDetails>) {
          final details = detailsResult.data;
          final entity = MovieEntity(
            id: details.id,
            title: details.title,
            posterPath: details.posterPath,
            backdropPath: details.backdropPath,
            overview: details.overview,
            releaseDate: details.releaseDate,
            voteAverage: details.voteAverage,
            voteCount: details.voteCount,
            isBookmarked: true,
            category: 'bookmarked',
            timestamp: DateTime.now().millisecondsSinceEpoch,
          );
          await _database.movieDao.insertMovie(entity);
          return const Success(true);
        }
        return const Failure('Failed to bookmark movie');
      }
    } catch (e) {
      return Failure('Failed to toggle bookmark: ${e.toString()}');
    }
  }

  @override
  Future<bool> isMovieBookmarked(int movieId) async {
    try {
      final movie = await _database.movieDao.getMovieById(movieId);
      return movie?.isBookmarked ?? false;
    } catch (e) {
      return false;
    }
  }

  // Mapping helper methods
  List<MovieEntity> _mapDtosToEntities(List<MovieDto> dtos, String category) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return dtos
        .map(
          (dto) => MovieEntity(
            id: dto.id,
            title: dto.title,
            posterPath: dto.posterPath,
            backdropPath: dto.backdropPath,
            overview: dto.overview,
            releaseDate: dto.releaseDate,
            voteAverage: dto.voteAverage,
            voteCount: dto.voteCount,
            category: category,
            timestamp: timestamp,
          ),
        )
        .toList();
  }

  List<Movie> _mapEntitiesToMovies(List<MovieEntity> entities) {
    return entities
        .map(
          (entity) => Movie(
            id: entity.id,
            title: entity.title,
            posterPath: entity.posterPath,
            backdropPath: entity.backdropPath,
            overview: entity.overview,
            releaseDate: entity.releaseDate,
            voteAverage: entity.voteAverage,
            voteCount: entity.voteCount,
            isBookmarked: entity.isBookmarked,
          ),
        )
        .toList();
  }

  MovieDetails _mapDetailsToEntity(MovieDetailsDto dto, bool isBookmarked) {
    return MovieDetails(
      id: dto.id,
      title: dto.title,
      posterPath: dto.posterPath,
      backdropPath: dto.backdropPath,
      overview: dto.overview,
      releaseDate: dto.releaseDate,
      voteAverage: dto.voteAverage,
      voteCount: dto.voteCount,
      runtime: dto.runtime,
      status: dto.status,
      tagline: dto.tagline,
      genres: dto.genres.map((g) => Genre(id: g.id, name: g.name)).toList(),
      isBookmarked: isBookmarked,
    );
  }
}
