import 'package:equatable/equatable.dart';

class MovieDetails extends Equatable {
  final int id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final int runtime;
  final String status;
  final String? tagline;
  final List<Genre> genres;
  final bool isBookmarked;

  const MovieDetails({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    required this.overview,
    this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    required this.runtime,
    required this.status,
    this.tagline,
    required this.genres,
    this.isBookmarked = false,
  });

  MovieDetails copyWith({
    int? id,
    String? title,
    String? posterPath,
    String? backdropPath,
    String? overview,
    String? releaseDate,
    double? voteAverage,
    int? voteCount,
    int? runtime,
    String? status,
    String? tagline,
    List<Genre>? genres,
    bool? isBookmarked,
  }) {
    return MovieDetails(
      id: id ?? this.id,
      title: title ?? this.title,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      overview: overview ?? this.overview,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      runtime: runtime ?? this.runtime,
      status: status ?? this.status,
      tagline: tagline ?? this.tagline,
      genres: genres ?? this.genres,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    posterPath,
    backdropPath,
    overview,
    releaseDate,
    voteAverage,
    voteCount,
    runtime,
    status,
    tagline,
    genres,
    isBookmarked,
  ];
}

class Genre extends Equatable {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
