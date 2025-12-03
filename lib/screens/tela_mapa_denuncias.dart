import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../armazenamento_denuncias.dart';

class TelaMapaDenuncias extends StatefulWidget {
  const TelaMapaDenuncias({super.key});

  @override
  State<TelaMapaDenuncias> createState() => _TelaMapaDenunciasState();
}

class _TelaMapaDenunciasState extends State<TelaMapaDenuncias> {
  final MapController _mapController = MapController();
  LatLng? _selectedPoint;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArmazenamentoDenuncias>();
    if (store.usuarioAtual == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final selectMode = args?['select'] == true;
    final focusReportId = args?['focusReportId'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text(selectMode ? 'Selecione no mapa' : 'Mapa de denúncias'),
      ),
      body: Consumer<ArmazenamentoDenuncias>(
        builder: (context, store, child) {
          final reports = store.todasDenuncias;
          LatLng center = const LatLng(-29.1670, -51.1790);
          if (focusReportId != null) {
            final report = store.obterDenunciaPorId(focusReportId);
            if (report != null) {
              center = LatLng(report.latitude, report.longitude);
            }
          } else if (reports.isNotEmpty) {
            center = LatLng(reports.first.latitude, reports.first.longitude);
          }

          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 13,
              onTap: selectMode
                  ? (tap, point) {
                      setState(() => _selectedPoint = point);
                    }
                  : null,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'denuncias_comunitarias_app',
              ),
              if (selectMode && _selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint!,
                      width: 60,
                      height: 60,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 36,
                      ),
                    ),
                  ],
                )
              else
                MarkerLayer(
                  markers: reports
                      .map(
                        (report) => Marker(
                          point: LatLng(report.latitude, report.longitude),
                          width: 60,
                          height: 60,
                          child: GestureDetector(
                            onTap: () {
                              if (selectMode) return;
                              Navigator.pushNamed(
                                context,
                                '/detail',
                                arguments: report.id,
                              );
                            },
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.blue,
                              size: 36,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          );
        },
      ),
      floatingActionButton:
          ModalRoute.of(context)?.settings.arguments != null &&
              (ModalRoute.of(context)?.settings.arguments
                      as Map<String, dynamic>?)?['select'] ==
                  true
          ? FloatingActionButton.extended(
              onPressed: _selectedPoint == null
                  ? null
                  : () => Navigator.pop(context, _selectedPoint),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar local'),
            )
          : null,
    );
  }
}
