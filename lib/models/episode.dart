class Episode {
  final int episodeId;
  final String title;
  final String code; // ex. "S01E01"
  final int seasonNumber;
  final int seasonId;
  final int tvshowId;
  final String tvshowTitle;
  final String imgUrl;
  final String? videoUrl;
  final String? plot;

  Episode({
    required this.episodeId,
    required this.title,
    required this.code,
    required this.seasonNumber,
    required this.seasonId,
    required this.tvshowId,
    required this.tvshowTitle,
    required this.imgUrl,
    this.videoUrl,
    this.plot,
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final match = RegExp(r'\d+').firstMatch(value);
      if (match != null) {
        final digits = match.group(0);
        if (digits != null) {
          final parsed = int.tryParse(digits);
          if (parsed != null) return parsed;
        }
      }
    }
    return 0;
  }

  factory Episode.fromJson(Map<String, dynamic> json) {
    final rawCode = json['episodeNumber'] ?? json['code'] ?? '';

    return Episode(
      episodeId: _parseInt(json['episodeId']),
      title: json['title']?.toString() ?? '',
      code: rawCode.toString(), // S01E01 exactement comme l’API
      seasonNumber: _parseInt(json['seasonNumber'] ?? json['season']),
      seasonId: _parseInt(json['seasonId']),
      tvshowId: _parseInt(json['tvshowId']),
      tvshowTitle: json['tvshowTitle']?.toString() ?? '',
      imgUrl: json['imgUrl']?.toString() ?? '',
      videoUrl: json['videoUrl']?.toString(),
      plot: json['plot']?.toString(),
    );
  }
}
