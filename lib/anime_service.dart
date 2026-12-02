import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasNext;

  const AnimePage({required this.animes, required this.hasNext});
}

class AnimeService {
  static const String _fields =
      'canonicalTitle,slug,description,averageRating,episodeCount,posterImage';

  static Future<AnimePage> getAllData({int offset = 0}) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[status]': 'upcoming',
          'page[offset]': offset,
          'page[limit]': 20,
          'fields[anime]': _fields,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw const ApiException('Invalid response from the server.');
      }

      final rawData = responseData['data'];

      if (rawData is! List) {
        throw const ApiException(
          'Invalid anime data received from the server.',
        );
      }

      final animes = _parseAnimes(rawData);

      final links = responseData['links'];
      final nextLink = links is Map ? links['next'] : null;

      return AnimePage(
        animes: animes,
        hasNext: nextLink != null && animes.isNotEmpty,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to read data from the server.');
    }
  }

  // Get all favorite anime IDs in one API request.
  static Future<List<Anime>> getFavoritesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': ids.join(','),
          'fields[anime]': _fields,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw const ApiException('Invalid response from the server.');
      }

      final rawData = responseData['data'];

      if (rawData is! List) {
        throw const ApiException(
          'Invalid anime data received from the server.',
        );
      }

      return _parseAnimes(rawData);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to load favorite anime.');
    }
  }

  static List<Anime> _parseAnimes(List rawData) {
    final animes = <Anime>[];

    for (final item in rawData) {
      if (item is Map<String, dynamic>) {
        animes.add(Anime.fromJson(item));
      }
    }

    return animes;
  }

  static Future<AnimePage> searchAnime(String query, {int offset = 0}) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[text]': query,
          'page[offset]': offset,
          'page[limit]': 20,
          'fields[anime]': 'canonicalTitle,slug,description,averageRating,episodeCount,posterImage',
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw const ApiException('Invalid response from the server.');
      }

      final rawData = responseData['data'];

      if (rawData is! List) {
        throw const ApiException(
          'Invalid anime data received from the server.',
        );
      }

      final animes = <Anime>[];

      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          animes.add(Anime.fromJson(item));
        }
      }

      final links = responseData['links'];
      final nextLink = links is Map ? links['next'] : null;

      return AnimePage(
        animes: animes,
        hasNext: nextLink != null && animes.isNotEmpty,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to search anime.');
    }
  }
}
