class Studio {
  final int studioId;
  final String name;

  Studio({
    required this.studioId,
    required this.name,
  });

  factory Studio.fromJson(Map<String, dynamic> json) {
    return Studio(
      studioId: json['studioId'] as int,
      name: json['name'] as String,
    );
  }
}
