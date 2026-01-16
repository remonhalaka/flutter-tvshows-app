import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/episode.dart';
import '../models/season_info.dart';
import '../services/api_service.dart';
import '../services/auth_model.dart';
import '../services/history_model.dart';
import 'jouer_episode.dart';
import 'maindrawer.dart';

class SeasonPage extends StatefulWidget {
  final String tvshowTitle;
  final SeasonInfo seasonInfo;

  const SeasonPage({
    super.key,
    required this.tvshowTitle,
    required this.seasonInfo,
  });

  @override
  State<SeasonPage> createState() => _SeasonPageState();
}

class _SeasonPageState extends State<SeasonPage> {
  late Future<List<Episode>> _futureEpisodes;

  @override
  void initState() {
    super.initState();
    _futureEpisodes =
        const ApiService().getEpisodesBySeason(widget.seasonInfo.seasonId);
    _maybeLoadHistory();
  }

  Future<void> _maybeLoadHistory() async {
    final auth = context.read<AuthModel>();
    final historyModel = context.read<HistoryModel>();
    if (!auth.isAuthenticated) return;
    if (historyModel.history.isNotEmpty) return;

    try {
      final api = ApiService(authToken: auth.token);
      final history = await api.getUserHistory();
      historyModel.setHistory(history);
    } catch (_) {
      // on ignore l’erreur ici
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryModel>().history;
    final watchedIds = history.map((e) => e.episodeId).toSet();

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Saison"),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la télésérie
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              widget.tvshowTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Ligne "Saison : S01 – 99 épisode(s)"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              'Saison: S${widget.seasonInfo.number.toString().padLeft(2, '0')} '
              '– ${widget.seasonInfo.episodeCount} épisode(s)',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Episode>>(
              future: _futureEpisodes,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Erreur : ${snapshot.error}'),
                  );
                }
                final episodes = snapshot.data ?? [];
                if (episodes.isEmpty) {
                  return const Center(
                    child: Text('Aucun épisode pour cette saison.'),
                  );
                }

                // ✅ Même style que l’historique :
                // 4 colonnes, cartes avec image en haut + bande grise en bas
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: episodes.length,
                  itemBuilder: (context, index) {
                    final ep = episodes[index];
                    final watched = watchedIds.contains(ep.episodeId);

                    return Opacity(
                      // ✅ épisode déjà vu = grisé
                      opacity: watched ? 0.4 : 1.0,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  JouerEpisode(episodeId: ep.episodeId),
                            ),
                          );
                        },
                        child: Card(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              // Image de l’épisode
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(4),
                                  ),
                                  child: Image.network(
                                    ep.imgUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(
                                      color: Colors.grey[300],
                                    ),
                                  ),
                                ),
                              ),
                              // Bande grise en bas avec S01E01 + titre
                              Container(
                                color: Colors.grey[200],
                                padding: const EdgeInsets.all(4.0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ep.code, // ex. S01E01
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      ep.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
