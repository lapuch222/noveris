import 'package:flutter/material.dart';

/// Quarto cenográfico da Neon Sunset Edition.
/// Os controles são simulações locais e não alteram dispositivos reais.
class NeonSunsetQuartoPage extends StatefulWidget {
  const NeonSunsetQuartoPage({super.key});

  @override
  State<NeonSunsetQuartoPage> createState() => _NeonSunsetQuartoPageState();
}

class _NeonSunsetQuartoPageState extends State<NeonSunsetQuartoPage> {
  double luz = 75;
  double temperatura = 22;
  double volume = 25;
  int ambiente = 0;
  bool leds = true;
  bool tela = true;
  bool carro = true;

  static const rosa = Color(0xFFFF5AB8);
  static const ciano = Color(0xFF5DE9F4);
  static const laranja = Color(0xFFFFA15C);
  static const fundos = [
    [Color(0xFF15102C), Color(0xFF60204F)],
    [Color(0xFF101B35), Color(0xFF183E63)],
    [Color(0xFF25142B), Color(0xFF66321E)],
  ];
  static const nomes = ['Vice Sunset', 'Noite Neon', 'Golden Hour'];

  Widget controle(
    String nome,
    double valor,
    double min,
    double max,
    String sufixo,
    ValueChanged<double> alterar,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(nome, style: const TextStyle(color: Colors.white)),
            Text(
              '${valor.round()}$sufixo',
              style: const TextStyle(color: ciano, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: valor,
          min: min,
          max: max,
          activeColor: rosa,
          inactiveColor: Colors.white24,
          onChanged: alterar,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cor = fundos[ambiente];
    return Scaffold(
      backgroundColor: const Color(0xFF100D1D),
      appBar: AppBar(
        title: const Text('Meu Quarto • Neon Sunset'),
        backgroundColor: const Color(0xFF1B1230),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'QUARTO GAMER INTERATIVO',
            style: TextStyle(
              color: rosa,
              letterSpacing: 1.6,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Personalize seu refúgio tropical com luzes,'
            ' carros esportivos e cores de pôr do sol.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Container(
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: cor,
              ),
              border: Border.all(color: rosa.withValues(alpha: .6)),
              boxShadow: [
                BoxShadow(
                  color: rosa.withValues(alpha: leds ? .28 : .04),
                  blurRadius: leds ? 28 : 5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: CustomPaint(
                painter: _QuartoPainter(
                  intensidade: luz / 100,
                  leds: leds,
                  tela: tela,
                  carro: carro,
                  rosa: rosa,
                  ciano: ciano,
                  laranja: laranja,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            nomes[ambiente],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'CENÁRIO',
            style: TextStyle(color: laranja, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              nomes.length,
              (i) => ChoiceChip(
                label: Text(nomes[i]),
                selected: ambiente == i,
                onSelected: (_) => setState(() => ambiente = i),
                selectedColor: rosa,
                labelStyle: TextStyle(
                  color: ambiente == i ? Colors.black : Colors.white,
                ),
                backgroundColor: const Color(0xFF2C2441),
              ),
            ),
          ),
          const SizedBox(height: 20),
          controle(
            'Luminosidade',
            luz,
            0,
            100,
            '%',
            (v) => setState(() => luz = v),
          ),
          controle(
            'Temperatura virtual',
            temperatura,
            16,
            30,
            ' °C',
            (v) => setState(() => temperatura = v),
          ),
          controle(
            'Som ambiente virtual',
            volume,
            0,
            100,
            '%',
            (v) => setState(() => volume = v),
          ),
          SwitchListTile(
            title: const Text(
              'LEDs neon',
              style: TextStyle(color: Colors.white),
            ),
            value: leds,
            activeThumbColor: rosa,
            onChanged: (v) => setState(() => leds = v),
          ),
          SwitchListTile(
            title: const Text(
              'Monitor gamer',
              style: TextStyle(color: Colors.white),
            ),
            value: tela,
            activeThumbColor: ciano,
            onChanged: (v) => setState(() => tela = v),
          ),
          SwitchListTile(
            title: const Text(
              'Carro esportivo na janela',
              style: TextStyle(color: Colors.white),
            ),
            value: carro,
            activeThumbColor: laranja,
            onChanged: (v) => setState(() => carro = v),
          ),
          const SizedBox(height: 12),
          const Text(
            'Prévia visual: os controles não acionam lâmpadas,'
            ' ar-condicionado nem áudio reais. As escolhas não são'
            ' salvas após fechar a tela.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _QuartoPainter extends CustomPainter {
  const _QuartoPainter({
    required this.intensidade,
    required this.leds,
    required this.tela,
    required this.carro,
    required this.rosa,
    required this.ciano,
    required this.laranja,
  });
  final double intensidade;
  final bool leds, tela, carro;
  final Color rosa, ciano, laranja;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    void rect(Rect r, Color c, {double radius = 0}) {
      p.color = c;
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), p);
    }

    // Janela tropical com horizonte.
    rect(
      Rect.fromLTWH(w * .08, h * .09, w * .84, h * .57),
      const Color(0xFF090C20),
      radius: 12,
    );
    final window = Rect.fromLTWH(w * .11, h * .12, w * .78, h * .50);
    p.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        laranja.withValues(alpha: .95),
        rosa.withValues(alpha: .9),
        const Color(0xFF302B63),
      ],
    ).createShader(window);
    canvas.drawRect(window, p);
    p.shader = null;
    p.color = const Color(0xFFFFD8A0);
    canvas.drawCircle(Offset(w * .72, h * .28), h * .085, p);
    rect(
      Rect.fromLTWH(w * .11, h * .48, w * .78, h * .14),
      const Color(0xFF181A3E),
    );
    // Silhuetas de palmeiras.
    p.color = const Color(0xFF15152B);
    p.strokeWidth = 5;
    for (final x in [w * .23, w * .83]) {
      canvas.drawLine(Offset(x, h * .58), Offset(x + 6, h * .27), p);
      for (final dx in [-28.0, -15.0, 18.0, 30.0]) {
        canvas.drawLine(
          Offset(x + 6, h * .27),
          Offset(x + dx, h * (.30 + dx.abs() / 400)),
          p,
        );
      }
    }
    if (carro) {
      // Carro esportivo estacionado, visto pela janela.
      final body = Path()
        ..moveTo(w * .48, h * .54)
        ..lineTo(w * .53, h * .48)
        ..lineTo(w * .67, h * .48)
        ..lineTo(w * .72, h * .54)
        ..lineTo(w * .78, h * .55)
        ..lineTo(w * .78, h * .59)
        ..lineTo(w * .43, h * .59)
        ..lineTo(w * .43, h * .55)
        ..close();
      canvas.drawPath(body, Paint()..color = ciano);
      for (final x in [.51, .70]) {
        p.color = const Color(0xFF0D1020);
        canvas.drawCircle(Offset(w * x, h * .59), h * .025, p);
      }
    }
    // Parede, mesa e monitor.
    rect(Rect.fromLTWH(0, h * .66, w, h * .34), const Color(0xFF130F22));
    rect(
      Rect.fromLTWH(w * .08, h * .78, w * .84, h * .055),
      const Color(0xFF46314D),
      radius: 4,
    );
    rect(
      Rect.fromLTWH(w * .30, h * .62, w * .40, h * .16),
      const Color(0xFF0B0C17),
      radius: 6,
    );
    if (tela) {
      final monitor = Rect.fromLTWH(w * .315, h * .635, w * .37, h * .13);
      p.shader = LinearGradient(
        colors: [
          rosa.withValues(alpha: .35 + .65 * intensidade),
          ciano.withValues(alpha: .35 + .65 * intensidade),
        ],
      ).createShader(monitor);
      canvas.drawRRect(
        RRect.fromRectAndRadius(monitor, const Radius.circular(3)),
        p,
      );
      p.shader = null;
    }
    rect(
      Rect.fromLTWH(w * .48, h * .78, w * .04, h * .07),
      const Color(0xFF17111E),
    );
    // LEDs de teto e rodapé.
    if (leds) {
      p.color = rosa.withValues(alpha: .3 + .7 * intensidade);
      p.strokeWidth = 4;
      canvas.drawLine(Offset(0, h * .04), Offset(w, h * .04), p);
      p.color = ciano.withValues(alpha: .3 + .7 * intensidade);
      canvas.drawLine(Offset(0, h * .96), Offset(w, h * .96), p);
    }
  }

  @override
  bool shouldRepaint(covariant _QuartoPainter old) =>
      old.intensidade != intensidade ||
      old.leds != leds ||
      old.tela != tela ||
      old.carro != carro;
}
