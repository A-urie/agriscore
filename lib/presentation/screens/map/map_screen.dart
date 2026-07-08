import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../widgets/offline_banner.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParcelleProvider>().loadParcelles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final parcelles = context.watch<ParcelleProvider>().parcelles;
    final hasCoords = parcelles.any(
        (p) => p.latitude != 0 || p.longitude != 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des parcelles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              context.read<AuthProvider>().logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: hasCoords
                ? FlutterMap(
                    options: const MapOptions(
                      initialCenter: LatLng(7.539989, -5.547079),
                      initialZoom: 7,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.agriscore.app',
                      ),
                      MarkerLayer(
                        markers: parcelles
                            .where((p) => p.latitude != 0 || p.longitude != 0)
                            .map((p) => Marker(
                                  point: LatLng(p.latitude, p.longitude),
                                  width: 80,
                                  height: 80,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.landscape,
                                          color: AppColors.vertForet, size: 32),
                                      Text(
                                        p.typeCulture,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.vertForet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  )
                : const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.map, size: 64, color: AppColors.textSecondary),
                        SizedBox(height: 16),
                        Text(
                          'Aucune parcelle avec position GPS',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
