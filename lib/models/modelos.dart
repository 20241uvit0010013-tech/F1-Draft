import 'package:flutter/material.dart';

import '../data/base.dart';

enum Modo { atual, lendas }

/// Tipo de carta (o que ela representa).
enum Tipo { piloto, engenheiro, chefe, carro }

/// Tipo de vaga na equipe que você está montando.
enum SlotTipo { piloto, reserva, engenheiro, chefe, carro }

const rotulosPiloto = [
  'Ritmo',
  'Classificação',
  'Largada',
  'Ultrapassagem',
  'Defesa',
  'Consistência',
  'Chuva',
  'Pneus',
];
const rotulosEngenheiro = ['Comunicação', 'Estratégia', 'Acerto do carro', 'Pressão'];
const rotulosChefe = ['Liderança', 'Estratégia', 'Desenvolvimento', 'Pressão'];
const rotulosCarro = ['Motor', 'Aerodinâmica', 'Aderência', 'Confiabilidade'];

/// Peso de cada atributo no overall do piloto (soma = 1).
const _pesosPiloto = [0.22, 0.16, 0.06, 0.12, 0.08, 0.14, 0.08, 0.14];

/// Habilidades especiais: aparecem automaticamente quando o atributo
/// correspondente (mesma ordem de [rotulosPiloto]) passa do valor mínimo.
const _habilidades = [
  ('Ritmo puro', 96),
  ('Rei da classificação', 96),
  ('Mestre da largada', 95),
  ('Ultrapassador nato', 95),
  ('Muralha na defesa', 95),
  ('Máquina de consistência', 95),
  ('Mestre da chuva', 95),
  ('Poupador de pneus', 95),
];

/// Uma carta do draft: piloto, engenheiro, chefe de equipe ou carro.
class Carta {
  Carta._(
    this.id,
    this.tipo,
    this.nome,
    this.pais,
    this.eq,
    this.overall,
    this.attrs,
    this.info, {
    this.parceiro,
    this.cargo = '',
    this.reserva = false,
  });

  final String id;
  final Tipo tipo;
  final String nome;

  /// Código ISO do país (veja base.dart). Vazio = desconhecido.
  final String pais;

  /// id da equipe (veja base.dart).
  final String eq;
  final int overall;
  final List<int> attrs;
  final Map<String, String> info;

  /// Engenheiro: id do piloto com quem trabalha (gera química).
  final String? parceiro;
  final String cargo;
  final bool reserva;

  /// Piloto: o overall é calculado a partir dos 8 atributos.
  factory Carta.piloto(
    String id,
    String nome,
    String pais,
    String eq,
    List<int> a, {
    int numero = 0,
    int nasc = 0,
    int titulos = 0,
    int vitorias = 0,
    String era = '',
    String nota = '',
    bool reserva = false,
  }) {
    var o = 0.0;
    for (var i = 0; i < a.length; i++) {
      o += a[i] * _pesosPiloto[i];
    }
    return Carta._(
      id,
      Tipo.piloto,
      nome,
      pais,
      eq,
      o.round(),
      a,
      {
        if (numero > 0) 'Número': '$numero',
        if (nasc > 0) 'Nascimento': '$nasc',
        if (era.isNotEmpty) 'Era': era,
        if (!reserva) 'Títulos': '$titulos',
        if (!reserva) 'Vitórias': '$vitorias',
        if (nota.isNotEmpty) 'Destaque': nota,
      },
      cargo: reserva ? 'Reserva' : '',
      reserva: reserva,
    );
  }

  factory Carta.engenheiro(
    String id,
    String nome,
    String pais,
    String eq,
    int ovr,
    List<int> a, {
    String? parceiro,
    String funcao = 'Eng. de corrida',
    String atua = '',
  }) =>
      Carta._(
        id,
        Tipo.engenheiro,
        nome,
        pais,
        eq,
        ovr,
        a,
        {if (atua.isNotEmpty) 'Atua com': atua},
        parceiro: parceiro,
        cargo: funcao,
      );

  factory Carta.chefe(
    String id,
    String nome,
    String pais,
    String eq,
    int ovr,
    List<int> a, {
    String cargo = 'Chefe de equipe',
    String nota = '',
  }) =>
      Carta._(id, Tipo.chefe, nome, pais, eq, ovr, a, {if (nota.isNotEmpty) 'Destaque': nota}, cargo: cargo);

  factory Carta.carro(
    String id,
    String nome,
    String eq,
    String pais,
    int ovr,
    List<int> a, {
    String motor = '',
    String nota = '',
  }) =>
      Carta._(
        id,
        Tipo.carro,
        nome,
        pais,
        eq,
        ovr,
        a,
        {if (motor.isNotEmpty) 'Motor': motor, if (nota.isNotEmpty) 'Destaque': nota},
      );

