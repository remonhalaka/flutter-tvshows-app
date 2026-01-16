import 'studio.dart';
import 'role.dart';
import 'season_info.dart';

class DetailedTvShow {
  final int tvshowId;
  final String title;
  final double rating;
  final int year;
  final int episodeCount;
  final String plot;
  final String tvParentalGuideline;
  final String imgUrl;
  final String audioUrl;
  final Studio studio;
  final List<String> genres;
  final List<Role> roles;
  final List<SeasonInfo> seasons;

  DetailedTvShow({
    required this.tvshowId,
    required this.title,
    required this.rating,
    required this.year,
    required this.episodeCount,
    required this.plot,
    required this.tvParentalGuideline,
    required this.imgUrl,
    required this.audioUrl,
    required this.studio,
    required this.genres,
    required this.roles,
    required this.seasons,
  });

  factory DetailedTvShow.fromJson(Map<String, dynamic> json) {
    return DetailedTvShow(
      tvshowId: json['tvshowId'] as int,
      title: json['title'] as String,
      rating: (json['rating'] as num).toDouble(),
      year: json['year'] as int,
      episodeCount: json['episodeCount'] as int,
      plot: json['plot'] as String,
      tvParentalGuideline: json['tvParentalGuideline'] as String,
      imgUrl: json['imgUrl'] as String,
      audioUrl: json['audioUrl'] as String,
      studio: Studio.fromJson(json['studio'] as Map<String, dynamic>),
      genres: (json['genres'] as List<dynamic>)
          .map((g) => (g as Map<String, dynamic>)['name'] as String)
          .toList(),
      roles: (json['roles'] as List<dynamic>)
          .map((r) => Role.fromJson(r as Map<String, dynamic>))
          .toList(),
      seasons: (json['seasons'] as List<dynamic>)
          .map((s) => SeasonInfo.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}
