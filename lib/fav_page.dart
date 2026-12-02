import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'auth_service.dart';

class FavPage extends StatefulWidget {
  final VoidCallback? onFavoritesChanged;

  const FavPage({super.key, this.onFavoritesChanged});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> favorites = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final ids = await AuthService.instance.getFavorites();

      if (!mounted) return;

      if (ids.isEmpty) {
        setState(() {
          favorites = [];
          isLoading = false;
        });
        return;
      }

      final result = await AnimeService.getFavoritesByIds(ids);

      if (!mounted) return;

      setState(() {
        favorites = result;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  Future<void> _removeFavorite(String animeId) async {
    try {
      await AuthService.instance.removeFavorite(animeId);

      if (!mounted) return;

      setState(() {
        favorites.removeWhere((anime) => anime.id == animeId);
      });

      widget.onFavoritesChanged?.call();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from favorites'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove favorite.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: _loadFavorites,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (errorMessage != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadFavorites,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 70, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No favorites yet!', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 6),
                  Text('Add anime to your favorites from Home.'),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.65,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final anime = favorites[index];

              return AnimeCard(
                anime: anime,
                isFavorite: true,
                onFavoriteTap: () {
                  _removeFavorite(anime.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}
