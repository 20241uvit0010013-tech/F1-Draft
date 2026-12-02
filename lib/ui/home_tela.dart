import 'package:flutter/material.dart';

import '../models/modelos.dart';
import '../theme/f1_tema.dart';
import 'cartas.dart';
import 'draft_tela.dart';

class HomeTela extends StatelessWidget {
  const HomeTela({super.key});

  void _abrir(BuildContext context, Modo modo) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DraftTela(modo)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              // Faixas de velocidade inclinadas.
              Row(
                children: [
                  for (final w in [56.0, 34.0, 18.0])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Transform(
                        transform: Matrix4.skewX(-0.45),
                        child: Container(width: w, height: 12, color: Cor.vermelho),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('GRID', style: titulo(78, peso: FontWeight.w900, espaco: -1)),
              Text('DRAFT', style: titulo(78, peso: FontWeight.w900, espaco: -1)),
              const SizedBox(height: 14),
              Text(
                'Contrate pilotos, reservas, engenheiros, um chefe e um carro. Depois leve a equipe para a pista.',
                style: texto(17, cor: Cor.cinza, altura: 1.35),
              ),
              const Spacer(),
              _ModoCard(
                nome: 'Temporada 2026',
                descricao: 'O grid de 11 equipes, com todo mundo que está na F1 agora.',
                cor: Cor.vermelho,
                aoTocar: () => _abrir(context, Modo.atual),
              ),
              const SizedBox(height: 14),
              _ModoCard(
                nome: 'Lendas',
                descricao: 'Campeões, engenheiros, chefes e carros de toda a história.',
                cor: Cor.ouro,
                aoTocar: () => _abrir(context, Modo.lendas),
              ),
              const SizedBox(height: 14),
              Text('Fotos: Wikipédia e Wikimedia Commons (licenças livres)', style: texto(12, cor: Cor.cinza)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModoCard extends StatelessWidget {
  const _ModoCard({required this.nome, required this.descricao, required this.cor, required this.aoTocar});
  final String nome, descricao;
  final Color cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Cor.painel,
      shape: formaAngular(r: 22, borda: cor, larg: 2),
      child: InkWell(
        customBorder: formaAngular(r: 22),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome, style: titulo(26)),
                    const SizedBox(height: 4),
                    Text(descricao, style: texto(15, cor: Cor.cinza)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cor, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
