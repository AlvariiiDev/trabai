// Jogo completo que vem na consulta por ID (GET /game?id=...)
class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String description;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String gameUrl;
  // pode vir null (jogos de navegador, por exemplo, não têm requisitos)
  final Map<String, dynamic>? requisitos;

  GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.gameUrl,
    this.requisitos,
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    return GameDetailModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sem título',
      thumbnail: json['thumbnail'] ?? '',
      description: json['description'] ?? 'Sem descrição.',
      genre: json['genre'] ?? '',
      platform: json['platform'] ?? '',
      publisher: json['publisher'] ?? 'Não informado',
      developer: json['developer'] ?? 'Não informado',
      releaseDate: json['release_date'] ?? 'Não informado',
      gameUrl: json['game_url'] ?? '',
      requisitos: json['minimum_system_requirements'],
    );
  }
}
