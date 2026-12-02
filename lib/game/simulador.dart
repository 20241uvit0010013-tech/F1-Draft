import 'dart:math';

import '../models/modelos.dart';

/// Pontuação do top 10.
const kPontos = [25, 18, 15, 12, 10, 8, 6, 4, 2, 1];

/// Calendário da temporada simulada: (nome, chance de chuva, voltas).
const kCalendario = [
  ('GP da Austrália', 0.10, 58),
  ('GP de Mônaco', 0.20, 78),
  ('GP da Grã-Bretanha', 0.30, 52),
  ('GP da Itália', 0.10, 53),
  ('GP de São Paulo', 0.35, 71),
  ('GP de Abu Dhabi', 0.05, 58),
];

/// Quantidade de quadros da corrida ao vivo: o 0 é o grid de largada e o
/// último é a bandeira quadriculada.
const kQuadros = 21;

class ResultadoPiloto {
  ResultadoPiloto(this.piloto, this.time, this.pontos, this.abandonou, this.largada);
  final Carta piloto;
  final Time time;
  final int pontos;
  final bool abandonou;
  final int largada;
}

class Corrida {
  Corrida(this.nome, this.chuva, this.voltas, this.resultado, this.quadros, this.saiuNoQuadro);
  final String nome;
  final bool chuva;
  final int voltas;

  /// Ordem de chegada (abandonos por último).
  final List<ResultadoPiloto> resultado;

  /// quadros[k] = índices de [resultado] na ordem da pista no quadro k.
  /// Quem já abandonou fica no fim da lista.
  final List<List<int>> quadros;

  /// Para cada índice de [resultado]: quadro em que abandonou (null = terminou).
  final List<int?> saiuNoQuadro;
}

class _Carro {
  _Carro(this.time, this.piloto, this.eng);
  final Time time;
  final Carta piloto;
  final Carta eng;
  double quali = 0;
  double ritmo = 0;
  bool abandonou = false;
  int saiu = 99;
}

// Quem abandonou depois fica na frente; empate decidido pelo ritmo (ordem estável).
int _cmpFora(_Carro a, _Carro b) {
  final d = b.saiu.compareTo(a.saiu);
  return d != 0 ? d : b.ritmo.compareTo(a.ritmo);
}

// Ruído aproximadamente normal com desvio padrão [s].
double _ruido(Random r, double s) => (r.nextDouble() + r.nextDouble() + r.nextDouble() - 1.5) * 2 * s;

/// Simula um GP. Cada piloto tem 4% de chance de ser substituído pelo reserva.
Corrida simular(String nome, bool chuva, int voltas, List<Time> times, Random r) {
  final grid = <_Carro>[];
  for (final t in times) {
    for (var i = 0; i < t.pilotos.length; i++) {
      var p = t.pilotos[i];
      if (t.reservas.isNotEmpty && r.nextDouble() < 0.04) {
        p = t.reservas[r.nextInt(t.reservas.length)];
      }
      grid.add(_Carro(t, p, t.engenheiros[i]));
    }
  }

  // Classificação: carro, habilidade na volta lançada, engenheiro e chefe.
  for (final c in grid) {
    c.quali = 0.45 * c.time.carro.overall +
        0.30 * c.piloto.attrs[1] +
        0.15 * c.eng.overall +
        0.10 * c.time.chefe.overall +
        c.time.quimica * 0.6 +
        _ruido(r, 2.0);
  }
  grid.sort((a, b) => b.quali.compareTo(a.quali));

  // Corrida: ritmo, consistência, pneus, largada, chuva e confiabilidade.
  for (var i = 0; i < grid.length; i++) {
    final c = grid[i];
    final a = c.piloto.attrs;
    var v = 0.36 * c.time.carro.overall +
        0.26 * a[0] +
        0.10 * a[5] +
        0.08 * a[7] +
        0.04 * a[3] +
        0.08 * c.eng.overall +
        0.08 * c.time.chefe.overall;
    v += c.time.quimica * 0.6;
    v += (grid.length - i) * 0.10 * (a[2] / 100);
    if (chuva) v += (a[6] - 88) * 0.45;
    v += _ruido(r, 3.2);
    c.ritmo = v;
    final pAbandono = (100 - c.time.carro.attrs[3]) / 100 * 0.14 * (chuva ? 1.5 : 1.0);
    c.abandonou = r.nextDouble() < pAbandono;
    if (c.abandonou) c.saiu = 1 + r.nextInt(kQuadros - 3);
  }

  // Ordem final: quem terminou por ritmo; quem abandonou por quem durou mais.
  final ordem = [...grid]
    ..sort((a, b) {
      if (a.abandonou != b.abandonou) return a.abandonou ? 1 : -1;
      if (a.abandonou) return _cmpFora(a, b);
      return b.ritmo.compareTo(a.ritmo);
    });

  final porCarro = <_Carro, int>{for (var i = 0; i < ordem.length; i++) ordem[i]: i};
  final largada = <_Carro, int>{for (var i = 0; i < grid.length; i++) grid[i]: i};

  final res = <ResultadoPiloto>[];
  for (var i = 0; i < ordem.length; i++) {
    final c = ordem[i];
    final pts = (!c.abandonou && i < kPontos.length) ? kPontos[i] : 0;
    res.add(ResultadoPiloto(c.piloto, c.time, pts, c.abandonou, largada[c]! + 1));
  }

  // Quadros da corrida ao vivo. O quadro 0 é o grid; a vantagem da posição de
  // largada some aos poucos e o ritmo real decide (o último quadro = resultado).
  final quadros = <List<int>>[
    [for (final c in grid) porCarro[c]!],
  ];
  for (var k = 1; k < kQuadros; k++) {
    final t = k / (kQuadros - 1);
    final correndo = <(_Carro, double)>[];
    final fora = <_Carro>[];
    for (final c in grid) {
      if (c.abandonou && k >= c.saiu) {
        fora.add(c);
        continue;
      }
      final vantagemGrid = (1 - t) * (grid.length - largada[c]!) * 0.6;
      final agito = k < kQuadros - 1 ? _ruido(r, 1.0) * (1 - t) : 0.0;
      correndo.add((c, c.ritmo + vantagemGrid + agito));
    }
    correndo.sort((a, b) => b.$2.compareTo(a.$2));
    fora.sort(_cmpFora);
    quadros.add([
      for (final e in correndo) porCarro[e.$1]!,
      for (final c in fora) porCarro[c]!,
    ]);
  }

  final saiu = <int?>[for (final c in ordem) c.abandonou ? c.saiu : null];
  return Corrida(nome, chuva, voltas, res, quadros, saiu);
}
