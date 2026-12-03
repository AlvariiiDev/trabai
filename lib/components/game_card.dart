import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../models/game_model.dart';
import '../screens/game_detail_page.dart';

class GameCard extends StatelessWidget {
  final GameModel jogo;

  const GameCard({super.key, required this.jogo});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // busca os detalhes do jogo clicado e abre a tela
          Get.find<GameController>().carregarDetalhe(jogo.id);
          Get.to(() => GameDetailPage(jogo: jogo));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              jogo.thumbnail,
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
              // se a imagem falhar, mostra um ícone em vez de quebrar
              errorBuilder: (context, error, stack) => Container(
                height: 170,
                color: Colors.grey.shade800,
                child: const Icon(Icons.broken_image, size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jogo.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('${jogo.genre} • ${jogo.platform}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
