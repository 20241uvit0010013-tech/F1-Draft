import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/f1_tema.dart';
import 'ui/home_tela.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const GridDraftApp());
}

class GridDraftApp extends StatelessWidget {
  const GridDraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grid Draft',
      debugShowCheckedModeBanner: false,
      theme: temaF1(),
      home: const HomeTela(),
    );
  }
}
