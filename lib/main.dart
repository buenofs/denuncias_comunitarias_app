import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'armazenamento_denuncias.dart';
import 'screens/tela_detalhes_denuncia.dart';
import 'screens/tela_formulario_denuncia.dart';
import 'screens/tela_lista_denuncias.dart';
import 'screens/tela_login.dart';
import 'screens/tela_mapa_denuncias.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ArmazenamentoDenuncias();
  await store.carregarDenuncias();
  runApp(CommunityReportsApp(store: store));
}

class CommunityReportsApp extends StatelessWidget {
  const CommunityReportsApp({super.key, required this.store});

  final ArmazenamentoDenuncias store;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0E6FFB),
    );
    return ChangeNotifierProvider.value(
      value: store,
      child: MaterialApp(
        title: 'Denúncias Comunitárias',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: colorScheme, useMaterial3: true),
        initialRoute: '/',
        routes: {
          '/': (context) => const TelaLogin(),
          '/form': (context) => const TelaFormularioDenuncia(),
          '/detail': (context) => const TelaDetalhesDenuncia(),
          '/map': (context) => const TelaMapaDenuncias(),
        },
      ),
    );
  }
}
