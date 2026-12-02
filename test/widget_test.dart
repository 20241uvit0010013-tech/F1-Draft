import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:grid_draft/data/dados_atuais.dart';
import 'package:grid_draft/data/dados_lendas.dart';
import 'package:grid_draft/game/draft.dart';
import 'package:grid_draft/game/simulador.dart';
import 'package:grid_draft/models/modelos.dart';

void main() {
  test('temporada atual tem 11 equipes e 22 pilotos titulares', () {
    expect(catalogoAtual.rivais.length, 11);
    expect(catalogoAtual.pilotos.length, 22);
  });

  test('todos os ids usados pelas equipes existem nos catálogos', () {
    for (final c in [catalogoAtual, catalogoLendas]) {
      for (final e in c.rivais) {
        Time.de(e, c); // lança erro se algum id estiver errado
      }
    }
  });

  for (final modo in Modo.values) {
    test('draft completo e simulação de GP no modo $modo', () {
      final d = DraftEstado(modo, Random(1));
      while (!d.completo) {
        d.escolher(d.opcoes.first);
      }
      final meu = d.montar('Teste');
      expect(meu.overall, inInclusiveRange(50, 99));

      final c = catalogoDe(modo);
      final times = [meu, ...c.rivais.map((e) => Time.de(e, c))];
      final corrida = simular('GP de teste', false, 50, times, Random(2));
      expect(corrida.resultado.length, times.length * 2);
      expect(corrida.quadros.length, kQuadros);
      for (final q in corrida.quadros) {
        expect(q.length, corrida.resultado.length);
      }
      // O último quadro é exatamente a ordem de chegada.
      expect(corrida.quadros.last, List.generate(corrida.resultado.length, (i) => i));
    });
  }
}
