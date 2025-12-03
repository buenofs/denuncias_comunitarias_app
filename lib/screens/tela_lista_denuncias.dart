import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../armazenamento_denuncias.dart';

class TelaListaDenuncias extends StatelessWidget {
  const TelaListaDenuncias({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ArmazenamentoDenuncias>(
          builder: (context, store, child) {
            final tipo = store.usuarioAtual == TipoUsuario.admin
                ? 'Admin'
                : 'Usuário';
            return Text('Denúncias ($tipo)');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.pushNamed(context, '/map'),
          ),
          Consumer<ArmazenamentoDenuncias>(
            builder: (context, store, child) {
              return IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  store.fazerLogout();
                  Navigator.pushReplacementNamed(context, '/');
                },
                tooltip: 'Sair',
              );
            },
          ),
        ],
      ),
      body: Consumer<ArmazenamentoDenuncias>(
        builder: (context, store, child) {
          if (store.estaCarregando) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              _Filtros(store: store),
              Expanded(
                child: store.denuncias.isEmpty
                    ? const Center(child: Text('Nenhuma denúncia encontrada.'))
                    : ListView.builder(
                        itemCount: store.denuncias.length,
                        itemBuilder: (context, index) {
                          final report = store.denuncias[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              title: Text(report.title),
                              subtitle: Text(
                                '${report.category.label} • ${report.status.label}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/detail',
                                  arguments: report.id,
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<ArmazenamentoDenuncias>(
        builder: (context, store, child) {
          if (store.ehUsuario) {
            return FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, '/form'),
              child: const Icon(Icons.add),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({required this.store});

  final ArmazenamentoDenuncias store;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  child: DropdownButton<CategoriaDenuncia?>(
                    value: store.filtroCategoria,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    hint: const Text('Todas'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todas')),
                      ...CategoriaDenuncia.values.map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category.label),
                        ),
                      ),
                    ],
                    onChanged: store.definirFiltroCategoria,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Status'),
                  child: DropdownButton<StatusDenuncia?>(
                    value: store.filtroStatus,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    hint: const Text('Todos'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todos')),
                      ...StatusDenuncia.values.map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                      ),
                    ],
                    onChanged: store.definirFiltroStatus,
                  ),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: store.limparFiltros,
            child: const Text('Limpar filtros'),
          ),
        ],
      ),
    );
  }
}
