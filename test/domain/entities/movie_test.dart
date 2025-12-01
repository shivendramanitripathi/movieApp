import 'package:flutter_test/flutter_test.dart';
import 'package:movie_application/domain/entities/movie.dart';

void main() {
  group('Movie Entity Tests', () {
    test('Movie should be created correctly', () {
      const movie = Movie(
        id: 1,
        title: 'Test Movie',
        overview: 'This is a test movie',
        voteAverage: 8.5,
        voteCount: 100,
      );

      expect(movie.id, 1);
      expect(movie.title, 'Test Movie');
      expect(movie.voteAverage, 8.5);
      expect(movie.isBookmarked, false);
    });

    test('Movie copyWith should work correctly', () {
      const movie = Movie(
        id: 1,
        title: 'Test Movie',
        overview: 'This is a test movie',
        voteAverage: 8.5,
        voteCount: 100,
      );

      final updatedMovie = movie.copyWith(isBookmarked: true);

      expect(updatedMovie.id, 1);
      expect(updatedMovie.title, 'Test Movie');
      expect(updatedMovie.isBookmarked, true);
    });

    test('Movies with same properties should be equal', () {
      const movie1 = Movie(
        id: 1,
        title: 'Test Movie',
        overview: 'This is a test movie',
        voteAverage: 8.5,
        voteCount: 100,
      );

      const movie2 = Movie(
        id: 1,
        title: 'Test Movie',
        overview: 'This is a test movie',
        voteAverage: 8.5,
        voteCount: 100,
      );

      expect(movie1, equals(movie2));
    });
  });
}
