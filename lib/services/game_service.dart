import 'package:get/get.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';

// Aqui ficam só as requisições. Quem decide quando chamar é o controller.
class GameService extends GetConnect {
  GameService() {
    httpClient.baseUrl = 'https://www.freetogame.com/api';
    httpClient.timeout = const Duration(seconds: 15);
  }

  // O GetConnect manda por padrão "Content-Type: application/json" até em GET.
  // No navegador isso força um pedido extra (preflight) que a API não responde
  // e dá erro de CORS. Com text/plain o GET vira uma requisição simples.
  static const String _tipo = 'text/plain';

  // GET /games  (com ou sem filtro / ordenação)
  Future<List<GameModel>> buscarJogos({
    String? categoria,
    String? plataforma,
    String? ordem,
  }) async {
    // só manda o parâmetro se o usuário escolheu alguma coisa
    final Map<String, dynamic> query = {};
    if (categoria != null && categoria != 'all') query['category'] = categoria;
    if (plataforma != null && plataforma != 'all') query['platform'] = plataforma;
    if (ordem != null && ordem.isNotEmpty) query['sort-by'] = ordem;

    final resposta = await get('/games', query: query, contentType: _tipo);

    if (resposta.hasError) {
      throw Exception('Erro na requisição (${resposta.statusCode})');
    }
    if (resposta.body is! List) {
      throw Exception('Resposta inválida da API');
    }

    final lista = resposta.body as List;
    return lista.map((item) => GameModel.fromJson(item)).toList();
  }

  // GET /game?id=540
  Future<GameDetailModel> buscarDetalhe(int id) async {
    final resposta = await get('/game', query: {'id': id.toString()}, contentType: _tipo);

    if (resposta.hasError) {
      throw Exception('Erro na requisição (${resposta.statusCode})');
    }
    if (resposta.body is! Map<String, dynamic>) {
      throw Exception('Resposta inválida da API');
    }

    return GameDetailModel.fromJson(resposta.body);
  }
}