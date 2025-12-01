// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  MovieDao? _movieDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `movies` (`id` INTEGER NOT NULL, `title` TEXT NOT NULL, `posterPath` TEXT, `backdropPath` TEXT, `overview` TEXT NOT NULL, `releaseDate` TEXT, `voteAverage` REAL NOT NULL, `voteCount` INTEGER NOT NULL, `isBookmarked` INTEGER NOT NULL, `category` TEXT NOT NULL, `timestamp` INTEGER NOT NULL, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  MovieDao get movieDao {
    return _movieDaoInstance ??= _$MovieDao(database, changeListener);
  }
}

class _$MovieDao extends MovieDao {
  _$MovieDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _movieEntityInsertionAdapter = InsertionAdapter(
            database,
            'movies',
            (MovieEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'posterPath': item.posterPath,
                  'backdropPath': item.backdropPath,
                  'overview': item.overview,
                  'releaseDate': item.releaseDate,
                  'voteAverage': item.voteAverage,
                  'voteCount': item.voteCount,
                  'isBookmarked': item.isBookmarked ? 1 : 0,
                  'category': item.category,
                  'timestamp': item.timestamp
                }),
        _movieEntityUpdateAdapter = UpdateAdapter(
            database,
            'movies',
            ['id'],
            (MovieEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'posterPath': item.posterPath,
                  'backdropPath': item.backdropPath,
                  'overview': item.overview,
                  'releaseDate': item.releaseDate,
                  'voteAverage': item.voteAverage,
                  'voteCount': item.voteCount,
                  'isBookmarked': item.isBookmarked ? 1 : 0,
                  'category': item.category,
                  'timestamp': item.timestamp
                }),
        _movieEntityDeletionAdapter = DeletionAdapter(
            database,
            'movies',
            ['id'],
            (MovieEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'posterPath': item.posterPath,
                  'backdropPath': item.backdropPath,
                  'overview': item.overview,
                  'releaseDate': item.releaseDate,
                  'voteAverage': item.voteAverage,
                  'voteCount': item.voteCount,
                  'isBookmarked': item.isBookmarked ? 1 : 0,
                  'category': item.category,
                  'timestamp': item.timestamp
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<MovieEntity> _movieEntityInsertionAdapter;

  final UpdateAdapter<MovieEntity> _movieEntityUpdateAdapter;

  final DeletionAdapter<MovieEntity> _movieEntityDeletionAdapter;

  @override
  Future<List<MovieEntity>> getMoviesByCategory(String category) async {
    return _queryAdapter.queryList(
        'SELECT * FROM movies WHERE category = ?1 ORDER BY timestamp DESC',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            overview: row['overview'] as String,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double,
            voteCount: row['voteCount'] as int,
            isBookmarked: (row['isBookmarked'] as int) != 0,
            category: row['category'] as String,
            timestamp: row['timestamp'] as int),
        arguments: [category]);
  }

  @override
  Future<MovieEntity?> getMovieById(int id) async {
    return _queryAdapter.query('SELECT * FROM movies WHERE id = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            overview: row['overview'] as String,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double,
            voteCount: row['voteCount'] as int,
            isBookmarked: (row['isBookmarked'] as int) != 0,
            category: row['category'] as String,
            timestamp: row['timestamp'] as int),
        arguments: [id]);
  }

  @override
  Future<List<MovieEntity>> getBookmarkedMovies() async {
    return _queryAdapter.queryList(
        'SELECT * FROM movies WHERE isBookmarked = 1 ORDER BY timestamp DESC',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            overview: row['overview'] as String,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double,
            voteCount: row['voteCount'] as int,
            isBookmarked: (row['isBookmarked'] as int) != 0,
            category: row['category'] as String,
            timestamp: row['timestamp'] as int));
  }

  @override
  Future<List<MovieEntity>> searchMovies(
    String query,
    String category,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM movies WHERE title LIKE ?1 AND category = ?2',
        mapper: (Map<String, Object?> row) => MovieEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            posterPath: row['posterPath'] as String?,
            backdropPath: row['backdropPath'] as String?,
            overview: row['overview'] as String,
            releaseDate: row['releaseDate'] as String?,
            voteAverage: row['voteAverage'] as double,
            voteCount: row['voteCount'] as int,
            isBookmarked: (row['isBookmarked'] as int) != 0,
            category: row['category'] as String,
            timestamp: row['timestamp'] as int),
        arguments: [query, category]);
  }

  @override
  Future<void> deleteMoviesByCategory(String category) async {
    await _queryAdapter.queryNoReturn('DELETE FROM movies WHERE category = ?1',
        arguments: [category]);
  }

  @override
  Future<void> deleteOldCachedMovies(int timestamp) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM movies WHERE isBookmarked = 0 AND timestamp < ?1',
        arguments: [timestamp]);
  }

  @override
  Future<void> insertMovie(MovieEntity movie) async {
    await _movieEntityInsertionAdapter.insert(
        movie, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertMovies(List<MovieEntity> movies) async {
    await _movieEntityInsertionAdapter.insertList(
        movies, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateMovie(MovieEntity movie) async {
    await _movieEntityUpdateAdapter.update(movie, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteMovie(MovieEntity movie) async {
    await _movieEntityDeletionAdapter.delete(movie);
  }
}
