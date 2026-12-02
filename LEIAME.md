# Grid Draft

Jogo de draft de equipes de Fórmula 1 em Flutter, feito para rodar no VSCode.

- **Temporada 2026**: pilotos, reservas, engenheiros de corrida, chefes de equipe e carros do grid atual (11 equipes).
- **Lendas**: os principais pilotos, engenheiros, chefes e carros de toda a história.

## Como rodar no VSCode

1. Tenha o [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado (`flutter doctor` sem erros).
2. No VSCode, instale as extensões **Dart** e **Flutter** (o projeto já recomenda as duas).
3. Abra esta pasta no VSCode e, no terminal, gere as pastas de plataforma (só na primeira vez):
   ```
   flutter create . --platforms=android,ios
   flutter pub get
   ```
4. Escolha um emulador/celular na barra inferior e aperte **F5** (ou `flutter run`).
5. Para conferir a lógica: `flutter test`.

As fontes (Saira e Titillium Web) vêm do pacote `google_fonts`, que baixa na primeira execução.
Para funcionar 100% offline, baixe os arquivos .ttf, coloque em `assets/fonts/` e declare no pubspec.

## Como jogar

1. Escolha o modo.
2. O draft tem 8 escolhas: 2 pilotos, 2 reservas, 1 engenheiro para cada piloto, 1 chefe e 1 carro.
3. Cada escolha mostra 4 opções, uma de cada faixa de overall. Toque numa carta para ver os atributos e contratar.
   Você tem 2 trocas de opções por draft.
4. **Química** (bônus no overall da equipe): +1 por engenheiro que trabalha de verdade com o seu piloto,
   +0,5 por piloto da mesma equipe do carro, +1 se o chefe é da equipe do carro.
5. Overall da equipe: pilotos 38%, carro 30%, engenheiros 14%, chefe 12%, reservas 6%, mais a química.
6. Depois do draft, simule 6 GPs contra as equipes reais (ou esquadrões lendários). Cada GP é uma corrida ao vivo:
   grid de largada, posições mudando volta a volta (▲▼), abandonos e bandeira quadriculada, com botão para pular.
   Há chuva, abandonos (pela confiabilidade do carro) e 4% de chance de o reserva substituir um titular.

Cores do overall, como no cronometrado da F1: roxo (93+), verde (85-92), amarelo (abaixo disso).

## Fotos

O app busca sozinho a foto de pilotos, chefes, carros e de alguns engenheiros na Wikipédia / Wikimedia Commons
(`lib/data/fotos_web.dart`). Funciona no Chrome e no celular, e precisa de internet. Quem não tem foto livre
fica com as iniciais. Para desligar a busca, troque `kBuscarFotosNaWeb` para `false`.

Para usar a SUA foto (ela tem prioridade sobre a automática), abra `lib/data/fotos.dart` e cole na linha do id:

- um link: `'norris': 'https://.../norris.png',`
- ou um arquivo local: `'norris': 'assets/fotos/norris.png',` (a pasta `assets/fotos/` já está no pubspec)

Se a busca automática errar uma foto, ou para dar um termo melhor, use `kBuscaWiki` em `fotos_web.dart`.

Atenção:
- No **Chrome** muitos sites bloqueiam imagens de outros domínios (erro de CORS). Wikimedia funciona; para o
  resto, baixe a imagem e use um arquivo local em `assets/fotos/`.
- No **Android em release**, adicione `<uses-permission android:name="android.permission.INTERNET"/>` em
  `android/app/src/main/AndroidManifest.xml`. Em debug já funciona.
- As imagens da Wikimedia têm licenças livres que pedem crédito (a tela inicial já traz uma linha de crédito).

## Onde editar os dados

- `lib/data/dados_atuais.dart`: temporada 2026.
- `lib/data/dados_lendas.dart`: modo Lendas (para ampliar, copie uma linha e troque os dados).
- Piloto: informe 8 atributos `[ritmo, classificação, largada, ultrapassagem, defesa, consistência, chuva, pneus]`;
  o overall e as habilidades especiais (ex.: "Mestre da chuva") saem sozinhos.
- Engenheiro, chefe e carro: overall direto + 4 atributos.
- Se criar uma equipe nova, cadastre o nome e a cor em `lib/data/base.dart`.
- Novas cartas: a foto é buscada sozinha; para uma foto sua, inclua o id em `lib/data/fotos.dart`.

## Sobre os dados (levantados em 25/11/2026, antes das duas últimas corridas do ano)

- Grid, números, reservas, engenheiros, chefes e nomes dos carros vêm de F1.com, Motor Sport Magazine,
  Motorsport.com e RacingNews365.
- Overalls e atributos são estimativas do jogo, calibradas pelo desempenho em 2026 (Mercedes dominante,
  Antonelli campeão, Verstappen vice). Ajuste como preferir.
- Vitórias e títulos: base do fim de 2025 mais o que confirmei de 2026; atualize se quiser números exatos.
- Pontos de atenção:
  - Audi não tinha reserva confirmada, então ficou sem reservas na equipe real.
  - Colton Herta aparece como reserva da Cadillac, junto de Zhou (Motorsport.com).
  - Alpine não tem chefe oficial: Steve Nielsen e Flavio Briatore viram duas cartas separadas.
  - Aston Martin: Alonso aparece com Andrew Vizard; Chris Cronin atua como engenheiro sênior.
  - Engenheiros com país vazio (`''`) são os que não consegui confirmar.
  - Mercedes, Ferrari, Williams, Red Bull e Audi têm menos de 2 reservas oficiais. No draft isso não importa,
    porque os reservas formam um grupo único.

## Ideias para a próxima etapa

Salvar o melhor time e o histórico (`shared_preferences`), temporada completa de 24 GPs, animação de abertura
de cartas, mais lendas por década e logos das equipes em `assets/logos/`.
