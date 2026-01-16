class SeasonInfo {
  final int seasonId;
  final int number;
  final String imgUrl;
  final int episodeCount;

  SeasonInfo({
    required this.seasonId,
    required this.number,
    required this.imgUrl,
    required this.episodeCount,
  });

  factory SeasonInfo.fromJson(Map<String, dynamic> json) {
    return SeasonInfo(
      seasonId: json['seasonId'] as int,
      number: json['number'] as int,
      imgUrl: json['imgUrl'] as String,
      episodeCount: json['episodeCount'] as int,
    );
  }
}
