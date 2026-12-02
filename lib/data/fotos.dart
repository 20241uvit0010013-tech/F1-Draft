/// =============================================================================
/// FOTOS: é aqui que você cola os links.
///
/// A chave é o id da carta (o primeiro texto de cada `Carta.xxx(...)` nos
/// arquivos dados_atuais.dart e dados_lendas.dart). O valor pode ser:
///   - um link:           'https://site.com/foto.png'
///   - um arquivo local:  'assets/fotos/verstappen.png'  (pasta já declarada no pubspec)
///   - vazio '':          o app mostra as iniciais (ou um ícone, no caso dos carros)
///
/// A mesma pessoa usa a mesma chave nos dois modos (ex.: 'hamilton').
/// =============================================================================
const Map<String, String> kFotos = {
  // ---- PILOTOS (titulares, reservas e lendas) ----
  'verstappen': '', // Max Verstappen
  'hadjar': '', // Isack Hadjar
  'norris': '', // Lando Norris
  'piastri': '', // Oscar Piastri
  'leclerc': '', // Charles Leclerc
  'hamilton': '', // Lewis Hamilton
  'russell': '', // George Russell
  'antonelli': '', // Kimi Antonelli
  'alonso': '', // Fernando Alonso
  'stroll': '', // Lance Stroll
  'gasly': '', // Pierre Gasly
  'colapinto': '', // Franco Colapinto
  'albon': '', // Alexander Albon
  'sainz': '', // Carlos Sainz
  'lawson': '', // Liam Lawson
  'lindblad': '', // Arvid Lindblad
  'hulkenberg': '', // Nico Hülkenberg
  'bortoleto': '', // Gabriel Bortoleto
  'ocon': '', // Esteban Ocon
  'bearman': '', // Oliver Bearman
  'perez': '', // Sergio Pérez
  'bottas': '', // Valtteri Bottas
  'fornaroli': '', // Leonardo Fornaroli
  'oward': '', // Pato O'Ward
  'vesti': '', // Frederik Vesti
  'tsunoda': '', // Yuki Tsunoda
  'giovinazzi': '', // Antonio Giovinazzi
  'browning': '', // Luke Browning
  'iwasa': '', // Ayumu Iwasa
  'crawford': '', // Jak Crawford
  'vandoorne': '', // Stoffel Vandoorne
  'doohan': '', // Jack Doohan
  'hirakawa': '', // Ryo Hirakawa
  'aron': '', // Paul Aron
  'maini': '', // Kush Maini
  'zhou': '', // Guanyu Zhou
  'herta': '', // Colton Herta
  'fangio': '', // Juan Manuel Fangio
  'ascari': '', // Alberto Ascari
  'moss': '', // Stirling Moss
  'clark': '', // Jim Clark
  'ghill': '', // Graham Hill
  'surtees': '', // John Surtees
  'brabham': '', // Jack Brabham
  'stewart': '', // Jackie Stewart
  'rindt': '', // Jochen Rindt
  'fittipaldi': '', // Emerson Fittipaldi
  'lauda': '', // Niki Lauda
  'hunt': '', // James Hunt
  'andretti': '', // Mario Andretti
  'peterson': '', // Ronnie Peterson
  'gvilleneuve': '', // Gilles Villeneuve
  'piquet': '', // Nelson Piquet
  'prost': '', // Alain Prost
  'senna': '', // Ayrton Senna
  'mansell': '', // Nigel Mansell
  'schumacher': '', // Michael Schumacher
  'hakkinen': '', // Mika Häkkinen
  'dhill': '', // Damon Hill
  'jvilleneuve': '', // Jacques Villeneuve
  'raikkonen': '', // Kimi Räikkönen
  'button': '', // Jenson Button
  'vettel': '', // Sebastian Vettel
  'rosberg': '', // Nico Rosberg
  'barrichello': '', // Rubens Barrichello
  'massa': '', // Felipe Massa
  'webber': '', // Mark Webber
  // ---- ENGENHEIROS ----
  'lambiase': '', // Gianpiero Lambiase
  'wood': '', // Richard Wood
  'joseph': '', // Will Joseph
  'stallard': '', // Tom Stallard
  'bozzi': '', // Bryan Bozzi
  'santi': '', // Carlos Santi
  'dudley': '', // Marcus Dudley
  'bonnington': '', // Peter Bonnington
  'vizard': '', // Andrew Vizard
  'gannon': '', // Gary Gannon
  'peckett': '', // Josh Peckett
  'barlow': '', // Stuart Barlow
  'urwin': '', // James Urwin
  'jego': '', // Gaëtan Jégo
  'iliopoulos': '', // Alexandre Iliopoulos
  'hamelin': '', // Pierre Hamelin
  'petrik': '', // Steven Petrik
  'lopez': '', // José Manuel López
  'muller': '', // Laura Müller
  'ohare': '', // Ronan O'Hare
  'pasetti': '', // Carlo Pasetti
  'howard': '', // John Howard
  'byrne': '', // Rory Byrne
  'barnard': '', // John Barnard
  'head': '', // Patrick Head
  'murray': '', // Gordon Murray
  'symonds': '', // Pat Symonds
  'baldisserri': '', // Luca Baldisserri
  'smedley': '', // Rob Smedley
  'clear': '', // Jock Clear
  'rocquelin': '', // Guillaume Rocquelin
  // ---- CHEFES DE EQUIPE ----
  'wolff': '', // Toto Wolff
  'stella': '', // Andrea Stella
  'newey': '', // Adrian Newey
  'vasseur': '', // Frédéric Vasseur
  'mekies': '', // Laurent Mekies
  'briatore': '', // Flavio Briatore
  'vowles': '', // James Vowles
  'binotto': '', // Mattia Binotto
  'komatsu': '', // Ayao Komatsu
  'nielsen': '', // Steve Nielsen
  'permane': '', // Alan Permane
  'lowdon': '', // Graeme Lowdon
  'enzo': '', // Enzo Ferrari
  'chapman': '', // Colin Chapman
  'ross': '', // Ross Brawn
  'todt': '', // Jean Todt
  'dennis': '', // Ron Dennis
  'frank': '', // Frank Williams
  'horner': '', // Christian Horner
  'ecclestone': '', // Bernie Ecclestone
  'tyrrell': '', // Ken Tyrrell
  // ---- CARROS ----
  'w17': '', // W17
  'sf26': '', // SF-26
  'mcl40': '', // MCL40
  'rb22': '', // RB22
  'vcarb03': '', // VCARB 03
  'a526': '', // A526
  'vf26': '', // VF-26
  'r26': '', // R26
  'fw48': '', // FW48
  'amr26': '', // AMR26
  'mac26': '', // MAC-26
  'rb19': '', // Red Bull RB19
  'mp44': '', // McLaren MP4/4
  'f2004': '', // Ferrari F2004
  'f2002': '', // Ferrari F2002
  'w11': '', // Mercedes W11
  'fw14b': '', // Williams FW14B
  'fw18': '', // Williams FW18
  'lotus72': '', // Lotus 72
  'lotus79': '', // Lotus 79
  'bgp001': '', // Brawn BGP 001
  'f312t': '', // Ferrari 312T
  'w196': '', // Mercedes W196
  'f500': '', // Ferrari 500
};
