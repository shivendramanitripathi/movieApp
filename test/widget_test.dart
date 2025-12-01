// This is a basic Flutter widget test.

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
  });
}
