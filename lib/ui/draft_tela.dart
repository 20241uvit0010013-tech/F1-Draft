import 'package:flutter/material.dart';

import '../game/draft.dart';
import '../models/modelos.dart';
import '../theme/f1_tema.dart';
import 'cartas.dart';
import 'equipe_tela.dart';

class DraftTela extends StatefulWidget {
  const DraftTela(this.modo, {super.key});
  final Modo modo;

  @override
  State<DraftTela> createState() => _DraftTelaState();
}

class _DraftTelaState extends State<DraftTela> {
  late final DraftEstado d = DraftEstado(widget.modo);

  void _contratar(Carta c) {
    setState(() => d.escolher(c));
    if (d.completo) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EquipeTela(modo: widget.modo, time: d.montar('Minha Equipe'), catalogo: d.cat),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo0 = widget.modo == Modo.atual ? 'Draft da temporada 2026' : 'Draft de lendas';
    return Scaffold(
      appBar: AppBar(title: Text(titulo0)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.25,
              children: [
                for (var i = 0; i < d.slots.length; i++)
                  _SlotTile(
                    rotulo: d.slots[i].rotulo,
                    carta: d.slots[i].carta,
                    ativo: i == d.atual,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
            child: Row(
              children: [
                Expanded(child: Text(d.pergunta, style: titulo(21))),
                TextButton(
                  onPressed: d.trocas > 0 ? () => setState(d.trocarOpcoes) : null,
                  child: Text('Trocar opções (${d.trocas})', style: texto(15, cor: d.trocas > 0 ? Cor.branco : Cor.cinza)),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.74,
              children: [
                for (final c in d.opcoes)
                  CartaWidget(
                    c,
                    aoTocar: () => abrirDetalhe(context, c, aoContratar: () => _contratar(c)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({required this.rotulo, required this.carta, required this.ativo});
  final String rotulo;
  final Carta? carta;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final c = carta;
    final realce = ativo ? const BorderSide(color: Cor.vermelho, width: 1.6) : BorderSide.none;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Cor.painel,
        border: Border(
          left: BorderSide(color: c?.cor ?? Cor.borda, width: 4),
          top: realce,
          right: realce,
          bottom: realce,
        ),
      ),
      child: c == null
          ? Align(
              alignment: Alignment.centerLeft,
              child: Text(rotulo, style: texto(12, cor: ativo ? Cor.branco : Cor.cinza), maxLines: 2),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${c.overall}', style: titulo(19, cor: corDoOverall(c.overall))),
                Text(c.nome.split(' ').last, style: texto(12), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
    );
  }
}
