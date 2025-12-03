import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../armazenamento_denuncias.dart';
import 'tela_lista_denuncias.dart';

class TelaLogin extends StatelessWidget {
  const TelaLogin({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArmazenamentoDenuncias>();

    if (store.usuarioAtual != null) {
      return const TelaListaDenuncias();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Denúncias Comunitárias'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.account_circle,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 32),
            const Text(
              'Selecione o tipo de acesso',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: () {
                store.fazerLogin(TipoUsuario.usuario);
                Navigator.pushReplacementNamed(context, '/');
              },
              icon: const Icon(Icons.person),
              label: const Text('Entrar como Usuário'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                store.fazerLogin(TipoUsuario.admin);
                Navigator.pushReplacementNamed(context, '/');
              },
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text('Entrar como Admin'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Para demonstração: use qualquer botão acima',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

