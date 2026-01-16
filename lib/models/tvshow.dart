import 'studio.dart';

class TvShow {
  final int tvshowId;
  final String title;
  final double rating;
  final String tvParentalGuideline;
  final int seasonCount;
  final String imgUrl;
  final Studio? studio;

  TvShow({
    required this.tvshowId,
    required this.title,
    required this.rating,
    required this.tvParentalGuideline,
    required this.seasonCount,
    required this.imgUrl,
    this.studio,
  });

  factory TvShow.fromJson(Map<String, dynamic> json) {
    return TvShow(
      tvshowId: json['tvshowId'] as int,
      title: json['title'] as String,
      rating: (json['rating'] as num).toDouble(),
      tvParentalGuideline: json['tvParentalGuideline'] as String,
      seasonCount: json['seasonCount'] as int,
      imgUrl: json['imgUrl'] as String,
      studio: json['studio'] != null
          ? Studio.fromJson(json['studio'] as Map<String, dynamic>)
          : null,
    );
  }
}
