import 'season_info.dart';
import 'episode.dart';

class Season {
  final int seasonId;
  final int number;
  final String imgUrl;
  final int episodeCount;
  final List<Episode> episodes;

  Season({
    required this.seasonId,
    required this.number,
    required this.imgUrl,
    required this.episodeCount,
    required this.episodes,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      seasonId: json['seasonId'] as int,
      number: json['number'] as int,
      imgUrl: json['imgUrl'] as String,
      episodeCount: json['episodeCount'] as int,
      episodes: (json['episodes'] as List<dynamic>)
          .map((e) => Episode.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  SeasonInfo toSeasonInfo() => SeasonInfo(
        seasonId: seasonId,
        number: number,
        imgUrl: imgUrl,
        episodeCount: episodeCount,
      );
}
