import 'dart:math';

import 'package:flutter/material.dart';

import '../game/simulador.dart';
import '../models/modelos.dart';
import '../theme/f1_tema.dart';
import 'corrida_tela.dart';
import 'torre.dart';

class _LinhaPiloto {
  _LinhaPiloto(this.piloto, this.time);
  final Carta piloto;
  final Time time;
  int pontos = 0;
}

class TemporadaTela extends StatefulWidget {
  const TemporadaTela({super.key, required this.meu, required this.rivais});
  final Time meu;
  final List<Time> rivais;

  @override
  State<TemporadaTela> createState() => _TemporadaTelaState();
}

class _TemporadaTelaState extends State<TemporadaTela> {
  final _rnd = Random();
  late final List<Time> _times = [widget.meu, ...widget.rivais];
  final _corridas = <Corrida>[];
  final _ptsEquipe = <String, int>{};
  final _pilotos = <String, _LinhaPiloto>{};

  bool get _fim => _corridas.length == kCalendario.length;

  Future<void> _proxima() async {
    final (nome, chanceChuva, voltas) = kCalendario[_corridas.length];
    final c = simular(nome, _rnd.nextDouble() < chanceChuva, voltas, _times, _rnd);
    // Corrida ao vivo; ao voltar (ou ao pular), o resultado entra no campeonato.
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CorridaTela(c)));
    if (!mounted) return;
    setState(() {
      _corridas.add(c);
      for (final r in c.resultado) {
        _ptsEquipe[r.time.nome] = (_ptsEquipe[r.time.nome] ?? 0) + r.pontos;
        final k = '${r.time.nome}|${r.piloto.id}';
        (_pilotos[k] ??= _LinhaPiloto(r.piloto, r.time)).pontos += r.pontos;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final equipes = [..._times]..sort((a, b) => (_ptsEquipe[b.nome] ?? 0).compareTo(_ptsEquipe[a.nome] ?? 0));
    final pilotos = _pilotos.values.toList()..sort((a, b) => b.pontos.compareTo(a.pontos));
    final ultima = _corridas.isEmpty ? null : _corridas.last;

    return Scaffold(
      appBar: AppBar(title: Text('Temporada  ${_corridas.length}/${kCalendario.length}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (_corridas.isEmpty)
            Text(
              '${kCalendario.length} Grandes Prêmios. Pontuam os 10 primeiros. Chuva, abandonos e a entrada dos '
              'reservas mudam o jogo, então nem sempre o melhor carro vence.',
              style: texto(16, cor: Cor.cinza, altura: 1.35),
            ),
          if (_fim) _Campeao(equipes: equipes, pilotos: pilotos, meu: widget.meu),
          if (ultima != null) ...[
            const SizedBox(height: 18),
            Text(ultima.nome + (ultima.chuva ? ' (chuva)' : ''), style: titulo(22)),
            const SizedBox(height: 8),
            for (var i = 0; i < ultima.resultado.length; i++)
              if (i < 10 || ultima.resultado[i].time.meu)
                LinhaTorre(
                  pos: ultima.resultado[i].abandonou ? null : i + 1,
                  cor: ultima.resultado[i].time.cor,
                  nome: ultima.resultado[i].piloto.nome,
                  sub: ultima.resultado[i].time.nome,
                  valor: ultima.resultado[i].abandonou
                      ? 'abandonou'
                      : (ultima.resultado[i].pontos > 0 ? '+${ultima.resultado[i].pontos}' : ''),
                  destaque: ultima.resultado[i].time.meu,
                ),
          ],
          if (_corridas.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text('Construtores', style: titulo(22)),
            const SizedBox(height: 8),
            for (var i = 0; i < equipes.length; i++)
              LinhaTorre(
                pos: i + 1,
                cor: equipes[i].cor,
                nome: equipes[i].nome,
                valor: '${_ptsEquipe[equipes[i].nome] ?? 0}',
                destaque: equipes[i].meu,
              ),
            const SizedBox(height: 26),
            Text('Pilotos', style: titulo(22)),
            const SizedBox(height: 8),
            for (var i = 0; i < pilotos.length && i < 10; i++)
              LinhaTorre(
                pos: i + 1,
                cor: pilotos[i].time.cor,
                nome: pilotos[i].piloto.nome,
                sub: pilotos[i].time.nome,
                valor: '${pilotos[i].pontos}',
                destaque: pilotos[i].time.meu,
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _fim
              ? BotaoF1('Novo draft', aoTocar: () => Navigator.popUntil(context, (r) => r.isFirst))
              : BotaoF1(
                  _corridas.isEmpty
                      ? 'Largar: ${kCalendario[0].$1}'
                      : 'Próximo: ${kCalendario[_corridas.length].$1}',
                  aoTocar: _proxima,
                ),
        ),
      ),
    );
  }
}

class _Campeao extends StatelessWidget {
  const _Campeao({required this.equipes, required this.pilotos, required this.meu});
  final List<Time> equipes;
  final List<_LinhaPiloto> pilotos;
  final Time meu;

  @override
  Widget build(BuildContext context) {
    final campea = equipes.first;
    final posMinha = equipes.indexOf(meu) + 1;
    final ganhou = campea.meu;
    final fundo = ganhou ? Cor.roxo : Cor.painel2;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(18),
      color: fundo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ganhou ? 'Sua equipe é campeã!' : 'Campeã de construtores: ${campea.nome}', style: titulo(24)),
          const SizedBox(height: 6),
          Text(
            ganhou
                ? 'Seus pilotos, engenheiros, chefe e carro levaram o troféu de construtores.'
                : '${meu.nome} terminou em ${posMinha}º. Que tal um novo draft?',
            style: texto(16),
          ),
          if (pilotos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Campeão de pilotos: ${pilotos.first.piloto.nome} (${pilotos.first.pontos} pts)', style: texto(15, cor: Cor.cinza)),
          ],
        ],
      ),
    );
  }
}
