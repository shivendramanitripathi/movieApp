import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import '../../viewmodels/movie_details_viewmodel.dart';
import '../../viewmodels/bookmarks_viewmodel.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_strings.dart';
import 'package:intl/intl.dart';

class MovieDetailsPage extends StatefulWidget {
  final int movieId;

  const MovieDetailsPage({super.key, required this.movieId});

  @override
  State<MovieDetailsPage> createState() => _MovieDetailsPageState();
}

class _MovieDetailsPageState extends State<MovieDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieDetailsViewModel>().loadMovieDetails(widget.movieId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MovieDetailsViewModel>(
        builder: (context, viewModel, child) {
          return _buildContent(viewModel);
        },
      ),
    );
  }

  Widget _buildContent(MovieDetailsViewModel viewModel) {
    switch (viewModel.state) {
      case MovieDetailsState.loading:
        return const Center(child: CircularProgressIndicator());
      case MovieDetailsState.loaded:
        final movie = viewModel.movieDetails!;
        return Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: movie.backdropPath != null
                        ? CachedNetworkImage(
                            imageUrl:
                                '${ApiConstants.originalImageBaseUrl}${movie.backdropPath}',
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: Colors.grey[300]),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.error),
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.movie, size: 64),
                          ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () {
                        Share.share(viewModel.getShareText());
                      },
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (movie.tagline != null &&
                            movie.tagline!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            movie.tagline!,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _buildInfoRow(movie),
                        const SizedBox(height: 16),
                        if (movie.genres.isNotEmpty) _buildGenres(movie),
                        const SizedBox(height: 24),
                        Text(
                          AppStrings.overview,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.overview,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Floating Bookmark Button at bottom right
            Positioned(
              bottom: 24,
              right: 24,
              child: FloatingActionButton(
                heroTag: 'bookmark_fab',
                onPressed: () async {
                  await viewModel.toggleBookmark();
                  // Update bookmarks list if we're coming from bookmarks
                  if (context.mounted) {
                    context.read<BookmarksViewModel>().loadBookmarkedMovies();
                  }
                },
                backgroundColor: movie.isBookmarked
                    ? Colors.amber
                    : Colors.grey[300],
                child: Icon(
                  movie.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: movie.isBookmarked ? Colors.white : Colors.grey[700],
                ),
              ),
            ),
          ],
        );
      case MovieDetailsState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  viewModel.error ?? AppStrings.errorLoadingDetails,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<MovieDetailsViewModel>().loadMovieDetails(
                      widget.movieId,
                    );
                  },
                  child: const Text(AppStrings.tryAgain),
                ),
              ],
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInfoRow(movie) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.amber,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.star, size: 16, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                movie.voteAverage.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        if (movie.releaseDate != null && movie.releaseDate!.isNotEmpty)
          Text(
            _formatDate(movie.releaseDate!),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        const SizedBox(width: 16),
        if (movie.runtime > 0)
          Text(
            '${movie.runtime} min',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
      ],
    );
  }

  Widget _buildGenres(movie) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: movie.genres.map<Widget>((genre) {
        return Chip(
          label: Text(
            genre.name,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Colors.grey[200],
        );
      }).toList(),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
