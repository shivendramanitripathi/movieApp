import 'package:floor/floor.dart';
import '../entities/movie_entity.dart';

@dao
abstract class MovieDao {
  @Query(
    'SELECT * FROM movies WHERE category = :category ORDER BY timestamp DESC',
  )
  Future<List<MovieEntity>> getMoviesByCategory(String category);

  @Query('SELECT * FROM movies WHERE id = :id LIMIT 1')
  Future<MovieEntity?> getMovieById(int id);

  @Query('SELECT * FROM movies WHERE isBookmarked = 1 ORDER BY timestamp DESC')
  Future<List<MovieEntity>> getBookmarkedMovies();

  @Query(
    'SELECT * FROM movies WHERE title LIKE :query AND category = :category',
  )
  Future<List<MovieEntity>> searchMovies(String query, String category);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertMovie(MovieEntity movie);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertMovies(List<MovieEntity> movies);

  @Update()
  Future<void> updateMovie(MovieEntity movie);

  @Query('DELETE FROM movies WHERE category = :category')
  Future<void> deleteMoviesByCategory(String category);

  @delete
  Future<void> deleteMovie(MovieEntity movie);

  @Query('DELETE FROM movies WHERE isBookmarked = 0 AND timestamp < :timestamp')
  Future<void> deleteOldCachedMovies(int timestamp);
}
