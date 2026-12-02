import 'dart:async';

import 'package:flutter/material.dart';

import '../game/simulador.dart';
import '../theme/f1_tema.dart';
import 'torre.dart';

/// Corrida ao vivo: começa no grid de largada, mostra as posições mudando
/// ao longo das voltas, os abandonos e termina com a pontuação do GP.
class CorridaTela extends StatefulWidget {
  const CorridaTela(this.corrida, {super.key});
  final Corrida corrida;

  @override
  State<CorridaTela> createState() => _CorridaTelaState();
}

class _CorridaTelaState extends State<CorridaTela> {
  int _q = 0;
  Timer? _timer;

  int get _ultimo => widget.corrida.quadros.length - 1;
  bool get _acabou => _q >= _ultimo;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      if (!mounted || _q >= _ultimo) {
        t.cancel();
        return;
      }
      setState(() => _q++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pular() {
    _timer?.cancel();
    setState(() => _q = _ultimo);
  }

  String get _status {
    final c = widget.corrida;
    if (_q == 0) return 'Grid de largada';
    if (_acabou) return 'Bandeira quadriculada';
    final volta = (c.voltas * _q / _ultimo).round().clamp(1, c.voltas);
    return 'Volta $volta de ${c.voltas}';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.corrida;
    final ordem = c.quadros[_q];
    final anterior = _q > 0 ? c.quadros[_q - 1] : null;
    return Scaffold(
      appBar: AppBar(title: Text(c.nome)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(child: Text(_status, style: titulo(22))),
                if (c.chuva)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(border: Border.all(color: Cor.roxo)),
                    child: Text('Chuva', style: texto(14, peso: FontWeight.w600)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              itemCount: ordem.length,
              itemBuilder: (context, i) {
                final idx = ordem[i];
                final r = c.resultado[idx];
                final saiu = c.saiuNoQuadro[idx];
                final fora = saiu != null && _q >= saiu;
                final antes = anterior?.indexOf(idx);
                final ganhou = (antes == null || fora) ? null : antes - i;
                return LinhaTorre(
                  pos: fora ? null : i + 1,
                  cor: r.time.cor,
                  nome: r.piloto.nome,
                  sub: r.time.nome,
                  variacao: ganhou,
                  apagada: fora,
                  destaque: r.time.meu,
                  valor: fora ? 'abandonou' : (_acabou && r.pontos > 0 ? '+${r.pontos}' : ''),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _acabou
              ? BotaoF1('Ver o campeonato', aoTocar: () => Navigator.pop(context))
              : BotaoF1('Pular para o resultado', contorno: true, cor: Cor.cinza, aoTocar: _pular),
        ),
      ),
    );
  }
}
