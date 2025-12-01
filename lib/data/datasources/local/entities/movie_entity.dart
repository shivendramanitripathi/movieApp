import 'package:floor/floor.dart';

@Entity(tableName: 'movies')
class MovieEntity {
  @PrimaryKey()
  final int id;

  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final bool isBookmarked;
  final String category; 
  final int timestamp; // For caching

  MovieEntity({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    required this.overview,
    this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    this.isBookmarked = false,
    required this.category,
    required this.timestamp,
  });

  MovieEntity copyWith({
    int? id,
    String? title,
    String? posterPath,
    String? backdropPath,
    String? overview,
    String? releaseDate,
    double? voteAverage,
    int? voteCount,
    bool? isBookmarked,
    String? category,
    int? timestamp,
  }) {
    return MovieEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      overview: overview ?? this.overview,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
