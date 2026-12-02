import 'dart:math';

import 'package:flutter/painting.dart' show Color;

import '../data/dados_atuais.dart';
import '../data/dados_lendas.dart';
import '../models/modelos.dart';

Catalogo catalogoDe(Modo m) => m == Modo.atual ? catalogoAtual : catalogoLendas;

class Slot {
  Slot(this.tipo, this.rotulo);
  final SlotTipo tipo;
  final String rotulo;
  Carta? carta;
}

/// Estado de um draft: 8 escolhas (2 pilotos, 2 reservas, 2 engenheiros,
/// 1 chefe, 1 carro). Cada escolha mostra 4 opções sorteadas por faixas de
/// overall (uma de cada quartil), então sempre há uma decisão difícil.
class DraftEstado {
  DraftEstado(this.modo, [Random? r])
      : cat = catalogoDe(modo),
        rnd = r ?? Random() {
    _sortear();
  }

  final Modo modo;
  final Catalogo cat;
  final Random rnd;

  final slots = <Slot>[
    Slot(SlotTipo.piloto, 'Piloto 1'),
    Slot(SlotTipo.piloto, 'Piloto 2'),
    Slot(SlotTipo.reserva, 'Reserva 1'),
    Slot(SlotTipo.reserva, 'Reserva 2'),
    Slot(SlotTipo.engenheiro, 'Engenheiro 1'),
    Slot(SlotTipo.engenheiro, 'Engenheiro 2'),
    Slot(SlotTipo.chefe, 'Chefe'),
    Slot(SlotTipo.carro, 'Carro'),
  ];

  int atual = 0;
  int trocas = 2;
  List<Carta> opcoes = [];

  bool get completo => atual >= slots.length;

  /// Texto do que está sendo escolhido agora.
  String get pergunta {
    if (completo) return 'Equipe completa';
    final s = slots[atual];
    return switch (s.tipo) {
      SlotTipo.piloto => 'Escolha o ${s.rotulo.toLowerCase()}',
      SlotTipo.reserva => 'Escolha o ${s.rotulo.toLowerCase()}',
      SlotTipo.engenheiro => 'Engenheiro de ${_pilotoDoEngenheiro(atual)?.nome ?? 'um piloto'}',
      SlotTipo.chefe => 'Escolha o chefe de equipe',
      SlotTipo.carro => 'Escolha o carro',
    };
  }

  // Os slots de engenheiro 4 e 5 acompanham os pilotos 0 e 1.
  Carta? _pilotoDoEngenheiro(int i) => slots[i - 4].carta;

  List<Carta> _pool(SlotTipo t) {
    final usados = {
      for (final s in slots)
        if (s.carta != null) s.carta!.id,
    };
    final base = switch (t) {
      SlotTipo.piloto => cat.pilotos,
      SlotTipo.reserva => cat.reservas,
      SlotTipo.engenheiro => cat.engenheiros,
      SlotTipo.chefe => cat.chefes,
      SlotTipo.carro => cat.carros,
    };
    return base.where((c) => !usados.contains(c.id)).toList();
  }

  void _sortear() {
    if (completo) return;
    final s = slots[atual];
    final pool = _pool(s.tipo)..sort((a, b) => b.overall.compareTo(a.overall));
    if (pool.length <= 4) {
      opcoes = [...pool]..shuffle(rnd);
      return;
    }
    final n = pool.length;
    final res = <Carta>[];
    for (var q = 0; q < 4; q++) {
      final ini = (n * q / 4).floor();
      final fim = (n * (q + 1) / 4).floor();
      if (fim > ini) res.add(pool[ini + rnd.nextInt(fim - ini)]);
    }
    // Chance de aparecer o engenheiro que trabalha de verdade com o piloto
    // escolhido (dá química), no lugar da opção mais fraca.
    if (s.tipo == SlotTipo.engenheiro && res.length == 4) {
      final p = _pilotoDoEngenheiro(atual);
      final par = pool.where((c) => p != null && c.parceiro == p.id).toList();
      if (par.isNotEmpty && !res.contains(par.first) && rnd.nextBool()) res[3] = par.first;
    }
    res.shuffle(rnd);
    opcoes = res;
  }

  void trocarOpcoes() {
    if (trocas <= 0 || completo) return;
    trocas--;
    _sortear();
  }

  void escolher(Carta c) {
    if (completo) return;
    slots[atual].carta = c;
    atual++;
    _sortear();
  }

  Time montar(String nome) => Time(
        nome: nome,
        cor: const Color(0xFFFFFFFF),
        pilotos: [slots[0].carta!, slots[1].carta!],
        reservas: [slots[2].carta!, slots[3].carta!],
        engenheiros: [slots[4].carta!, slots[5].carta!],
        chefe: slots[6].carta!,
        carro: slots[7].carta!,
        meu: true,
      );
}
