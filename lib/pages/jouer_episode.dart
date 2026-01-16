import 'dart:html' as html;
import 'dart:ui_web' as ui; // ignore: undefined_prefixed_name

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/episode.dart';
import '../services/api_service.dart';
import '../services/auth_model.dart';
import '../services/history_model.dart';
import 'login.dart';
import 'maindrawer.dart';

class JouerEpisode extends StatefulWidget {
  final int episodeId;

  const JouerEpisode({super.key, required this.episodeId});

  @override
  State<JouerEpisode> createState() => _JouerEpisodeState();
}

class _JouerEpisodeState extends State<JouerEpisode> {
  late Future<Episode> _futureEpisode;
  String? _viewType; // id pour le HtmlElementView

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthModel>();
    if (auth.isAuthenticated) {
      _futureEpisode =
          ApiService(authToken: auth.token).viewEpisode(widget.episodeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    if (!auth.isAuthenticated) {
      return Scaffold(
        drawer: const MainDrawer(),
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text("Jouer un épisode"),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'Vous devez être connecté pour accéder aux vidéos.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const Login()),
                  );
                },
                child: const Text('Aller au login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Jouer un épisode"),
      ),
      body: FutureBuilder<Episode>(
        future: _futureEpisode,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}'),
            );
          }
          final ep = snapshot.data!;
          // On met à jour l’historique global
          context.read<HistoryModel>().addOrUpdateEpisode(ep);

          // --- Création du lecteur vidéo HTML5 sur le Web ---
          if (kIsWeb &&
              ep.videoUrl != null &&
              ep.videoUrl!.isNotEmpty &&
              _viewType == null) {
            final viewType = 'video-${widget.episodeId}';
            _viewType = viewType;

            ui.platformViewRegistry.registerViewFactory(
              viewType,
              (int viewId) {
                final video = html.VideoElement()
                  ..src = ep.videoUrl!
                  ..controls = true
                  ..autoplay = true
                  ..style.width = '100%'
                  ..style.height = '100%';

                return video;
              },
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  ep.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: kIsWeb &&
                            _viewType != null &&
                            ep.videoUrl != null &&
                            ep.videoUrl!.isNotEmpty
                        ? HtmlElementView(viewType: _viewType!)
                        : Container(
                            color: Colors.black12,
                            alignment: Alignment.center,
                            child: const Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Text(
                                'Le lecteur vidéo est disponible en mode Web.\n'
                                'URL vidéo manquante ou non valide.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
