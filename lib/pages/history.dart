import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/episode.dart';
import '../services/api_service.dart';
import '../services/auth_model.dart';
import '../services/history_model.dart';
import 'details.dart';
import 'jouer_episode.dart';
import 'maindrawer.dart';
import 'season_page.dart';
import '../models/season_info.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<void> _futureLoad;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthModel>();
    if (auth.isAuthenticated) {
      _futureLoad = _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    final auth = context.read<AuthModel>();
    final api = ApiService(authToken: auth.token);
    final history = await api.getUserHistory();
    context.read<HistoryModel>().setHistory(history);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    if (!auth.isAuthenticated) {
      return Scaffold(
        drawer: const MainDrawer(),
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text("Historique"),
        ),
        body: const Center(
          child:
              Text('Vous devez être connecté pour voir votre historique.'),
        ),
      );
    }

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Historique"),
      ),
      body: FutureBuilder<void>(
        future: _futureLoad,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}'),
            );
          }
          final history = context.watch<HistoryModel>().history.toList();
          if (history.isEmpty) {
            return const Center(
              child: Text('Aucun épisode visionné.'),
            );
          }

          return _HistoryPagedGrid(episodes: history);
        },
      ),
    );
  }
}

class _HistoryPagedGrid extends StatefulWidget {
  final List<Episode> episodes;

  const _HistoryPagedGrid({required this.episodes});

  @override
  State<_HistoryPagedGrid> createState() => _HistoryPagedGridState();
}

class _HistoryPagedGridState extends State<_HistoryPagedGrid> {
  static const int _pageSize = 8; // 2 lignes x 4 colonnes
  int _currentPage = 1;

  int get _pageCount {
    if (widget.episodes.isEmpty) return 1;
    return (widget.episodes.length / _pageSize).ceil();
  }

  List<Episode> get _pageItems {
    final start = (_currentPage - 1) * _pageSize;
    final end =
        (_currentPage * _pageSize).clamp(0, widget.episodes.length);
    if (start >= widget.episodes.length) return [];
    return widget.episodes.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, // ✅ comme dans ton Word
              childAspectRatio: 0.7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _pageItems.length,
            itemBuilder: (context, index) {
              final ep = _pageItems[index];
              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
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
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                          child: Image.network(
                            ep.imgUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: Colors.grey[300]),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      color: Colors.grey[200],
                      padding: const EdgeInsets.all(4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ep.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ep.code, // ✅ S01E01
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            runSpacing: -4,
                            children: [
                              TextButton(
                                onPressed: () {
                                  if (ep.tvshowId == 0) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          DetailsPage(tvshowId: ep.tvshowId),
                                    ),
                                  );
                                },
                                child: const Text('Détails'),
                              ),
                              TextButton(
                                onPressed: () {
                                  if (ep.seasonId == 0) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SeasonPage(
                                        tvshowTitle: ep.tvshowTitle,
                                        seasonInfo: SeasonInfo(
                                          seasonId: ep.seasonId,
                                          number: ep.seasonNumber,
                                          imgUrl: ep.imgUrl,
                                          episodeCount: 0,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Saison'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          JouerEpisode(episodeId: ep.episodeId),
                                    ),
                                  );
                                },
                                child: const Text('Épisode'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _currentPage > 1
                    ? () => setState(() => _currentPage--)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Page $_currentPage / $_pageCount'),
              IconButton(
                onPressed: _currentPage < _pageCount
                    ? () => setState(() => _currentPage++)
                : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
