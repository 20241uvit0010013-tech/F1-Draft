/// Códigos ISO de 2 letras -> nome do país em português.
/// A bandeira (emoji) é gerada automaticamente a partir do código.
const kPaises = <String, String>{
  'gb': 'Reino Unido',
  'nl': 'Países Baixos',
  'it': 'Itália',
  'mc': 'Mônaco',
  'au': 'Austrália',
  'es': 'Espanha',
  'ca': 'Canadá',
  'fr': 'França',
  'de': 'Alemanha',
  'fi': 'Finlândia',
  'mx': 'México',
  'ar': 'Argentina',
  'br': 'Brasil',
  'dk': 'Dinamarca',
  'nz': 'Nova Zelândia',
  'jp': 'Japão',
  'us': 'Estados Unidos',
  'th': 'Tailândia',
  'cn': 'China',
  'at': 'Áustria',
  'se': 'Suécia',
  'ch': 'Suíça',
  'ee': 'Estônia',
  'be': 'Bélgica',
  'in': 'Índia',
};

String bandeira(String iso) => iso.length != 2
    ? ''
    : String.fromCharCodes(iso.toUpperCase().codeUnits.map((c) => c + 127397));

/// id da equipe -> nome exibido.
const kEquipeNome = <String, String>{
  // Grid atual
  'mclaren': 'McLaren',
  'ferrari': 'Ferrari',
  'redbull': 'Red Bull',
  'mercedes': 'Mercedes',
  'astonmartin': 'Aston Martin',
  'alpine': 'Alpine',
  'williams': 'Williams',
  'racingbulls': 'Racing Bulls',
  'audi': 'Audi',
  'haas': 'Haas',
  'cadillac': 'Cadillac',
  // Históricas (modo Lendas)
  'lotus': 'Lotus',
  'brabham': 'Brabham',
  'tyrrell': 'Tyrrell',
  'benetton': 'Benetton',
  'renault': 'Renault',
  'brawn': 'Brawn GP',
};

/// id da equipe -> cor (0xAARRGGBB) usada como acento nas cartas.
const kEquipeCor = <String, int>{
  'mclaren': 0xFFFF8000,
  'ferrari': 0xFFE8002D,
  'redbull': 0xFF3671C6,
  'mercedes': 0xFF27F4D2,
  'astonmartin': 0xFF229971,
  'alpine': 0xFF2293D1,
  'williams': 0xFF64C4FF,
  'racingbulls': 0xFF6692FF,
  'audi': 0xFFC6CAD0,
  'haas': 0xFFD7263D,
  'cadillac': 0xFFF2C94C,
  'lotus': 0xFF2E7D4F,
  'brabham': 0xFF1F6FB2,
  'tyrrell': 0xFF1B4F9C,
  'benetton': 0xFF00A859,
  'renault': 0xFFFFD500,
  'brawn': 0xFFD7E200,
};