  List<String> get rotulos => switch (tipo) {
        Tipo.piloto => rotulosPiloto,
        Tipo.engenheiro => rotulosEngenheiro,
        Tipo.chefe => rotulosChefe,
        Tipo.carro => rotulosCarro,
      };

  Color get cor => Color(kEquipeCor[eq] ?? 0xFF949498);
  String get nomeEquipe => kEquipeNome[eq] ?? '';
  String get bandeiraPais => bandeira(pais);
  String get nomePais => kPaises[pais] ?? '';
  String get subtitulo => cargo.isEmpty ? nomeEquipe : '$nomeEquipe · $cargo';

  String get sigla {
    final p = nome.split(' ').where((s) => s.isNotEmpty).toList();
    return p.length == 1 ? p.first : '${p.first[0]}${p.last[0]}';
  }

  /// Habilidades especiais derivadas dos atributos (só para pilotos).
  List<String> get habilidades {
    if (tipo != Tipo.piloto) return const [];
    final achadas = <(String, int)>[];
    for (var i = 0; i < attrs.length && i < _habilidades.length; i++) {
      if (attrs[i] >= _habilidades[i].$2) achadas.add((_habilidades[i].$1, attrs[i]));
    }
    achadas.sort((a, b) => b.$2.compareTo(a.$2));
    return achadas.take(3).map((e) => e.$1).toList();
  }
}

/// Definição de uma equipe por ids de cartas (usada como rival).
class Equipe {
  Equipe(
    this.id,
    this.nome, {
    required this.pilotos,
    this.reservas = const [],
    required this.engenheiros,
    required this.chefe,
    required this.carro,
    int? cor,
  }) : corHex = cor ?? kEquipeCor[id] ?? 0xFF949498;

  final String id;
  final String nome;
  final int corHex;

  /// engenheiros[i] trabalha com pilotos[i].
  final List<String> pilotos, reservas, engenheiros;
  final String chefe, carro;
}

/// Todas as cartas e rivais de um modo de jogo.
class Catalogo {
  Catalogo({
    required this.pilotos,
    required this.reservas,
    required this.engenheiros,
    required this.chefes,
    required this.carros,
    required this.rivais,
  }) : porId = {
          for (final c in [...pilotos, ...reservas, ...engenheiros, ...chefes, ...carros]) c.id: c,
        };

  final List<Carta> pilotos, reservas, engenheiros, chefes, carros;
  final List<Equipe> rivais;
  final Map<String, Carta> porId;
}

/// Uma equipe completa (a sua ou uma rival) pronta para ser avaliada/simulada.
class Time {
  Time({
    required this.nome,
    required this.cor,
    required this.pilotos,
    required this.reservas,
    required this.engenheiros,
    required this.chefe,
    required this.carro,
    this.meu = false,
  });

  factory Time.de(Equipe e, Catalogo c) => Time(
        nome: e.nome,
        cor: Color(e.corHex),
        pilotos: e.pilotos.map((i) => c.porId[i]!).toList(),
        reservas: e.reservas.map((i) => c.porId[i]!).toList(),
        engenheiros: e.engenheiros.map((i) => c.porId[i]!).toList(),
        chefe: c.porId[e.chefe]!,
        carro: c.porId[e.carro]!,
      );

  String nome;
  final Color cor;
  final List<Carta> pilotos, reservas, engenheiros;
  final Carta chefe, carro;
  final bool meu;

  /// Química: +1 por engenheiro que trabalha de fato com seu piloto,
  /// +0,5 por piloto da mesma equipe do carro, +1 se o chefe é da equipe do carro.
  double get quimica {
    var q = 0.0;
    for (var i = 0; i < pilotos.length && i < engenheiros.length; i++) {
      if (engenheiros[i].parceiro == pilotos[i].id) q += 1;
    }
    for (final p in pilotos) {
      if (p.eq == carro.eq) q += 0.5;
    }
    if (chefe.eq == carro.eq) q += 1;
    return q;
  }

  double _media(List<Carta> l) =>
      l.isEmpty ? 0 : l.map((c) => c.overall).reduce((a, b) => a + b) / l.length;

  /// Overall da equipe: pilotos 38%, carro 30%, engenheiros 14%, chefe 12%,
  /// reservas 6%, mais a química.
  int get overall {
    final res = reservas.isEmpty ? _media(pilotos) - 6 : _media(reservas);
    final base =
        0.38 * _media(pilotos) + 0.30 * carro.overall + 0.14 * _media(engenheiros) + 0.12 * chefe.overall + 0.06 * res;
    return (base + quimica).round().clamp(0, 99).toInt();
  }
}
