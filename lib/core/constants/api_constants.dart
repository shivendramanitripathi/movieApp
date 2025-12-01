class ApiConstants {
  static const String apiKey = '8265bd1679663a7ea12ac168da84d2e8';
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String originalImageBaseUrl =
      'https://image.tmdb.org/t/p/original';

  static const String trendingMovies = '/trending/movie/week';
  static const String nowPlayingMovies = '/movie/now_playing';
  static const String searchMovies = '/search/movie';
  static const String movieDetails = '/movie/{movie_id}';

  // Deep Link
  static const String deepLinkScheme = 'movieapp';
  static const String deepLinkHost = 'movie';
}
