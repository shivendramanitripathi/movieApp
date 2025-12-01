import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../models/movie_dto.dart';
import '../../models/movie_details_dto.dart';

part 'movie_api_service.g.dart';

@RestApi()
abstract class MovieApiService {
  factory MovieApiService(Dio dio, {String baseUrl}) = _MovieApiService;

  @GET('/trending/movie/week')
  Future<MovieListResponse> getTrendingMovies(@Query('page') int page);

  @GET('/movie/now_playing')
  Future<MovieListResponse> getNowPlayingMovies(@Query('page') int page);

  @GET('/search/movie')
  Future<MovieListResponse> searchMovies(
    @Query('query') String query,
    @Query('page') int page,
  );

  @GET('/movie/{movie_id}')
  Future<MovieDetailsDto> getMovieDetails(@Path('movie_id') int movieId);
}
