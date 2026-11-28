import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Estatísticas das até 500 sessões mais recentes do usuário autenticado.
/// Dados consultados diretamente com JWT do jogador e políticas RLS do Supabase.
class EstatisticasChatV4 extends StatefulWidget {
  const EstatisticasChatV4({super.key});

  @override
  State<EstatisticasChatV4> createState() => _EstatisticasChatV4State();
}

class _EstatisticasChatV4State extends State<EstatisticasChatV4> {
  static const Color _cor = Color(0xFF5FD4EC);
  bool _carregando = true;
  String? _erro;
  int _total = 0;
  int _minutos = 0;
  int _pausas = 0;
  final Map<String, int> _jogos = {};
  final Map<String, int> _plataformas = {};
  final Map<String, int> _dias = {};

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid == null) throw StateError('Entre na sua conta para ver as estatísticas.');
      final perfil = await client
          .from('dim_usuario')
          .select('id_usuario')
          .eq('auth_user_id', uid)
          .maybeSingle();
      if (perfil == null) throw StateError('Perfil do jogador não encontrado.');
      final dados = await client
          .from('fato_ia')
          .select('inicio,nome_jogo_original,plataforma,duracao_minutos,quantidade_pausas')
          .eq('id_usuario', perfil['id_usuario'])
          .order('inicio', ascending: false)
          .limit(500);
      if (!mounted || client.auth.currentUser?.id != uid) return;
      final jogos = <String, int>{};
      final plataformas = <String, int>{};
      final dias = <String, int>{};
      var minutos = 0;
      var pausas = 0;
      final hoje = DateTime.now();
      final inicioPeriodo = DateTime(hoje.year, hoje.month, hoje.day).subtract(const Duration(days: 6));
      for (var i = 0; i < 7; i++) {
        final dia = inicioPeriodo.add(Duration(days: i));
        dias[_chaveDia(dia)] = 0;
      }
      for (final registro in dados) {
        final tempo = ((registro['duracao_minutos'] as num?)?.toDouble() ?? 0).round().clamp(0, 1440).toInt();
        final pausa = ((registro['quantidade_pausas'] as num?)?.toInt() ?? 0).clamp(0, 10000).toInt();
        minutos += tempo;
        pausas += pausa;
        final jogo = (registro['nome_jogo_original'] as String?)?.trim();
        final nome = jogo == null || jogo.isEmpty ? 'Não identificado' : jogo;
        jogos[nome] = (jogos[nome] ?? 0) + tempo;
        final plataforma = (registro['plataforma'] as String?)?.trim();
        final tipo = plataforma == null || plataforma.isEmpty ? 'Não identificada' : plataforma;
        plataformas[tipo] = (plataformas[tipo] ?? 0) + tempo;
        final valorInicio = registro['inicio'];
        final data = valorInicio == null ? null : DateTime.tryParse(valorInicio.toString())?.toLocal();
        if (data != null) {
          final chave = _chaveDia(data);
          if (dias.containsKey(chave)) dias[chave] = dias[chave]! + tempo;
        }
      }
      setState(() {
        _total = dados.length;
        _minutos = minutos;
        _pausas = pausas;
        _jogos..clear()..addAll(jogos);
        _plataformas..clear()..addAll(plataformas);
        _dias..clear()..addAll(dias);
        _carregando = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _erro = e is StateError ? e.message : 'Não foi possível carregar as estatísticas. Verifique a conexão e as permissões.';
          _carregando = false;
        });
      }
    }
  }

  String _chaveDia(DateTime data) => '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}';
  String _horas(int min) => '${(min / 60).toStringAsFixed(1)} h';

  Widget _indicador(String titulo, String valor, IconData icone) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Icon(icone, color: _cor),
              const SizedBox(height: 7),
              Text(valor, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              Text(titulo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
            ]),
          ),
        ),
      );

  Widget _grafico(String titulo, Map<String, int> valores, {int limite = 6}) {
    final itens = valores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final selecionados = itens.take(limite).toList();
    final maior = selecionados.isEmpty ? 1 : selecionados.first.value.clamp(1, 1000000000).toInt();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (selecionados.isEmpty) const Text('Sem dados registrados.'),
          for (final item in selecionados) ...[
            Row(children: [
              Expanded(child: Text(item.key, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text(_horas(item.value)),
            ]),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (item.value / maior).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(_cor),
              ),
            ),
            const SizedBox(height: 13),
          ],
        ]),
      ),
    );
  }

  Widget _evolucao() {
    final maximo = _dias.values.fold<int>(1, (a, b) => b > a ? b : a);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tempo por dia — últimos 7 dias', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 155,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final dia in _dias.entries)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text('${dia.value}m', style: const TextStyle(fontSize: 10)),
                        const SizedBox(height: 5),
                        Container(
                          height: 100 * dia.value / maximo,
                          decoration: BoxDecoration(color: _cor, borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(height: 5),
                        Text(dia.key, style: const TextStyle(fontSize: 10)),
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Estatísticas ANHANGÁ'),
          actions: [IconButton(onPressed: _carregando ? null : _carregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
        ),
        body: _carregando
            ? const Center(child: CircularProgressIndicator())
            : _erro != null
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_erro!, textAlign: TextAlign.center)))
                : RefreshIndicator(
                    onRefresh: _carregar,
                    child: ListView(padding: const EdgeInsets.all(12), children: [
                      const Text('Resumo das sessões', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 9),
                      Row(children: [
                        _indicador('Partidas', '$_total', Icons.sports_esports),
                        _indicador('Tempo', _horas(_minutos), Icons.timer),
                        _indicador('Pausas', '$_pausas', Icons.self_improvement),
                      ]),
                      _evolucao(),
                      _grafico('Jogos por tempo jogado', _jogos),
                      _grafico('Tempo por plataforma', _plataformas),
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text('Os indicadores consideram até 500 sessões recentes acessíveis à sua conta. Jogos sem nome aparecem como “Não identificado”. O gráfico diário utiliza o horário local do aparelho.', style: TextStyle(fontSize: 12)),
                      ),
                    ]),
                  ),
      );
}
