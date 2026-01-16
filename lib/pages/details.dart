import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/detailed_tvshow.dart';
import '../models/season_info.dart';
import '../services/api_service.dart';
import '../services/auth_model.dart';
import 'maindrawer.dart';
import 'season_page.dart';

class DetailsPage extends StatefulWidget {
  final int tvshowId;

  const DetailsPage({super.key, required this.tvshowId});

  @override
  State<DetailsPage> createState() => DetailsPageState();
}

class DetailsPageState extends State<DetailsPage> {
  late Future<DetailedTvShow> _future;
  final AudioPlayer _player = AudioPlayer();
  bool _audioPlayed = false;
  bool _favoriteLoading = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _future = const ApiService().getTvShowDetails(widget.tvshowId);
    _initFavorite();
  }

  Future<void> _initFavorite() async {
    final auth = context.read<AuthModel>();
    if (!auth.isAuthenticated) return;
    setState(() => _favoriteLoading = true);
    try {
      final api = ApiService(authToken: auth.token);
      final value = await api.isFavorite(widget.tvshowId);
      if (mounted) {
        setState(() {
          _isFavorite = value;
          _favoriteLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _favoriteLoading = false);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    final auth = context.read<AuthModel>();
    if (!auth.isAuthenticated) return;
    setState(() => _favoriteLoading = true);
    try {
      final api = ApiService(authToken: auth.token);
      if (_isFavorite) {
        await api.removeFavorite(widget.tvshowId);
        _isFavorite = false;
      } else {
        await api.addFavorite(widget.tvshowId);
        _isFavorite = true;
      }
      if (mounted) {
        setState(() => _favoriteLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _favoriteLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur favoris : $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Details"),
      ),
      body: FutureBuilder<DetailedTvShow>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final tv = snapshot.data!;
          _playAudioOnce(tv.audioUrl);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(tv, auth),
                const SizedBox(height: 16),
                _buildRoles(tv),
                const SizedBox(height: 16),
                _buildSeasons(tv),
              ],
            ),
          );
        },
      ),
    );
  }

  void _playAudioOnce(String url) {
    if (_audioPlayed || url.isEmpty) return;
    _audioPlayed = true;
    _player.play(UrlSource(url));
  }

  Widget _buildHeader(DetailedTvShow tv, AuthModel auth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          height: 220,
          child: Image.network(
            tv.imgUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) =>
                Container(color: Colors.grey[300], child: const Icon(Icons.tv)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tv.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text('${tv.year} • ${tv.episodeCount} épisodes'),
              const SizedBox(height: 4),
              Text('Note : ${tv.rating.toStringAsFixed(1)}/10'),
              const SizedBox(height: 4),
              Text('Studio : ${tv.studio.name}'),
              const SizedBox(height: 4),
              Text('Genres : ${tv.genres.join(', ')}'),
              const SizedBox(height: 8),
              Text(tv.plot),
              const SizedBox(height: 8),
              if (auth.isAuthenticated)
                _favoriteLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border),
                        label: Text(
                            _isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris'),
                      ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoles(DetailedTvShow tv) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Distribution',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tv.roles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final r = tv.roles[index];
              return SizedBox(
                width: 120,
                child: Column(
                  children: [
                    Expanded(
                      child: Image.network(
                        r.imgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.person),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.character,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    )
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSeasons(DetailedTvShow tv) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Saisons',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tv.seasons.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final s = tv.seasons[index];
              return _SeasonCard(
                tvshowTitle: tv.title,
                season: s,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SeasonCard extends StatelessWidget {
  final String tvshowTitle;
  final SeasonInfo season;

  const _SeasonCard({
    required this.tvshowTitle,
    required this.season,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SeasonPage(
              tvshowTitle: tvshowTitle,
              seasonInfo: season,
            ),
          ),
        );
      },
      child: SizedBox(
        width: 150,
        child: Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.network(
                  season.imgUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.tv),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Column(
                  children: [
                    Text(
                      'Saison ${season.number}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('${season.episodeCount} épisodes'),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
