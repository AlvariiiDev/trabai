import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/game_controller.dart';
import '../models/game_model.dart';

class GameDetailPage extends StatelessWidget {
  final GameModel jogo; // usado só pro botão de favorito

  const GameDetailPage({super.key, required this.jogo});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GameController>();

    return Scaffold(
      appBar: AppBar(title: Text(jogo.title)),
      body: Obx(() {
        if (c.carregandoDetalhe.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.erroDetalhe.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(c.erroDetalhe.value),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => c.carregarDetalhe(jogo.id),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        final d = c.detalhe.value;
        if (d == null) return const SizedBox();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                d.thumbnail,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  height: 180,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              ),
              const SizedBox(height: 12),
              Text(d.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${d.genre} • ${d.platform}'),
              const SizedBox(height: 16),
              const Text('Sobre o jogo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(d.description),
              const SizedBox(height: 16),
              Text('Desenvolvedora: ${d.developer}'),
              Text('Publicadora: ${d.publisher}'),
              Text('Lançamento: ${d.releaseDate}'),
              const SizedBox(height: 16),
              const Text('Requisitos mínimos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _requisitos(d.requisitos),
              const SizedBox(height: 20),

              // link do jogo
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: d.gameUrl.isEmpty ? null : () => launchUrl(Uri.parse(d.gameUrl)),
                  child: const Text('Acessar o jogo'),
                ),
              ),
              const SizedBox(height: 8),

              // botão de favorito: troca de texto sozinho por causa do Obx
              SizedBox(
                width: double.infinity,
                child: Obx(() => OutlinedButton(
                      onPressed: () => c.alternarFavorito(jogo),
                      child: Text(c.ehFavorito(jogo.id) ? 'Remover dos favoritos' : '+ Favoritar'),
                    )),
              ),
            ],
          ),
        );
      }),
    );
  }

  // Requisitos podem não existir, então trato o null
  Widget _requisitos(Map<String, dynamic>? req) {
    if (req == null || req.isEmpty) {
      return const Text('Não informado pela API.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sistema: ${req['os'] ?? 'Não informado'}'),
        Text('Processador: ${req['processor'] ?? 'Não informado'}'),
        Text('Memória: ${req['memory'] ?? 'Não informado'}'),
        Text('Placa de vídeo: ${req['graphics'] ?? 'Não informado'}'),
        Text('Armazenamento: ${req['storage'] ?? 'Não informado'}'),
      ],
    );
  }
}
