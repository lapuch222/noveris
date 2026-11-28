import 'package:flutter/material.dart';
import 'tema_edicoes.dart';

class EdicoesVisualPage extends StatelessWidget {
  const EdicoesVisualPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<EdicaoVisual>(
      valueListenable: TemaEdicoes.edicao,
      builder: (context, atual, _) => Scaffold(
        appBar: AppBar(title: const Text('Edições de Visual')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Escolha a aparência do ANHANGÁ. A edição será lembrada na próxima abertura.'),
          const SizedBox(height: 20),
          _opcao(context, EdicaoVisual.original, 'ANHANGÁ Original',
              'Cervo branco e iluminação azul-ciano.', const Color(0xFF5FD4EC), atual),
          const SizedBox(height: 16),
          _opcao(context, EdicaoVisual.neonSunset, 'Neon Sunset Edition',
              'Cervo holográfico, palmeiras, pôr do sol e neon tropical.',
              const Color(0xFFFF40C8), atual),
          const SizedBox(height: 16),
          const Text('As preferências de acessibilidade continuam independentes da edição visual.'),
        ]),
      ),
    );
  }

  Widget _opcao(BuildContext context, EdicaoVisual edicao, String nome,
      String descricao, Color cor, EdicaoVisual atual) {
    final equipada = edicao == atual;
    return Card(
      color: cor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: equipada ? cor : Colors.white24, width: equipada ? 2 : 1)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nome, style: TextStyle(color: cor, fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8), Text(descricao),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: equipada ? null : () async {
              await TemaEdicoes.equipar(edicao);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$nome equipada! A abertura mudará na próxima inicialização.')));
              }
            },
            icon: Icon(equipada ? Icons.check_circle : Icons.palette),
            label: Text(equipada ? 'Equipada' : 'Equipar visual'),
          ),
        ],
      )),
    );
  }
}
