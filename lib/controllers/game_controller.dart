import 'package:get/get.dart';
import '../models/game_detail_model.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';

class GameController extends GetxController {
  final GameService _service = GameService();

  // ---- listagem ----
  final jogos = <GameModel>[].obs;
  final carregando = false.obs;
  final erro = ''.obs;
  final busca = ''.obs;

  // ---- filtros atuais ----
  final plataforma = 'all'.obs;
  final categoria = 'all'.obs;
  final ordem = ''.obs;

  // ---- detalhes ----
  final detalhe = Rxn<GameDetailModel>();
  final carregandoDetalhe = false.obs;
  final erroDetalhe = ''.obs;
  int _idDetalheAtual = 0; // evita que uma resposta antiga sobrescreva o detalhe atual

  // ---- favoritos (só em memória) ----
  final favoritos = <GameModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    carregarJogos();
  }

  // Busca local pelo nome, ignorando maiúsculas/minúsculas
  List<GameModel> get jogosFiltrados {
    if (busca.value.trim().isEmpty) return jogos;
    final texto = busca.value.toLowerCase();
    return jogos.where((j) => j.title.toLowerCase().contains(texto)).toList();
  }

  Future<void> carregarJogos() async {
    carregando.value = true;
    erro.value = '';
    try {
      jogos.value = await _service.buscarJogos(
        categoria: categoria.value,
        plataforma: plataforma.value,
        ordem: ordem.value,
      );
    } catch (e) {
      erro.value = 'Não foi possível carregar os jogos. Verifique sua conexão e tente de novo.';
    } finally {
      carregando.value = false;
    }
  }

  // Cada filtro faz uma requisição nova.
  // Escolhi um filtro por vez (os outros voltam ao padrão), porque combinar é opcional.
  void filtrarPlataforma(String valor) {
    plataforma.value = valor;
    categoria.value = 'all';
    ordem.value = '';
    carregarJogos();
  }

  void filtrarCategoria(String valor) {
    categoria.value = valor;
    plataforma.value = 'all';
    ordem.value = '';
    carregarJogos();
  }

  void ordenar(String valor) {
    ordem.value = valor;
    plataforma.value = 'all';
    categoria.value = 'all';
    carregarJogos();
  }

  void limparFiltros() {
    plataforma.value = 'all';
    categoria.value = 'all';
    ordem.value = '';
    carregarJogos();
  }

  Future<void> carregarDetalhe(int id) async {
    _idDetalheAtual = id;
    detalhe.value = null; // limpa o jogo anterior
    carregandoDetalhe.value = true;
    erroDetalhe.value = '';
    try {
      final resultado = await _service.buscarDetalhe(id);
      // se o usuário já abriu outro jogo enquanto esperava, descarta esta resposta
      if (_idDetalheAtual != id) return;
      detalhe.value = resultado;
    } catch (e) {
      if (_idDetalheAtual != id) return;
      erroDetalhe.value = 'Não foi possível carregar os detalhes. Tente novamente.';
    } finally {
      if (_idDetalheAtual == id) carregandoDetalhe.value = false;
    }
  }

  // ---- favoritos ----
  bool ehFavorito(int id) => favoritos.any((j) => j.id == id);

  void alternarFavorito(GameModel jogo) {
    if (ehFavorito(jogo.id)) {
      favoritos.removeWhere((j) => j.id == jogo.id);
      Get.snackbar('Favoritos', '${jogo.title} removido dos favoritos');
    } else {
      favoritos.add(jogo);
      Get.snackbar('Favoritos', '${jogo.title} adicionado aos favoritos');
    }
  }
}
