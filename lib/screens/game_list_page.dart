import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../components/game_card.dart';
import '../controllers/game_controller.dart';
import 'favorite_page.dart';

class GameListPage extends StatelessWidget {
  const GameListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: c.carregarJogos,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtros',
            onPressed: () => _abrirFiltros(c),
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favoritos',
            onPressed: () => Get.to(() => const FavoritePage()),
          ),
        ],
      ),
      body: Column(
        children: [
          // campo de busca
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (texto) => c.busca.value = texto,
              decoration: const InputDecoration(
                hintText: 'Buscar jogo...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // lista (muda conforme carregando / erro / vazio)
          Expanded(
            child: Obx(() {
              if (c.carregando.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (c.erro.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(c.erro.value, textAlign: TextAlign.center),
                      ),
                      ElevatedButton(
                        onPressed: c.carregarJogos,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                );
              }

              final lista = c.jogosFiltrados;
              if (lista.isEmpty) {
                return const Center(child: Text('Nenhum jogo encontrado.'));
              }

              return ListView.builder(
                itemCount: lista.length,
                itemBuilder: (context, index) => GameCard(jogo: lista[index]),
              );
            }),
          ),

          // crédito da API (link ativo, exigido na atividade)
          Padding(
            padding: const EdgeInsets.all(8),
            child: InkWell(
              onTap: () => launchUrl(Uri.parse('https://www.freetogame.com')),
              child: const Text(
                'Dados fornecidos por FreeToGame.com',
                style: TextStyle(color: Colors.lightBlueAccent, decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Folha de filtros que sobe de baixo
  void _abrirFiltros(GameController c) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        color: Get.theme.scaffoldBackgroundColor,
        child: SingleChildScrollView(
          child: Obx(() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _grupo('Plataforma', {'Todas': 'all', 'Windows': 'windows', 'Navegador': 'browser'},
                      c.plataforma.value, c.filtrarPlataforma),
                  _grupo(
                      'Categoria',
                      {'Todas': 'all', 'Shooter': 'shooter', 'MMORPG': 'mmorpg', 'Strategy': 'strategy', 'Racing': 'racing'},
                      c.categoria.value,
                      c.filtrarCategoria),
                  _grupo('Ordenação',
                      {'Popularidade': 'popularity', 'Alfabética': 'alphabetical', 'Lançamento': 'release-date'},
                      c.ordem.value, c.ordenar),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        c.limparFiltros();
                        Get.back();
                      },
                      child: const Text('Limpar filtros'),
                    ),
                  ),
                ],
              )),
        ),
      ),
    );
  }

  // monta um bloco de chips (título + opções)
  Widget _grupo(String titulo, Map<String, String> opcoes, String atual, Function(String) aoEscolher) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: opcoes.entries.map((opcao) {
            return ChoiceChip(
              label: Text(opcao.key),
              selected: atual == opcao.value,
              onSelected: (_) {
                aoEscolher(opcao.value);
                Get.back(); // fecha a folha e a lista recarrega
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
