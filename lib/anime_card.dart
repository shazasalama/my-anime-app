import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';

class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Container(
      width: height / 4,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.onPrimary,
        border: Border.all(color: Theme.of(context).colorScheme.primary),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Image.network(
                anime.image,
                fit: BoxFit.fill,
                width: width / 4,
                height: height / 4,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (context, object, trace) {
                  return Container(
                    width: width / 4,
                    height: height / 4,
                    color: Colors.red,
                    child: const Icon(Icons.broken_image, color: Colors.white),
                  );
                },
              ),

              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(3),
                  ),
                  onPressed: onFavoriteTap,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                  ),
                ),
              ),

              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.red),
                    color: Colors.red,
                  ),
                  child: Text(
                    anime.rating,
                    style: const TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
              ),
            ],
          ),

          Text(anime.name, maxLines: 2, overflow: TextOverflow.ellipsis),

          Text(anime.desc, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
