import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'core/network/dio_client.dart';
import 'data/datasources/remote/movie_api_service.dart';
import 'data/datasources/local/database/app_database.dart';
import 'data/repositories/movie_repository_impl.dart';
import 'domain/repositories/movie_repository.dart';
import 'presentation/viewmodels/home_viewmodel.dart';
import 'presentation/viewmodels/movie_details_viewmodel.dart';
import 'presentation/viewmodels/search_viewmodel.dart';
import 'presentation/viewmodels/bookmarks_viewmodel.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/search/search_page.dart';
import 'presentation/pages/bookmarks/bookmarks_page.dart';
import 'presentation/pages/movie_details/movie_details_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build();

  // Initialize API service
  final dio = DioClient.createDio();
  final apiService = MovieApiService(dio);

  // Initialize repository
  final movieRepository = MovieRepositoryImpl(apiService, database);

  runApp(MyApp(movieRepository: movieRepository));
}

class MyApp extends StatefulWidget {
  final MovieRepository movieRepository;

  const MyApp({super.key, required this.movieRepository});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // Handle deep link when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        // Handle error
      },
    );

    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      // Handle error
    }
  }

  void _handleDeepLink(Uri uri) {
    // Expected format: movieapp://movie/{movieId}
    if (uri.scheme == 'movieapp' && uri.host == 'movie') {
      final segments = uri.pathSegments;
      if (segments.isNotEmpty) {
        final movieId = int.tryParse(segments[0]);
        if (movieId != null) {
          // Navigate to movie details
          _navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (context) => MovieDetailsPage(movieId: movieId),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(widget.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => MovieDetailsViewModel(widget.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchViewModel(widget.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => BookmarksViewModel(widget.movieRepository),
        ),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Movie Database',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const MainNavigationPage(),
      ),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [HomePage(), SearchPage(), BookmarksPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
        ],
      ),
    );
  }
}
