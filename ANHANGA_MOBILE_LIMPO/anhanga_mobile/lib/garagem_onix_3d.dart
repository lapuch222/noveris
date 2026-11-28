import 'package:audioplayers/audioplayers.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

/// Tela adicional da edicao Neon Sunset.
class GaragemOnix3DPage extends StatefulWidget {
  const GaragemOnix3DPage({super.key});

  @override
  State<GaragemOnix3DPage> createState() => _GaragemOnix3DPageState();
}

class _GaragemOnix3DPageState extends State<GaragemOnix3DPage> {
  final AudioPlayer _motor = AudioPlayer();

  bool motorLigado = false;
  bool acelerando = false;
  String _fase = 'desligado';

  @override
  void initState() {
    super.initState();

    _motor.onPlayerComplete.listen((_) {
      if (!mounted || !motorLigado) return;

      if (_fase == 'partida' || _fase == 'aceleracao') {
        _tocarLenta();
      }
    });
  }

  Future<void> _tocarLenta() async {
    if (!mounted || !motorLigado) return;

    try {
      _fase = 'lenta';

      await _motor.stop();
      if (!mounted || !motorLigado || _fase != 'lenta') return;

      await _motor.setReleaseMode(ReleaseMode.loop);
      await _motor.play(AssetSource('audio/motor_marcha_lenta.mp3'));

      if (mounted) {
        setState(() => acelerando = false);
      }
    } catch (e) {
      _mostrarErro(e);
    }
  }

  Future<void> _ligarMotor() async {
    if (motorLigado) return;

    try {
      setState(() {
        motorLigado = true;
        acelerando = false;
      });

      _fase = 'partida';

      await _motor.stop();
      await _motor.setReleaseMode(ReleaseMode.stop);
      await _motor.play(AssetSource('audio/motor_partida.mp3'));
    } catch (e) {
      _fase = 'desligado';
      if (mounted) {
        setState(() {
          motorLigado = false;
          acelerando = false;
        });
      }
      _mostrarErro(e);
    }
  }

  Future<void> _acelerar() async {
    if (!motorLigado || acelerando) return;

    try {
      setState(() => acelerando = true);
      _fase = 'aceleracao';

      await _motor.stop();
      await _motor.setReleaseMode(ReleaseMode.stop);
      await _motor.play(AssetSource('audio/motor_aceleracao.mp3'));
    } catch (e) {
      if (mounted) setState(() => acelerando = false);
      _mostrarErro(e);
    }
  }

  Future<void> _desligarMotor() async {
    _fase = 'desligado';

    if (mounted) {
      setState(() {
        motorLigado = false;
        acelerando = false;
      });
    }

    await _motor.stop();
  }

  void _mostrarErro(Object erro) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Erro no audio: $erro')));
  }

  @override
  void dispose() {
    _fase = 'desligado';
    _motor.dispose();
    super.dispose();
  }

  bool girar = true;
  static const rosa = Color(0xFFFF49B7);
  static const vermelho = Color(0xFFFF1019);
  static const ciano = Color(0xFF57E7F2);
  static const fundo = Color(0xFF0C1022);
  static const modelo =
      'assets/models/carros/onix_racing_gt_v8_parachoque_sem_fragmentos.glb';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        title: const Text('Garagem 3D | Neon Sunset'),
        backgroundColor: const Color(0xFF1A0E2B),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 145,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF5A164C),
                    Color(0xFFAE3267),
                    Color(0xFFFF904D),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _PalmeirasPainter()),
                  ),
                  const Positioned(
                    left: 16,
                    top: 18,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOVERIS  /  NEON SUNSET',
                          style: TextStyle(
                            color: Colors.white70,
                            letterSpacing: 2,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'ONIX RACING GT',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 25,
                            shadows: [Shadow(color: rosa, blurRadius: 12)],
                          ),
                        ),
                        Text(
                          'PRETO  +  VERMELHO INTENSO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 380,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(
                  color: vermelho.withValues(alpha: 0.7),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: ModelViewer(
                key: ValueKey(girar),
                src: modelo,
                alt: 'Chevrolet Onix preto com faixas vermelhas e aerofolio GT em 3D',
                backgroundColor: const Color(0xFF151725),
                ar: false,
                autoRotate: girar,
                cameraControls: true,
                disableZoom: false,
                disablePan: true,
                shadowIntensity: 1,
                exposure: 1.35,
                cameraOrbit: '35deg 68deg auto',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Arraste para girar em 360° e use dois dedos para aproximar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            SwitchListTile.adaptive(
              title: const Text(
                'Rotacao automatica',
                style: TextStyle(color: Colors.white),
              ),
              activeThumbColor: ciano,
              value: girar,
              onChanged: (v) => setState(() => girar = v),
            ),
            const SizedBox(height: 12),
            const Text(
              'SOM DO MOTOR',
              style: TextStyle(
                color: Color(0xFFFF1019),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: motorLigado ? null : _ligarMotor,
                  icon: const Icon(Icons.power_settings_new),
                  label: const Text('Ligar motor'),
                ),
                OutlinedButton.icon(
                  onPressed: motorLigado && !acelerando ? _acelerar : null,
                  icon: const Icon(Icons.speed),
                  label: const Text('Acelerar'),
                ),
                OutlinedButton.icon(
                  onPressed: motorLigado ? _desligarMotor : null,
                  icon: const Icon(Icons.stop_circle),
                  label: const Text('Desligar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(color: Color(0xFF493453)),
            const Text(
              'Onix Racing GT  •  Modelo 3D aprovado',
              style: TextStyle(color: rosa, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Carroceria preta, faixas vermelhas, aerofolio GT e para-choque esportivo. '
              'Esta tela apresenta o modelo; a cor e os acessorios estao integrados ao GLB.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _PalmeirasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sombra = const Color(0xFF240F35);
    final stroke = Paint()
      ..color = sombra
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(
      Offset(w * .80, h * .47),
      h * .31,
      Paint()..color = const Color(0xFFFFD48D).withValues(alpha: .75),
    );
    for (final side in [-1.0, 1.0]) {
      final x = side < 0 ? 18.0 : w - 25.0;
      final top = Offset(x + (side < 0 ? 34 : -34), 33);
      final path = Path()
        ..moveTo(x, h)
        ..quadraticBezierTo(x + (side < 0 ? 11 : -11), h * .53, top.dx, top.dy);
      canvas.drawPath(path, stroke);
      for (var i = 0; i < 7; i++) {
        final a = (i / 6) * math.pi * 1.65 - math.pi * .83;
        final end = Offset(
          top.dx + math.cos(a) * 64,
          top.dy + math.sin(a) * 43,
        );
        canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..quadraticBezierTo(
              (top.dx + end.dx) / 2,
              math.min(top.dy, end.dy) - 14,
              end.dx,
              end.dy,
            ),
          stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
