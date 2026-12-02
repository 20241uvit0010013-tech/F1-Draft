import 'package:flutter/material.dart';

import '../data/fotos.dart';
import '../data/fotos_web.dart';
import '../models/modelos.dart';
import '../theme/f1_tema.dart';

/// Canto cortado em diagonal (topo direito e base esquerda), como as formas
/// angulares do visual da F1.
ShapeBorder formaAngular({double r = 18, Color? borda, double larg = 1.2}) => BeveledRectangleBorder(
      borderRadius: BorderRadius.only(topRight: Radius.circular(r), bottomLeft: Radius.circular(r)),
      side: borda == null ? BorderSide.none : BorderSide(color: borda, width: larg),
    );

/// Selo do overall nas cores do cronometrado (roxo / verde / amarelo).
class SeloOverall extends StatelessWidget {
  const SeloOverall(this.valor, {super.key, this.tam = 26});
  final int valor;
  final double tam;

  @override
  Widget build(BuildContext context) {
    final c = corDoOverall(valor);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.skewX(-0.2),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: tam * 0.32, vertical: tam * 0.08),
        color: c,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.skewX(0.2),
          child: Text('$valor', style: titulo(tam, cor: textoSobre(c))),
        ),
      ),
    );
  }
}

/// Foto da carta. Ordem de prioridade:
///   1) o que você colocou em kFotos (fotos.dart): link ou asset;
///   2) a foto achada na web (Wikipédia / Wikimedia Commons), se ligada;
///   3) as iniciais (ou um ícone, no caso dos carros).
class FotoCarta extends StatelessWidget {
  const FotoCarta(this.c, {super.key});
  final Carta c;

  Widget _vazio() => Container(
        alignment: Alignment.center,
        color: tom(Cor.carbono, 0.35),
        child: c.tipo == Tipo.carro
            ? Icon(Icons.directions_car_filled_outlined, size: 56, color: tom(Cor.branco, 0.28))
            : Text(c.sigla, style: titulo(44, cor: tom(Cor.branco, 0.28))),
      );

  Widget _imagem(String url) {
    Widget erro(BuildContext context, Object error, StackTrace? stack) => _vazio();
    if (url.startsWith('http')) {
      return Image.network(url, fit: BoxFit.cover, alignment: Alignment.topCenter, errorBuilder: erro);
    }
    return Image.asset(url, fit: BoxFit.cover, alignment: Alignment.topCenter, errorBuilder: erro);
  }

  @override
  Widget build(BuildContext context) {
    final manual = kFotos[c.id] ?? '';
    if (manual.isNotEmpty) return _imagem(manual);
    if (!kBuscarFotosNaWeb) return _vazio();
    return FutureBuilder<String?>(
      future: fotoDaWeb(c),
      builder: (context, snap) {
        final url = snap.data;
        return url == null ? _vazio() : _imagem(url);
      },
    );
  }
}

/// Carta do draft.
class CartaWidget extends StatelessWidget {
  const CartaWidget(this.c, {super.key, this.aoTocar});
  final Carta c;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final forma = formaAngular(borda: tom(c.cor, 0.9), larg: 1.5);
    return GestureDetector(
      onTap: aoTocar,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: forma,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tom(c.cor, 0.45), Cor.painel],
          ),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: forma),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FotoCarta(c),
                    Positioned(left: 8, top: 8, child: SeloOverall(c.overall)),
                    Positioned(right: 10, top: 6, child: Text(c.bandeiraPais, style: const TextStyle(fontSize: 20))),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.nome, maxLines: 2, overflow: TextOverflow.ellipsis, style: titulo(15)),
                    const SizedBox(height: 2),
                    Text(c.subtitulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: texto(12, cor: Cor.cinza)),
                  ],
                ),
              ),
              Container(height: 4, color: c.cor),
            ],
          ),
        ),
      ),
    );
  }
}

class BarraAtributo extends StatelessWidget {
  const BarraAtributo(this.rotulo, this.valor, {super.key});
  final String rotulo;
  final int valor;

  @override
  Widget build(BuildContext context) {
    final f = ((valor - 50) / 50).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 118, child: Text(rotulo, style: texto(14, cor: Cor.cinza))),
          Expanded(
            child: Stack(
              children: [
                Container(height: 8, color: Cor.borda),
                FractionallySizedBox(
                  widthFactor: f,
                  child: Container(height: 8, color: corDoOverall(valor)),
                ),
              ],
            ),
          ),
          SizedBox(width: 36, child: Text('$valor', textAlign: TextAlign.right, style: titulo(15))),
        ],
      ),
    );
  }
}

/// Abre os detalhes de uma carta. Com [aoContratar], mostra o botão de escolher.
Future<void> abrirDetalhe(BuildContext context, Carta c, {VoidCallback? aoContratar}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Cor.painel,
    builder: (_) => _Detalhe(c, aoContratar),
  );
}

class _Detalhe extends StatelessWidget {
  const _Detalhe(this.c, this.aoContratar);
  final Carta c;
  final VoidCallback? aoContratar;

  @override
  Widget build(BuildContext context) {
    final hab = c.habilidades;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 112,
                  height: 140,
                  child: ClipPath(
                    clipper: ShapeBorderClipper(shape: formaAngular()),
                    child: FotoCarta(c),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SeloOverall(c.overall, tam: 38),
                      const SizedBox(height: 10),
                      Text(c.nome, style: titulo(24)),
                      const SizedBox(height: 6),
                      if (c.nomePais.isNotEmpty)
                        Text('${c.bandeiraPais}  ${c.nomePais}', style: texto(15, cor: Cor.cinza)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(width: 10, height: 10, color: c.cor),
                          const SizedBox(width: 8),
                          Expanded(child: Text(c.subtitulo, style: texto(15))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hab.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final h in hab)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(border: Border.all(color: Cor.roxo)),
                      child: Text(h, style: texto(13, peso: FontWeight.w600)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            for (var i = 0; i < c.attrs.length; i++) BarraAtributo(c.rotulos[i], c.attrs[i]),
            const SizedBox(height: 14),
            for (final e in c.info.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 118, child: Text(e.key, style: texto(14, cor: Cor.cinza))),
                    Expanded(child: Text(e.value, style: texto(14, peso: FontWeight.w600))),
                  ],
                ),
              ),
            if (aoContratar != null) ...[
              const SizedBox(height: 22),
              BotaoF1(
                'Contratar',
                aoTocar: () {
                  Navigator.pop(context);
                  aoContratar!();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
