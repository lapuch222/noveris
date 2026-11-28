import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NeonSunsetAbertura extends StatefulWidget {
  const NeonSunsetAbertura({super.key, required this.onEntrar});
  final VoidCallback onEntrar;

  @override
  State<NeonSunsetAbertura> createState() => _NeonSunsetAberturaState();
}

class _NeonSunsetAberturaState extends State<NeonSunsetAbertura> {
  late final WebViewController controller;
  bool entrando = false;

  void continuar() {
    if (entrando || !mounted) return;
    entrando = true;
    widget.onEntrar();
  }

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF10051E))
      ..addJavaScriptChannel('AnhangaFlutter',
          onMessageReceived: (_) => continuar());
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final html = await rootBundle.loadString(
          'assets/animacoes/anhanga_abertura_neon_sunset.html');
      if (!mounted) return;
      await controller.loadHtmlString(html);
    } catch (e) {
      debugPrint('Falha ao carregar abertura Neon Sunset: $e');
      if (mounted) continuar();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF10051E),
    body: WebViewWidget(controller: controller),
  );
}
