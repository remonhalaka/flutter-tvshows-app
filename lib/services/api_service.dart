import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/tvshow.dart';
import '../models/studio.dart';
import '../models/detailed_tvshow.dart';
import '../models/episode.dart';

class ApiService {
  static const _base = 'https://tvshowdbapi.herokuapp.com';

  final String? authToken;

  const ApiService({this.authToken});

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  // ---------- PARTIE 1 : TVSHOWS / STUDIOS / DETAILS ----------

  Future<List<TvShow>> getTvShows() async {
    final uri = Uri.parse('$_base/tvshows');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement des téléséries');
    }
    final data = jsonDecode(resp.body) as List<dynamic>;
    return data
        .map((e) => TvShow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Studio>> getStudios() async {
    final uri = Uri.parse('$_base/studios');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement des studios');
    }
    final data = jsonDecode(resp.body) as List<dynamic>;
    return data
        .map((e) => Studio.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DetailedTvShow> getTvShowDetails(int tvshowId) async {
    final uri = Uri.parse('$_base/tvshow?tvshowId=$tvshowId');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement des détails');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return DetailedTvShow.fromJson(data);
  }

  // ---------- PARTIE 2 : AUTH ----------

  Future<String> login(String email, String password) async {
    final uri = Uri.parse('$_base/auth/token');
    final resp = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );
    if (resp.statusCode != 200) {
      throw Exception('Authentification échouée');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    // On suppose que l’API renvoie un champ "token"
    return data['token'] as String;
  }

  Future<void> signup(String email, String password) async {
    final uri = Uri.parse('$_base/auth/register');
    final resp = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Création du compte échouée');
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    final uri = Uri.parse('$_base/user');
    final resp = await http.get(uri, headers: _headers);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement de l’utilisateur');
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  // ---------- PARTIE 2 : EPISODES / VIEWEPISODE ----------

  Future<List<Episode>> getEpisodesBySeason(int seasonId) async {
    final uri = Uri.parse('$_base/episodes?seasonId=$seasonId');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement des épisodes');
    }
    final data = jsonDecode(resp.body);

    // On gère le cas où l’API renvoie { ..., "episodes": [ ... ] }
    if (data is Map<String, dynamic> && data['episodes'] is List) {
      return (data['episodes'] as List<dynamic>)
          .map((e) => Episode.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Ou le cas où l’API renvoie directement une liste
    if (data is List) {
      return data
          .map((e) => Episode.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Format de réponse inconnu pour /episodes');
  }

  Future<Episode> viewEpisode(int episodeId) async {
    final uri = Uri.parse('$_base/viewepisode?episodeId=$episodeId');
    final resp = await http.get(uri, headers: _headers);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors de l’appel à /viewepisode');
    }
    final data = jsonDecode(resp.body);

    if (data is Map<String, dynamic> && data['episode'] is Map) {
      return Episode.fromJson(data['episode'] as Map<String, dynamic>);
    } else if (data is Map<String, dynamic>) {
      return Episode.fromJson(data);
    }

    throw Exception('Format de réponse inconnu pour /viewepisode');
  }

  // ---------- PARTIE 3 : HISTORY ----------

  Future<List<Episode>> getUserHistory() async {
    final uri = Uri.parse('$_base/user/history');
    final resp = await http.get(uri, headers: _headers);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement de l’historique');
    }
    final data = jsonDecode(resp.body);

    if (data is List) {
      return data
          .map((e) => Episode.fromJson(
              (e as Map<String, dynamic>)['episode'] ?? e))
          .toList();
    }

    throw Exception('Format de réponse inconnu pour /user/history');
  }

  // ---------- PARTIE 3 : FAVORITES ----------

  Future<List<TvShow>> getFavorites() async {
    final uri = Uri.parse('$_base/favorites');
    final resp = await http.get(uri, headers: _headers);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors du chargement des favoris');
    }
    final data = jsonDecode(resp.body) as List<dynamic>;
    return data
        .map((e) => TvShow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<bool> isFavorite(int tvshowId) async {
    final uri = Uri.parse('$_base/favorite?tvshowId=$tvshowId');
    final resp = await http.get(uri, headers: _headers);
    if (resp.statusCode != 200) {
      throw Exception('Erreur lors de la vérification du favori');
    }
    final data = jsonDecode(resp.body);
    if (data is bool) return data;
    if (data is Map<String, dynamic> && data['isFavorite'] is bool) {
      return data['isFavorite'] as bool;
    }
    return false;
  }

  Future<void> addFavorite(int tvshowId) async {
    final uri = Uri.parse('$_base/favorite?tvshowId=$tvshowId');
    final resp = await http.post(uri, headers: _headers);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Erreur lors de l’ajout aux favoris');
    }
  }

  Future<void> removeFavorite(int tvshowId) async {
    final uri = Uri.parse('$_base/favorite?tvshowId=$tvshowId');
    final resp = await http.delete(uri, headers: _headers);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Erreur lors du retrait des favoris');
    }
  }
}
