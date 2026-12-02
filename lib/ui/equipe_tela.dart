import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../theme/f1_tema.dart';
import 'cartas.dart';
import 'temporada_tela.dart';

class EquipeTela extends StatefulWidget {
  const EquipeTela({super.key, required this.modo, required this.time, required this.catalogo});
  final Modo modo;
  final Time time;
  final Catalogo catalogo;

  @override
  State<EquipeTela> createState() => _EquipeTelaState();
}

class _EquipeTelaState extends State<EquipeTela> {
  final _nome = TextEditingController(text: 'Minha Equipe');
  late final List<Time> _rivais = widget.catalogo.rivais.map((e) => Time.de(e, widget.catalogo)).toList();

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  String _veredito(int pos, int total) {
    if (pos == 1) return 'Melhor equipe do grid. É favorita ao título.';
    if (pos <= 3) return 'Equipe de pódio. Vai brigar lá na frente.';
    if (pos <= (total / 2).ceil()) return 'Boa equipe de meio de tabela.';
    return 'Equipe de fundo de grid. Vai precisar de sorte na pista.';
  }

  void _simular() {
    final nome = _nome.text.trim();
    widget.time.nome = nome.isEmpty ? 'Minha Equipe' : nome;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TemporadaTela(meu: widget.time, rivais: _rivais)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.time;
    final pos = 1 + _rivais.where((r) => r.overall > t.overall).length;
    final total = _rivais.length + 1;
    final cor = corDoOverall(t.overall);

    final linhas = <(String, Carta)>[
      ('Piloto', t.pilotos[0]),
      ('Piloto', t.pilotos[1]),
      ('Reserva', t.reservas[0]),
      ('Reserva', t.reservas[1]),
      ('Eng. de ${t.pilotos[0].nome.split(' ').last}', t.engenheiros[0]),
      ('Eng. de ${t.pilotos[1].nome.split(' ').last}', t.engenheiros[1]),
      ('Chefe', t.chefe),
      ('Carro', t.carro),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Sua equipe')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          TextField(
            controller: _nome,
            style: titulo(28),
            maxLength: 24,
            decoration: InputDecoration(
              hintText: 'Nome da equipe',
              counterText: '',
              border: InputBorder.none,
              hintStyle: titulo(28, cor: Cor.cinza),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.skewX(-0.2),
                child: Container(
                  width: 124,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: cor,
                  alignment: Alignment.center,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.skewX(0.2),
                    child: Text('${t.overall}', style: titulo(64, cor: textoSobre(cor), peso: FontWeight.w900)),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Overall da equipe', style: texto(15, cor: Cor.cinza)),
                    const SizedBox(height: 4),
                    Text('Química +${t.quimica.toStringAsFixed(1)}', style: titulo(20)),
                    const SizedBox(height: 4),
                    Text('Ficaria em ${pos}º de $total no grid', style: texto(16)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_veredito(pos, total), style: texto(16, cor: Cor.cinza)),
          const SizedBox(height: 20),
          for (final (papel, c) in linhas) _LinhaElenco(papel: papel, c: c),
          const SizedBox(height: 26),
          BotaoF1('Simular temporada', aoTocar: _simular),
          const SizedBox(height: 14),
          BotaoF1(
            'Novo draft',
            contorno: true,
            cor: Cor.cinza,
            aoTocar: () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ],
      ),
    );
  }
}

class _LinhaElenco extends StatelessWidget {
  const _LinhaElenco({required this.papel, required this.c});
  final String papel;
  final Carta c;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => abrirDetalhe(context, c),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(color: Cor.painel, border: Border(left: BorderSide(color: c.cor, width: 4))),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            SeloOverall(c.overall, tam: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.nome, style: titulo(16), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(c.subtitulo, style: texto(13, cor: Cor.cinza), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Text(papel, style: texto(13, cor: Cor.cinza)),
          ],
        ),
      ),
    );
  }
}
