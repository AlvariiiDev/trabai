import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import 'game_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: Obx(() {
        if (c.favoritos.isEmpty) {
          return const Center(child: Text('Você ainda não favoritou nenhum jogo.'));
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: c.favoritos.length,
                itemBuilder: (context, index) {
                  final jogo = c.favoritos[index];
                  return ListTile(
                    leading: Image.network(
                      jogo.thumbnail,
                      width: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
                    ),
                    title: Text(jogo.title),
                    subtitle: Text('${jogo.genre} • ${jogo.platform}'),
                    trailing: TextButton(
                      onPressed: () => c.alternarFavorito(jogo),
                      child: const Text('Remover'),
                    ),
                    onTap: () {
                      c.carregarDetalhe(jogo.id);
                      Get.to(() => GameDetailPage(jogo: jogo));
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('${c.favoritos.length} jogo(s) favorito(s)'),
            ),
          ],
        );
      }),
    );
  }
}
