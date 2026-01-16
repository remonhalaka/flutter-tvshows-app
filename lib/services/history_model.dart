import 'dart:collection';
import 'package:flutter/foundation.dart';

import '../models/episode.dart';

class HistoryModel extends ChangeNotifier {
  final List<Episode> _history = [];

  UnmodifiableListView<Episode> get history =>
      UnmodifiableListView<Episode>(_history);

  void setHistory(List<Episode> episodes) {
    _history
      ..clear()
      ..addAll(episodes);
    notifyListeners();
  }

  void addOrUpdateEpisode(Episode episode) {
    final index =
        _history.indexWhere((e) => e.episodeId == episode.episodeId);
    if (index >= 0) {
      _history[index] = episode;
    } else {
      _history.insert(0, episode);
    }
    notifyListeners();
  }
}
