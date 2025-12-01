import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'data/datasources/local/database/app_database.dart';
import 'data/datasources/remote/movie_api_service.dart';
import 'data/repositories/movie_repository_impl.dart';
import 'domain/repositories/movie_repository.dart';
import 'presentation/pages/bookmarks/bookmarks_page.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/movie_details/movie_details_page.dart';
import 'presentation/pages/search/search_page.dart';
import 'presentation/viewmodels/bookmarks_viewmodel.dart';
import 'presentation/viewmodels/home_viewmodel.dart';
import 'presentation/viewmodels/movie_details_viewmodel.dart';
import 'presentation/viewmodels/search_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build();
  final dio = DioClient.createDio();
  final apiService = MovieApiService(dio);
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
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    }, onError: (err) {});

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
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF1F1D2B),
          scaffoldBackgroundColor: const Color(0xFF1F1D2B),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFF8700),
            secondary: Color(0xFFFE6D8E),
            surface: Color(0xFF252836),
            background: Color(0xFF1F1D2B),
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Color(0xFF1F1D2B),
            centerTitle: true,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF252836),
            selectedItemColor: Color(0xFFFF8700),
            unselectedItemColor: Color(0xFF67686D),
            type: BottomNavigationBarType.fixed,
            elevation: 8,
          ),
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
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF252836),
          selectedItemColor: const Color(0xFFFF8700),
          unselectedItemColor: const Color(0xFF67686D),
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded, size: 28),
              activeIcon: Icon(Icons.home_rounded, size: 32),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded, size: 28),
              activeIcon: Icon(Icons.search_rounded, size: 32),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_rounded, size: 28),
              activeIcon: Icon(Icons.bookmark_rounded, size: 32),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }
}
