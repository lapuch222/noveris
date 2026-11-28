import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'garagem_onix_3d.dart';

/// Neon Sunset Edition: paisagem sem o carro ilustrado e sem seletor de carros.
/// Mantem a assinatura publica para nao alterar a integracao com o app.
enum NeonSecao { inicio, ritmo, partidas }

class NeonSunsetGaragem extends StatefulWidget {
  const NeonSunsetGaragem({
    super.key,
    required this.secao,
    required this.partidas,
    required this.minutos,
    required this.pausas,
    this.aoVerPartidas,
  });

  final NeonSecao secao;
  final int partidas;
  final double minutos;
  final int pausas;
  final VoidCallback? aoVerPartidas;

  static const rosa = Color(0xFFFF49B7);
  static const ciano = Color(0xFF57E7F2);

  @override
  State<NeonSunsetGaragem> createState() => _NeonSunsetGaragemState();
}

class _NeonSunsetGaragemState extends State<NeonSunsetGaragem>
    with SingleTickerProviderStateMixin {
  late final AnimationController animacao;

  @override
  void initState() {
    super.initState();
    animacao = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titulo = switch (widget.secao) {
      NeonSecao.inicio => 'VICE SUNSET • GARAGEM',
      NeonSecao.ritmo => 'MEU RITMO • NEON DRIVE',
      NeonSecao.partidas => 'PARTIDAS • NIGHT RUN',
    };
    final descricao = switch (widget.secao) {
      NeonSecao.inicio => 'Seu universo gamer, com energia de cidade tropical e carros esportivos.',
      NeonSecao.ritmo => 'Acompanhe seu tempo de jogo como um painel de bordo.',
      NeonSecao.partidas => 'Seu histórico real, em uma garagem de conquistas.',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: NeonSunsetGaragem.rosa.withValues(alpha: .7)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF371347), Color(0xFF160B2E), Color(0xFF081627)],
        ),
        boxShadow: [
          BoxShadow(
            color: NeonSunsetGaragem.rosa.withValues(alpha: .14),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 170,
            child: CustomPaint(
              painter: _SunsetSkylinePainter(movimento: animacao),
              child: const Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'NEON SUNSET EDITION',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(color: NeonSunsetGaragem.rosa, blurRadius: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const GaragemOnix3DPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.directions_car_filled),
                    label: const Text('ABRIR ONIX RACING GT EM 3D'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF1019),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: NeonSunsetGaragem.rosa,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                Text(descricao, style: const TextStyle(color: Colors.white70)),
                // Os dados e a navegacao de ritmo/partidas continuam disponiveis
                // nessas secoes, sem a antiga interface de selecao de carros.
                if (widget.secao != NeonSecao.inicio) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _placa(
                        Icons.sports_esports,
                        '${widget.partidas} partidas',
                      ),
                      _placa(
                        Icons.timer_outlined,
                        '${(widget.minutos / 60).toStringAsFixed(1)} h jogadas',
                      ),
                      _placa(
                        Icons.local_cafe_outlined,
                        '${widget.pausas} pausas',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placa(IconData icone, String texto) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFF3A204C),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 15, color: const Color(0xFFFFA34F)),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );
}

/// Somente ceu, sol e predios; nenhum carro e desenhado.
class _SunsetSkylinePainter extends CustomPainter {
  _SunsetSkylinePainter({required this.movimento}) : super(repaint: movimento);

  final Animation<double> movimento;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF5B236F), Color(0xFFDE5290), Color(0xFFFFA25C)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);
    canvas.drawCircle(
      Offset(w * .72, h * .40),
      h * (.28 + movimento.value * .02),
      Paint()..color = const Color(0xFFFFD28D),
    );
    final buildings = Paint()..color = const Color(0xFF341D50);
    for (var i = 0; i < 14; i++) {
      final bw = w / 14;
      final bh = 16.0 + math.sin(i * 2.3).abs() * 52;
      canvas.drawRect(
        Rect.fromLTWH(i * bw, h * .72 - bh, bw * .85, bh + h),
        buildings,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, h * .72, w, h * .28),
      Paint()..color = const Color(0xFF171328),
    );
    canvas.drawLine(
      Offset(0, h * .91),
      Offset(w, h * .91),
      Paint()
        ..color = NeonSunsetGaragem.rosa
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SunsetSkylinePainter oldDelegate) => false;
}
