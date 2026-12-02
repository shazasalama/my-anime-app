import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<Anime> animes = [];
  Set<String> favoriteIds = {};

  int offset = 0;
  bool isLoading = false;
  bool hasNext = true;
  bool hasLoadMoreError = false;

  String? errorMessage;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    debugPrint("Home: initState");

    _scrollController.addListener(_onScroll);

    _loadFavorites();
    _getData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final ids = await AuthService.instance.getFavorites();

    if (!mounted) return;

    setState(() {
      favoriteIds = ids.toSet();
    });
  }

  Future<void> _toggleFavorite(String animeId) async {
    try {
      if (favoriteIds.contains(animeId)) {
        await AuthService.instance.removeFavorite(animeId);
      } else {
        await AuthService.instance.addFavorite(animeId);
      }

      if (!mounted) return;

      setState(() {
        if (favoriteIds.contains(animeId)) {
          favoriteIds.remove(animeId);
        } else {
          favoriteIds.add(animeId);
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update favorites.'),
        ),
      );
    }
  }

  Future<void> _searchAnime(String value) async {
    if (isLoading) return;

    setState(() {
      searchQuery = value.trim();
      animes = [];
      offset = 0;
      hasNext = true;
      errorMessage = null;
      hasLoadMoreError = false;
    });

    await _getData();
  }

  Future<void> _clearSearch() async {
    _searchController.clear();

    setState(() {});

    await _searchAnime('');
  }

  Future<void> _getData({bool refresh = false}) async {
    if (isLoading) return;
    if (!hasNext && !refresh) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      hasLoadMoreError = false;

      if (refresh) {
        offset = 0;
        animes = [];
        hasNext = true;
      }
    });

    try {
      final result = searchQuery.isEmpty
          ? await AnimeService.getAllData(offset: offset)
          : await AnimeService.searchAnime(
              searchQuery,
              offset: offset,
            );

      if (!mounted) return;

      setState(() {
        if (refresh || offset == 0) {
          animes = result.animes;
        } else {
          animes.addAll(result.animes);
        }

        offset += result.animes.length;
        hasNext = result.hasNext;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      final message = e is ApiException
          ? e.message
          : 'No internet connection. Please check your connection and try again.';

      setState(() {
        isLoading = false;

        if (offset == 0 || refresh) {
          errorMessage = message;
        } else {
          hasLoadMoreError = true;
        }
      });

      if (offset > 0 && !refresh) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients || isLoading || !hasNext) {
      return;
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _getData();
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.deepPurple,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'My Anime App',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              context.go('/home');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favorites'),
            onTap: () {
              Navigator.pop(context);

              context.push(
                '/fav',
                extra: () {
                  _loadFavorites();
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              Navigator.pop(context);

              await AuthService.instance.logout();

              if (!mounted) return;

              context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off,
              size: 55,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _getData(refresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: const Text('Upcoming Anime'),
        actions: [
          IconButton(
            onPressed: () => _getData(refresh: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {});
              },
              onSubmitted: _searchAnime,
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (isLoading && animes.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (errorMessage != null && animes.isEmpty) {
                  return _buildErrorView();
                }

                if (animes.isEmpty && !isLoading) {
                  return Center(
                    child: Text(
                      searchQuery.isEmpty
                          ? 'No anime available.'
                          : 'No anime found.',
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _getData(refresh: true),
                  child: ScrollConfiguration(
                    behavior: const MaterialScrollBehavior().copyWith(
                      dragDevices: {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: GridView.builder(
                      controller: _scrollController,
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.65,
                      ),
                      itemCount: animes.length + (isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == animes.length) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final anime = animes[index];

                        return AnimeCard(
                          anime: anime,
                          isFavorite:
                              favoriteIds.contains(anime.id),
                          onFavoriteTap: () {
                            _toggleFavorite(anime.id);
                          },
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          if (hasLoadMoreError)
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextButton(
                onPressed: _getData,
                child: const Text(
                  'Could not load more. Retry',
                ),
              ),
            ),
        ],
      ),
    );
  }
}