import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta inspirada na identidade atual da F1: vermelho, carbono e as cores do
/// cronometrado oficial (roxo = melhor do mundo, verde = melhor pessoal,
/// amarelo = abaixo do melhor). Os overalls usam essas três cores.
class Cor {
  static const vermelho = Color(0xFFE10600);
  static const carbono = Color(0xFF15151E);
  static const painel = Color(0xFF1F1F27);
  static const painel2 = Color(0xFF2A2A35);
  static const borda = Color(0xFF38383F);
  static const cinza = Color(0xFF949498);
  static const branco = Color(0xFFFFFFFF);
  static const roxo = Color(0xFFB138DD);
  static const verde = Color(0xFF1FD65F);
  static const amarelo = Color(0xFFFFD60A);
  static const ouro = Color(0xFFD9B44A); // acento do modo Lendas
}

Color tom(Color c, double opacidade) => c.withAlpha((opacidade * 255).round());

/// Roxo = elite (93+), verde = forte (85-92), amarelo = o restante.
Color corDoOverall(int o) => o >= 93 ? Cor.roxo : (o >= 85 ? Cor.verde : Cor.amarelo);

Color textoSobre(Color fundo) => fundo == Cor.roxo ? Cor.branco : Cor.carbono;

/// Fonte de destaque (nomes, números, títulos). Troque aqui para usar a
/// fonte oficial da F1, se você tiver a licença (veja o LEIAME).
TextStyle titulo(double tam,
        {Color cor = Cor.branco, FontWeight peso = FontWeight.w800, double espaco = 0}) =>
    GoogleFonts.saira(fontSize: tam, fontWeight: peso, color: cor, letterSpacing: espaco, height: 1.05);

TextStyle texto(double tam,
        {Color cor = Cor.branco, FontWeight peso = FontWeight.w400, double altura = 1.25}) =>
    GoogleFonts.titilliumWeb(fontSize: tam, fontWeight: peso, color: cor, height: altura);

ThemeData temaF1() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Cor.carbono,
    colorScheme: const ColorScheme.dark(
      primary: Cor.vermelho,
      secondary: Cor.vermelho,
      surface: Cor.painel,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.titilliumWebTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: Cor.carbono,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: titulo(18),
    ),
  );
}

/// Botão inclinado, como o "speed" do visual da F1.
class BotaoF1 extends StatelessWidget {
  const BotaoF1(this.rotulo, {super.key, this.aoTocar, this.cor = Cor.vermelho, this.contorno = false});

  final String rotulo;
  final VoidCallback? aoTocar;
  final Color cor;
  final bool contorno;

  @override
  Widget build(BuildContext context) {
    final ativo = aoTocar != null;
    return Opacity(
      opacity: ativo ? 1 : 0.4,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.skewX(-0.22),
        child: Material(
          color: contorno ? Colors.transparent : cor,
          shape: contorno ? Border.all(color: cor, width: 2) : null,
          child: InkWell(
            onTap: aoTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.skewX(0.22),
                // SizedBox (e não Center): Center esticava o botão pela tela toda.
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    rotulo,
                    textAlign: TextAlign.center,
                    style: titulo(17, cor: contorno ? cor : textoSobreBotao(cor), espaco: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color textoSobreBotao(Color fundo) => fundo.computeLuminance() > 0.55 ? Cor.carbono : Cor.branco;
