import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../viewmodels/bookmarks_viewmodel.dart';
import '../../widgets/movie_card.dart';
import '../movie_details/movie_details_page.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookmarksViewModel>().loadBookmarkedMovies();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bookmarks',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<BookmarksViewModel>().refresh(),
        child: Consumer<BookmarksViewModel>(
          builder: (context, viewModel, child) {
            return _buildContent(viewModel);
          },
        ),
      ),
    );
  }

  Widget _buildContent(BookmarksViewModel viewModel) {
    switch (viewModel.state) {
      case BookmarksState.loading:
        return const Center(child: CircularProgressIndicator());
      case BookmarksState.loaded:
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: viewModel.bookmarkedMovies.length,
          itemBuilder: (context, index) {
            return MovieCard(
              movie: viewModel.bookmarkedMovies[index],
              onTap: () =>
                  _navigateToDetails(viewModel.bookmarkedMovies[index].id),
            );
          },
        );
      case BookmarksState.empty:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bookmark_border, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                AppStrings.noBookmarksYet,
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            ],
          ),
        );
      case BookmarksState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  viewModel.error ?? AppStrings.errorLoadingMovies,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      context.read<BookmarksViewModel>().loadBookmarkedMovies(),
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

  void _navigateToDetails(int movieId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailsPage(movieId: movieId),
      ),
    ).then((_) {
      context.read<BookmarksViewModel>().loadBookmarkedMovies();
    });
  }
}
