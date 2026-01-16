class Role {
  final String name;      // nom de l'acteur / actrice
  final String character; // rôle / personnage
  final String imgUrl;

  Role({
    required this.name,
    required this.character,
    required this.imgUrl,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      name: json['name'] as String,
      character: json['character'] as String,
      imgUrl: json['imgUrl'] as String,
    );
  }
}
