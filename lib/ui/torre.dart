import 'package:flutter/material.dart';

import '../theme/f1_tema.dart';

/// Linha no estilo da torre de cronometragem (barra da cor da equipe à esquerda).
class LinhaTorre extends StatelessWidget {
  const LinhaTorre({
    super.key,
    this.pos,
    required this.cor,
    required this.nome,
    this.sub,
    required this.valor,
    this.destaque = false,
    this.variacao,
    this.apagada = false,
  });

  final int? pos;
  final Color cor;
  final String nome;
  final String? sub;
  final String valor;
  final bool destaque;

  /// Posições ganhas (+) ou perdidas (-) desde o quadro anterior.
  final int? variacao;

  /// Piloto que abandonou.
  final bool apagada;

  @override
  Widget build(BuildContext context) {
    final v = variacao;
    final corTexto = apagada ? Cor.cinza : Cor.branco;
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      height: 44,
      decoration: BoxDecoration(
        color: destaque ? tom(Cor.vermelho, 0.22) : Cor.painel,
        border: Border(left: BorderSide(color: apagada ? Cor.borda : cor, width: 4)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          SizedBox(width: 30, child: Text(pos == null ? '–' : '$pos', style: titulo(17, cor: Cor.cinza))),
          Expanded(
            child: Row(
              children: [
                Flexible(child: Text(nome, style: titulo(16, cor: corTexto), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (sub != null) ...[
                  const SizedBox(width: 8),
                  Flexible(child: Text(sub!, style: texto(13, cor: Cor.cinza), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ],
            ),
          ),
          if (v != null && v != 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                v > 0 ? '▲$v' : '▼${-v}',
                style: texto(13, cor: v > 0 ? Cor.verde : Cor.vermelho, peso: FontWeight.w700),
              ),
            ),
          Text(valor, style: titulo(16, cor: valor.startsWith('+') ? Cor.verde : corTexto)),
        ],
      ),
    );
  }
}
