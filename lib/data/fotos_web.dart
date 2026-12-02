import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/modelos.dart';

/// Liga/desliga a busca automática de fotos na Wikipédia / Wikimedia Commons.
/// As fotos que você colocar em fotos.dart (kFotos) sempre têm prioridade.
const bool kBuscarFotosNaWeb = true;

/// Termo de busca específico para um id, se a busca automática errar.
/// Ex.: {'browning': 'Luke Browning racing driver'}
const Map<String, String> kBuscaWiki = {};

/// Engenheiros que têm página própria na Wikipédia. Os demais ficam sem foto
/// automática, para não pegar a foto de um homônimo. Coloque a foto deles
/// em fotos.dart.
const _engenheirosComPagina = {
  'lambiase',
  'bonnington',
  'newey',
  'byrne',
  'barnard',
  'head',
  'murray',
  'symonds',
  'smedley',
  'stella',
};

const _palavrasValidas = [
  'racing',
  'racer',
  'formula',
  'motorsport',
  'motor',
  'driver',
  'team principal',
  'team owner',
  'engineer',
  'designer',
  'constructor',
  'business',
  'executive',
  'entrepreneur',
  'inventor',
  'manager',
];

final _cache = <String, Future<String?>>{};

/// Link da foto na web para a carta (ou null). O resultado fica em cache.
Future<String?> fotoDaWeb(Carta c) => _cache.putIfAbsent(c.id, () => _buscar(c));

String _norm(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const para = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final ch = String.fromCharCode(r);
    final i = de.indexOf(ch);
    final x = i >= 0 ? para[i] : ch;
    if (RegExp(r'[a-z0-9]').hasMatch(x)) b.write(x);
  }
  return b.toString();
}

/// [x] dentro de [t], sem ser seguido de dígito (W17 não casa com W176).
bool _contem(String t, String x) => RegExp('${RegExp.escape(x)}(?![0-9])').hasMatch(t);

List<String> _partes(String nome) => nome.split(' ').where((s) => s.isNotEmpty).toList();

String? _termo(Carta c) {
  final custom = kBuscaWiki[c.id];
  if (custom != null) return custom;
  switch (c.tipo) {
    case Tipo.piloto:
      return '${c.nome} racing driver';
    case Tipo.chefe:
      return '${c.nome} Formula One';
    case Tipo.engenheiro:
      return _engenheirosComPagina.contains(c.id) ? '${c.nome} engineer' : null;
    case Tipo.carro:
      final base = c.nome.contains(c.nomeEquipe) ? c.nome : '${c.nomeEquipe} ${c.nome}';
      return '$base Formula One car';
  }
}

/// O título da página precisa ser mesmo da pessoa/carro (evita "Damon Hill"
/// quando o card é "Graham Hill").
bool _confere(Carta c, String titulo) {
  final t = _norm(titulo);
  final partes = _partes(c.nome);
  if (partes.isEmpty) return false;
  if (c.tipo == Tipo.carro) {
    final ultimo = _norm(partes.last);
    final dois = partes.length > 1 ? _norm(partes.sublist(partes.length - 2).join()) : ultimo;
    final misto = RegExp(r'[a-z]').hasMatch(ultimo) && RegExp(r'[0-9]').hasMatch(ultimo);
    final casou = _contem(t, dois) || (misto && _contem(t, ultimo));
    if (!casou) return false;
    return ultimo.length > 4 || t.contains(_norm(c.nomeEquipe));
  }
  final primeiro = _norm(partes.first);
  final sobrenome = _norm(partes.last);
  return sobrenome.length >= 3 && t.contains(primeiro) && t.contains(sobrenome);
}

bool _descricaoOk(String d) {
  final x = d.toLowerCase();
  return x.isNotEmpty && _palavrasValidas.any(x.contains);
}

Future<String?> _buscar(Carta c) async {
  final termo = _termo(c);
  if (termo == null) return null;
  try {
    final uri = Uri.https('en.wikipedia.org', '/w/api.php', {
      'action': 'query',
      'format': 'json',
      'formatversion': '2',
      'origin': '*', // libera CORS no Chrome
      'generator': 'search',
      'gsrsearch': termo,
      'gsrnamespace': '0',
      'gsrlimit': '5',
      'prop': 'pageimages|description',
      'piprop': 'thumbnail',
      'pithumbsize': '480',
    });
    final resp = await http
        .get(uri, headers: kIsWeb ? null : {'User-Agent': 'GridDraft/0.1 (jogo de fa de F1)'})
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) return null;

    final dados = jsonDecode(resp.body);
    if (dados is! Map) return null;
    final query = dados['query'];
    final paginas = query is Map ? query['pages'] : null;
    if (paginas is! List) return null;

    final lista = paginas.whereType<Map>().toList()
      ..sort((a, b) => ((a['index'] ?? 99) as num).compareTo((b['index'] ?? 99) as num));
    for (final p in lista) {
      final titulo = '${p['title'] ?? ''}';
      final thumb = p['thumbnail'];
      final fonte = thumb is Map ? thumb['source'] : null;
      if (fonte is! String) continue;
      if (!_confere(c, titulo)) continue;
      if (c.tipo != Tipo.carro && !_descricaoOk('${p['description'] ?? ''}')) continue;
      return fonte;
    }
  } catch (_) {
    // Sem internet, bloqueio ou resposta estranha: a carta usa as iniciais.
  }
  return null;
}
